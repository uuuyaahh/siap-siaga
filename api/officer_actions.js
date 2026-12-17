import { randomUUID } from 'node:crypto';
import { uploadMedia } from '../server/blob.js';
import {
  cleanText,
  enrichIncident,
  isoNow,
  responseMinutesSince,
  stations,
} from '../server/domain.js';
import {
  listIncidents,
  saveIncident,
  withIncidentTransaction,
} from '../server/db.js';
import { readRequest, sendError, sendJson, setCorsHeaders } from '../server/http.js';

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
    sendJson(res, 405, { success: false, message: 'Metode HTTP tidak didukung.' });
  } catch (error) {
    sendError(res, error);
  }
}

async function handleGet(req, res) {
  const url = new URL(req.url, 'https://vercel.invalid');
  const query = { ...Object.fromEntries(url.searchParams), ...(req.query ?? {}) };
  const incidents = await listIncidents();

  if (query.action === 'get_stations') {
    const data = stations.map((station) => ({
      ...station,
      activeTasks: incidents.filter(
        (incident) =>
          incident.status !== 'resolved' &&
          incident.status !== 'rejected' &&
          String(incident.assignedUnit ?? '').includes(station.code),
      ).length,
    }));
    return sendJson(res, 200, { success: true, count: data.length, data });
  }

  if (query.action === 'get_stats') {
    const byCategory = {};
    let active = 0;
    let resolved = 0;
    let sosCount = 0;
    let duplicatesPrevented = 0;
    const responseTimes = [];

    for (const incident of incidents) {
      byCategory[incident.category ?? 'accident'] =
        (byCategory[incident.category ?? 'accident'] ?? 0) + 1;
      if (incident.status === 'resolved') resolved += 1;
      else if (incident.status !== 'rejected') active += 1;
      if (incident.id?.startsWith('SOS') || incident.urgency === 'critical') sosCount += 1;
      duplicatesPrevented += Math.max(0, Number(incident.witnessCount ?? 1) - 1);
      if (Number(incident.responseTimeMinutes) > 0) {
        responseTimes.push(Number(incident.responseTimeMinutes));
      }
    }

    const average =
      responseTimes.length > 0
        ? responseTimes.reduce((sum, value) => sum + value, 0) / responseTimes.length
        : 4.2;
    const goldenCompliant = responseTimes.filter((value) => value <= 10).length;
    return sendJson(res, 200, {
      success: true,
      data: {
        total: incidents.length,
        active,
        resolved,
        sosCount,
        duplicatesPrevented,
        avgResponseMinutes: Math.round(average * 10) / 10,
        goldenHourCompliancePct: responseTimes.length
          ? Math.round((goldenCompliant / responseTimes.length) * 100)
          : 100,
        byCategory,
      },
    });
  }

  const unitType = cleanText(query.unitType).toLowerCase();
  const unitCode = cleanText(query.unitCode).toUpperCase();
  const results = [];
  for (const incident of incidents) {
    if (incident.status === 'rejected') continue;
    const category = cleanText(incident.category).toLowerCase();
    const assignedUnit = cleanText(incident.assignedUnit).toUpperCase();
    const direct = Boolean(unitCode) && assignedUnit.includes(unitCode);
    let matches = true;
    if (unitType && unitType !== 'all') {
      const allowed = {
        medical: ['medical', 'accident'],
        fire: ['fire', 'disaster'],
        police: ['crime', 'suspicious', 'accident'],
        disaster: ['disaster', 'accident', 'fire'],
      }[unitType] ?? [];
      matches =
        direct ||
        allowed.includes(category) ||
        assignedUnit.toLowerCase().includes(unitType) ||
        incident.urgency === 'critical';
    }
    if (matches) results.push({ ...enrichIncident(incident), isDirectAssignment: direct });
  }

  results.sort((a, b) => {
    const resolved = Number(a.status === 'resolved') - Number(b.status === 'resolved');
    if (resolved) return resolved;
    const assigned = Number(Boolean(b.isDirectAssignment)) - Number(Boolean(a.isDirectAssignment));
    if (assigned) return assigned;
    const sos = Number(Boolean(b.id?.startsWith('SOS') || b.urgency === 'critical')) -
      Number(Boolean(a.id?.startsWith('SOS') || a.urgency === 'critical'));
    if (sos) return sos;
    return String(b.timestamp ?? '').localeCompare(String(a.timestamp ?? ''));
  });

  sendJson(res, 200, {
    success: true,
    count: results.length,
    serverTime: isoNow(),
    data: results,
  });
}

async function handlePost(req, res) {
  const { fields, file } = await readRequest(req);
  const input = fields ?? {};
  const action = cleanText(input.action || 'update_status');

  if (action === 'officer_login') {
    const unitCode = cleanText(input.unitCode).toUpperCase();
    const officerId = cleanText(input.officerId);
    const password = cleanText(input.password);
    const station = stations.find((item) => item.code === unitCode);
    if (!unitCode || !officerId || !password) {
      return sendJson(res, 400, {
        success: false,
        message: 'Kode pos unit, NRP/NIP, dan kata sandi wajib diisi.',
      });
    }
    if (!station) {
      return sendJson(res, 404, {
        success: false,
        message: `Kode pos/stasiun '${unitCode}' tidak terdaftar.`,
      });
    }
    if (password.length < 4) {
      return sendJson(res, 401, {
        success: false,
        message: 'Kata sandi personel minimal 4 karakter.',
      });
    }

    return sendJson(res, 200, {
      success: true,
      message: `Autentikasi dinas berhasil. Selamat bertugas di ${station.name}!`,
      data: {
        officerId,
        unitCode: station.code,
        unitName: station.name,
        agency: station.agency,
        agencyLabel: station.agencyLabel,
        address: station.address,
        availableVehicles: station.availableVehicles,
        tacticalRole: cleanText(input.tacticalRole || 'Komandan Regu'),
        lat: station.lat,
        lng: station.lng,
        sessionToken: `TACTICAL-${randomUUID().slice(0, 12).toUpperCase()}`,
        loginTime: isoNow(),
      },
    });
  }

  const id = cleanText(input.incidentId || input.id);
  if (!id) {
    return sendJson(res, 400, { success: false, message: 'ID insiden wajib disertakan.' });
  }

  const uploadedUrl =
    action === 'resolve_incident' ? await uploadMedia(file, 'resolutions', true, req) : '';
  const result = await withIncidentTransaction(async (client) => {
    const found = await client.query('SELECT payload FROM incidents WHERE id = $1 FOR UPDATE', [id]);
    const incident = found.rows[0]?.payload;
    if (!incident) return null;

    const now = isoNow();
    if (action === 'assign_unit') {
      incident.status = 'responding';
      incident.assignedUnit = cleanText(input.unitName || 'Armada Reaksi Cepat');
      incident.assignedOfficer = cleanText(input.officerName || 'Petugas Siaga');
      incident.officerStatus = 'dispatched';
      incident.resolvedAt = null;
      incident.verifiedAt ||= now;
      incident.dispatchedAt = now;
      incident.dispatcherNotes =
        cleanText(input.dispatcherNotes) ||
        `Unit ${incident.assignedUnit} ditugaskan oleh Command Center. Menunggu konfirmasi meluncur dari lapangan.`;
    } else if (action === 'update_status') {
      const status = cleanText(input.status || 'responding');
      const officerStatus = cleanText(input.officerStatus || 'en_route');
      incident.status = status;
      incident.officerStatus = officerStatus;
      if (status !== 'resolved') incident.resolvedAt = null;
      incident.verifiedAt ||= now;
      incident.dispatchedAt ||= now;
      if (cleanText(input.officerNotes)) incident.officerNotes = cleanText(input.officerNotes);
      if (cleanText(input.assignedUnit)) incident.assignedUnit = cleanText(input.assignedUnit);
      if (cleanText(input.assignedOfficer)) incident.assignedOfficer = cleanText(input.assignedOfficer);
      if (input.officerLat !== undefined && input.officerLng !== undefined) {
        incident.officerLat = Number(input.officerLat);
        incident.officerLng = Number(input.officerLng);
      }
      if (officerStatus === 'en_route') {
        incident.enRouteAt = now;
        incident.dispatcherNotes =
          'Petugas lapangan mengonfirmasi SEDANG MELUNCUR (En Route) ke titik koordinat TKP.';
      } else if (officerStatus === 'on_scene') {
        incident.enRouteAt ||= now;
        incident.onSceneAt = now;
        incident.responseTimeMinutes = responseMinutesSince(
          incident.createdTimestamp || incident.timestamp,
          1.2,
          14.5,
        );
        incident.dispatcherNotes = `Petugas lapangan telah TIBA DI TKP (waktu tanggap ${incident.responseTimeMinutes} menit) dan sedang melakukan penanganan.`;
      }
    } else if (action === 'resolve_incident') {
      incident.status = 'resolved';
      incident.officerStatus = 'resolved';
      incident.officerNotes =
        cleanText(input.officerNotes) ||
        'Penanganan darurat selesai tuntas di lokasi kejadian. Situasi aman terkendali.';
      incident.resolutionMediaUrl =
        uploadedUrl ||
        cleanText(input.resolutionMediaUrl) ||
        'https://images.unsplash.com/photo-1541888946425-d81bb19240f5?w=600&auto=format&fit=crop&q=80';
      incident.verifiedAt ||= now;
      incident.dispatchedAt ||= now;
      incident.enRouteAt ||= now;
      incident.onSceneAt ||= now;
      incident.resolvedAt = now;
      if (cleanText(input.assignedUnit)) incident.assignedUnit = cleanText(input.assignedUnit);
      if (cleanText(input.assignedOfficer)) incident.assignedOfficer = cleanText(input.assignedOfficer);
      incident.responseTimeMinutes ||= responseMinutesSince(
        incident.createdTimestamp || incident.timestamp,
        1.8,
        9.5,
      );
      incident.dispatcherNotes =
        'Laporan telah SELESAI (RESOLVED) ditangani oleh Petugas Lapangan. Berita acara & foto bukti tersimpan.';
    } else {
      const error = new Error(`Action tidak dikenal: ${action}`);
      error.statusCode = 400;
      throw error;
    }

    await saveIncident(client, incident);
    return incident;
  });

  if (!result) {
    return sendJson(res, 404, { success: false, message: `Insiden #${id} tidak ditemukan.` });
  }
  sendJson(res, 200, {
    success: true,
    message:
      action === 'assign_unit'
        ? `Insiden berhasil didisposisikan ke ${result.assignedUnit}.`
        : action === 'resolve_incident'
          ? 'Laporan insiden berhasil diselesaikan. Bukti penanganan tersimpan di Command Center.'
          : `Status operasional berhasil diperbarui menjadi ${result.officerStatus}.`,
    data: enrichIncident(result),
  });
}
