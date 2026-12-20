import { randomUUID } from 'node:crypto';
import { put } from '@vercel/blob';
import { saveMediaRecord } from './db.js';

const allowedTypes = new Map([
  ['image/jpeg', 'jpg'],
  ['image/png', 'png'],
  ['image/webp', 'webp'],
  ['image/gif', 'gif'],
  ['video/mp4', 'mp4'],
  ['video/webm', 'webm'],
  ['video/quicktime', 'mov'],
]);

function inferMimeType(file) {
  if (allowedTypes.has(file.mimeType)) return file.mimeType;
  const buffer = file.buffer;
  if (buffer.length >= 3 && buffer[0] === 0xff && buffer[1] === 0xd8 && buffer[2] === 0xff) {
    return 'image/jpeg';
  }
  if (buffer.length >= 8 && buffer.subarray(0, 8).equals(Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]))) {
    return 'image/png';
  }
  if (buffer.length >= 6 && /^GIF8[79]a$/.test(buffer.subarray(0, 6).toString('ascii'))) {
    return 'image/gif';
  }
  if (
    buffer.length >= 12 &&
    buffer.subarray(0, 4).toString('ascii') === 'RIFF' &&
    buffer.subarray(8, 12).toString('ascii') === 'WEBP'
  ) {
    return 'image/webp';
  }
  if (buffer.length >= 12 && buffer.subarray(4, 8).toString('ascii') === 'ftyp') {
    return file.filename?.toLowerCase().endsWith('.mov') ? 'video/quicktime' : 'video/mp4';
  }
  if (buffer.length >= 4 && buffer.subarray(0, 4).equals(Buffer.from([0x1a, 0x45, 0xdf, 0xa3]))) {
    return 'video/webm';
  }
  return '';
}

export async function uploadMedia(file, prefix, imagesOnly = false, req = null) {
  if (!file || file.buffer.length === 0) return '';
  const mimeType = inferMimeType(file);
  const extension = allowedTypes.get(mimeType);
  if (!extension || (imagesOnly && !mimeType.startsWith('image/'))) {
    const error = new Error('Jenis file tidak didukung.');
    error.statusCode = 415;
    throw error;
  }

  file.detectedMimeType = mimeType;
  if (process.env.BLOB_READ_WRITE_TOKEN || process.env.BLOB_STORE_ID) {
    const blob = await put(`${prefix}/${randomUUID()}.${extension}`, file.buffer, {
      access: 'public',
      addRandomSuffix: false,
      contentType: mimeType,
    });
    return blob.url;
  }

  const id = randomUUID();
  await saveMediaRecord(id, mimeType, file.buffer);
  const host = req?.headers?.['x-forwarded-host'] || req?.headers?.host;
  const proto = req?.headers?.['x-forwarded-proto'] || 'https';
  return host
    ? `${proto}://${host}/api/incidents?mediaId=${id}`
    : `/api/incidents?mediaId=${id}`;
}
