import Busboy from 'busboy';

const MAX_FILE_BYTES = 3 * 1024 * 1024;
const MAX_BODY_BYTES = 4 * 1024 * 1024;

export function setCorsHeaders(res) {
  const origin = process.env.ALLOWED_ORIGIN || '*';
  res.setHeader('Access-Control-Allow-Origin', origin);
  res.setHeader('Vary', 'Origin');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, PUT, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization, X-Requested-With');
}

export function sendJson(res, status, payload) {
  res.statusCode = status;
  res.setHeader('Content-Type', 'application/json; charset=utf-8');
  res.setHeader('Cache-Control', 'no-store, no-cache, must-revalidate, max-age=0');
  res.end(JSON.stringify(payload));
}

export function sendError(res, error) {
  console.error(error);
  const status = Number(error?.statusCode) || 500;
  sendJson(res, status, {
    success: false,
    message: status >= 500 ? 'Terjadi kesalahan pada server API.' : error.message,
  });
}

function parseRawBody(rawBody, contentType) {
  if (!rawBody) return {};
  if (contentType.includes('application/x-www-form-urlencoded')) {
    return Object.fromEntries(new URLSearchParams(rawBody));
  }
  let parsed;
  try {
    parsed = JSON.parse(rawBody);
  } catch {
    const error = new Error('Format JSON tidak valid.');
    error.statusCode = 400;
    throw error;
  }
  if (!parsed || typeof parsed !== 'object' || Array.isArray(parsed)) {
    const error = new Error('Format JSON tidak valid.');
    error.statusCode = 400;
    throw error;
  }
  return parsed;
}

export async function readRequest(req) {
  const contentType = req.headers['content-type'] ?? '';
  if (contentType.includes('multipart/form-data')) {
    return readMultipart(req);
  }

  if (req.readableEnded && req.body !== undefined) {
    const body = req.body;
    if (typeof body === 'string') {
      return { fields: parseRawBody(body, contentType), file: undefined };
    }
    if (Buffer.isBuffer(body)) {
      return { fields: parseRawBody(body.toString('utf8'), contentType), file: undefined };
    }
    if (body && typeof body === 'object' && !Array.isArray(body)) {
      return { fields: body, file: undefined };
    }
    const error = new Error('Format JSON tidak valid.');
    error.statusCode = 400;
    throw error;
  }

  const chunks = [];
  let size = 0;
  for await (const chunk of req) {
    size += chunk.length;
    if (size > MAX_BODY_BYTES) {
      const error = new Error('Ukuran permintaan melebihi batas.');
      error.statusCode = 413;
      throw error;
    }
    chunks.push(chunk);
  }

  const rawBody = Buffer.concat(chunks).toString('utf8');
  return { fields: parseRawBody(rawBody, contentType), file: undefined };
}

function readMultipart(req) {
  return new Promise((resolve, reject) => {
    let parser;
    try {
      parser = Busboy({
        headers: req.headers,
        limits: { fileSize: MAX_FILE_BYTES, files: 1, fields: 40, fieldSize: 64 * 1024 },
      });
    } catch (error) {
      reject(error);
      return;
    }

    const fields = {};
    let file;
    let fileTooLarge = false;

    parser.on('field', (name, value) => {
      fields[name] = value;
    });
    parser.on('file', (fieldName, stream, info) => {
      const chunks = [];
      stream.on('limit', () => {
        fileTooLarge = true;
      });
      stream.on('data', (chunk) => chunks.push(chunk));
      stream.on('end', () => {
        file = {
          fieldName,
          filename: info.filename,
          mimeType: info.mimeType,
          buffer: Buffer.concat(chunks),
        };
      });
    });
    parser.on('error', reject);
    parser.on('finish', () => {
      if (fileTooLarge) {
        const error = new Error('Ukuran foto/video maksimal 3 MB.');
        error.statusCode = 413;
        reject(error);
      } else {
        resolve({ fields, file });
      }
    });
    req.pipe(parser);
  });
}
