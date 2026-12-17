import { readFileSync } from 'node:fs';
import { uploadMedia } from '../server/blob.js';
import {
  categoryLabel,
  cleanText,
  createPdpToken,
  enrichIncident,
  findNearestResponder,
  haversineMeters,
  incidentId,
  isoNow,
  parseBoolean,
  responseMinutesSince,
  sampleMediaUrl,
} from '../server/domain.js';
import {
  getIncident,
  getMediaRecord,
  findIncidents,
  listIncidents,
  replaceIncidents,
  saveIncident,
  withIncidentTransaction,
} from '../server/db.js';
import { readRequest, sendError, sendJson, setCorsHeaders } from '../server/http.js';

const seedIncidents = JSON.parse(
  readFileSync(new URL('./data/incidents.json', import.meta.url), 'utf8'),
);

export const config = { api: { bodyParser: false } };

export default async function handler(req, res) {
  setCorsHeaders(res);
  if (req.method === 'OPTIONS') {
    res.statusCode = 204;
    return res.end();
  }

  try {
    if (req.method === 'GET') return await handleGet(req, res);
    if (req.method === 'POST') return await handlePost(req, res);
    if (req.method === 'PUT') return await handlePut(req, res);
    sendJson(res, 405, { success: false, message: 'Metode HTTP tidak didukung.' });
  } catch (error) {
    sendError(res, error);
  }
}

async function handleGet(req, res) {
  const url = new URL(req.url, 'https://vercel.invalid');
  const mediaId = req.query?.mediaId ?? url.searchParams.get('mediaId');
  if (mediaId) {
    const record = await getMediaRecord(String(mediaId));
    if (!record) {
      return sendJson(res, 404, { success: false, message: 'Media insiden tidak ditemukan.' });
    }
    res.statusCode = 200;
    res.setHeader('Content-Type', record.mimeType);
    res.setHeader('Cache-Control', 'public, max-age=31536000, immutable');
    return res.end(record.data);
  }

  const id = req.query?.id ?? url.searchParams.get('id');
  if (id) {
    const incident = await getIncident(String(id));
    if (!incident) {
      return sendJson(res, 404, { success: false, message: 'Insiden tidak ditemukan.' });
    }
    return sendJson(res, 200, { success: true, data: enrichIncident(incident) });
  }

  const incidents = (await listIncidents()).map(enrichIncident);
  sendJson(res, 200, {
    success: true,
    count: incidents.length,
    serverTime: isoNow(),
    data: incidents,
  });
}

async function handlePost(req, res) {
  const { fields, file } = await readRequest(req);
  const input = fields ?? {};

  if (input.action === 'reset_demo') {
    if (process.env.DEMO_RESET_ENABLED !== 'true') {
      return sendJson(res, 403, { success: false, message: 'Reset data demo dinonaktifkan.' });
    }
    await replaceIncidents(seedIncidents);
    return sendJson(res, 200, {
      success: true,
      message: 'Data simulasi demo berhasil direset ke kondisi awal.',
      count: seedIncidents.length,
      data: seedIncidents,
    });
  }

  if (input.action === 'confirm_witness' && input.incidentId) {
    const result = await withIncidentTransaction(async (client) => {
      const existing = await client.query('SELECT payload FROM incidents WHERE id = $1 FOR UPDATE', [
        String(input.incidentId),
      ]);
      const incident = existing.rows[0]?.payload;
      if (!incident) return null;

      const isAnonymous = parseBoolean(input.isAnonymous, true);
      const token = isAnonymous ? createPdpToken(incident.id) : '';
      const description = cleanText(
        input.description ?? 'Turut mengonfirmasi kejadian ini secara langsung di sekitar TKP.',
      );
      incident.witnessCount = Number(incident.witnessCount ?? 1) + 1;
      incident.isClustered = true;
      incident.additionalWitnesses ??= [];
      incident.additionalWitnesses.push({
        reporterName: isAnonymous
          ? `Anonim (${token})`
          : cleanText(input.reporterName ?? 'Warga Sekitar'),
        description,
        notes: description,
        mediaUrl: '',
        timestamp: isoNow(),
      });
      await saveIncident(client, incident);
      return incident;
    });

    if (!result) {
      return sendJson(res, 404, { success: false, message: 'Tiket insiden tidak ditemukan.' });
    }
    return sendJson(res, 200, {
      success: true,
      clustered: true,
      message: `Konfirmasi saksi berhasil ditambahkan ke tiket #${result.id}.`,
      data: enrichIncident(result),
    });
  }

  if (!cleanText(input.title) && !cleanText(input.category)) {
    return sendJson(res, 400, { success: false, message: 'Judul atau kategori wajib diisi.' });
  }

  const category = cleanText(input.category || 'accident').toLowerCase();
  const isSOS = parseBoolean(input.isSOS);
  const isAnonymous = parseBoolean(input.isAnonymous);
  const lat = Number.isFinite(Number(input.lat)) ? Number(input.lat) : 5.1802;
  const lng = Number.isFinite(Number(input.lng)) ? Number(input.lng) : 97.142;
  const mediaUrl =
    (await uploadMedia(file, 'reports', false, req)) || cleanText(input.mediaUrl) || sampleMediaUrl(category);
  const mediaType =
    file?.detectedMimeType?.startsWith('video/') || cleanText(input.mediaType) === 'video'
      ? 'video'
      : 'image';
  const now = isoNow();
  const token = isAnonymous ? createPdpToken(category) : '';

  const created = await withIncidentTransaction(async (client) => {
    let id = incidentId(isSOS);
    for (let attempt = 0; attempt < 10; attempt += 1) {
      const found = await client.query('SELECT 1 FROM incidents WHERE id = $1', [id]);
      if (found.rowCount === 0) break;
      id = incidentId(isSOS);
    }

    const matches = await findIncidents(client, category);
    const cluster = matches.find(
      (incident) =>
        haversineMeters(lat, lng, Number(incident.lat), Number(incident.lng)) <= 150,
    );

    if (cluster) {
      const distance = Math.round(haversineMeters(lat, lng, Number(cluster.lat), Number(cluster.lng)) * 10) / 10;
      cluster.witnessCount = Number(cluster.witnessCount ?? 1) + 1;
      cluster.isClustered = true;
      cluster.additionalWitnesses ??= [];
      cluster.additionalWitnesses.push({
        reporterName: isAnonymous
          ? `Anonim (${token})`
          : cleanText(input.reporterName || 'Warga Siaga'),
        mediaUrl,
        timestamp: now,
        description: cleanText(input.description || 'Konfirmasi visual kejadian serupa di lokasi.'),
        notes: cleanText(input.description || 'Konfirmasi visual kejadian serupa di lokasi.'),
        distanceMeters: distance,
      });
      if (isSOS) cluster.urgency = 'critical';
      cluster.dispatcherNotes = `[SMART CLUSTERING < 150m] ${cluster.witnessCount} saksi melaporkan insiden ini (jarak ${distance}m). Prioritas tervalidasi.`;
      cluster.nearestResponder = findNearestResponder(Number(cluster.lat), Number(cluster.lng), category);
      await saveIncident(client, cluster);
      return { incident: cluster, clustered: true, distance };
    }

    const nearest = findNearestResponder(lat, lng, category);
    const incident = {
      id,
      category,
      categoryLabel: categoryLabel(category),
      title: cleanText(input.title || `Laporan ${categoryLabel(category)}`),
      description: cleanText(input.description),
      locationName: cleanText(input.locationName) || 'Titik Lokasi GPS Terkunci',
      lat,
      lng,
      timestamp: now,
      createdTimestamp: now,
      verifiedAt: isSOS ? now : null,
      dispatchedAt: isSOS ? now : null,
      enRouteAt: null,
      onSceneAt: null,
      resolvedAt: null,
      responseTimeMinutes: null,
      witnessCount: 1,
      isClustered: false,
      additionalWitnesses: [],
      status: isSOS ? 'responding' : 'pending',
      officerStatus: isSOS ? 'dispatched' : '',
      assignedUnit: isSOS && nearest ? `[${nearest.code}] ${nearest.name}` : '',
      assignedOfficer: isSOS && nearest ? `Siaga Cepat ${nearest.code}` : '',
      officerNotes: '',
      urgency: cleanText(input.urgency) || (isSOS ? 'critical' : 'high'),
      isAnonymous,
      anonymousToken: token || null,
      autoPurgeDate: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000).toISOString(),
      reporterName: isAnonymous
        ? 'Anonim (Terlindungi UU PDP)'
        : cleanText(input.reporterName) || 'Warga Siaga',
      reporterPhone: isAnonymous ? 'Terenkripsi SHA-256' : cleanText(input.reporterPhone) || '-',
      mediaUrl,
      mediaType,
      resolutionMediaUrl: '',
      nearestResponder: nearest,
      dispatcherNotes: isSOS
        ? `PRIORITAS UTAMA SOS: Sinyal darurat aktif! Rekomendasi otomatis ke [${nearest.code}] (ETA ${nearest.etaMinutes} mnt).`
        : 'Laporan baru diterima dari aplikasi mobile. Menunggu verifikasi petugas Command Center.',
    };
    await saveIncident(client, incident);
    return { incident, clustered: false };
  });

  sendJson(res, created.clustered ? 200 : 201, {
    success: true,
    clustered: created.clustered,
    ...(created.distance !== undefined ? { distanceMeters: created.distance } : {}),
    message: created.clustered
      ? `Laporan digabungkan otomatis ke insiden aktif #${created.incident.id} (radius maksimal 150m).`
      : 'Laporan insiden berhasil dikirim ke Command Center.',
    data: enrichIncident(created.incident),
  });
}

async function handlePut(req, res) {
  const { fields } = await readRequest(req);
  const input = fields ?? {};
  const id = cleanText(input.id);
  const status = cleanText(input.status);
  const allowedStatuses = new Set(['pending', 'verified', 'responding', 'resolved', 'rejected']);
  if (!id || !allowedStatuses.has(status)) {
    return sendJson(res, 400, { success: false, message: 'ID insiden atau status tidak valid.' });
  }

  const updated = await withIncidentTransaction(async (client) => {
    const result = await client.query('SELECT payload FROM incidents WHERE id = $1 FOR UPDATE', [id]);
    const incident = result.rows[0]?.payload;
    if (!incident) return null;

    const now = isoNow();
    incident.status = status;
    if (status === 'pending') {
      incident.resolvedAt = null;
      if (input.officerStatus === undefined) incident.officerStatus = '';
    } else if (status === 'verified') {
      incident.verifiedAt ||= now;
      incident.resolvedAt = null;
      if (input.officerStatus === undefined) incident.officerStatus = '';
    } else if (status === 'rejected') {
      incident.resolvedAt = null;
      if (input.officerStatus === undefined) incident.officerStatus = '';
    } else if (status === 'responding') {
      incident.resolvedAt = null;
      incident.dispatchedAt ||= now;
      if (!incident.officerStatus || incident.officerStatus === 'resolved') {
        incident.officerStatus = 'dispatched';
      }
    } else if (status === 'resolved') {
      incident.resolvedAt ||= now;
      incident.officerStatus = 'resolved';
      incident.responseTimeMinutes ||= responseMinutesSince(
        incident.createdTimestamp || incident.timestamp,
        1.5,
        15,
      );
    }

    for (const key of [
      'dispatcherNotes',
      'assignedUnit',
      'assignedOfficer',
      'officerStatus',
      'officerNotes',
    ]) {
      if (input[key] !== undefined) incident[key] = cleanText(input[key]);
    }
    await saveIncident(client, incident);
    return incident;
  });

  if (!updated) return sendJson(res, 404, { success: false, message: 'Insiden tidak ditemukan.' });
  sendJson(res, 200, {
    success: true,
    message: 'Status insiden berhasil diperbarui.',
    data: enrichIncident(updated),
  });
}
