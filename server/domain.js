import { createHash, randomUUID } from 'node:crypto';

export const stations = [
  {
    code: 'POS-DK-01',
    name: 'Pos Damkar Sektor Kota (Banda Sakti)',
    agency: 'fire',
    agencyLabel: 'Pemadam Kebakaran',
    lat: 5.1785,
    lng: 97.144,
    address: 'Jl. Merdeka No. 10, Banda Sakti, Lhokseumawe',
    personnelCount: 6,
    availableVehicles: ['Mobil Tangki 01', 'Rescue Van 01'],
  },
  {
    code: 'POS-DK-02',
    name: 'Pos Damkar Sektor Muara Satu',
    agency: 'fire',
    agencyLabel: 'Pemadam Kebakaran',
    lat: 5.235,
    lng: 97.012,
    address: 'Jl. Medan-Banda Aceh Km. 260, Muara Satu',
    personnelCount: 4,
    availableVehicles: ['Mobil Tangki 02'],
  },
  {
    code: 'POS-EMS-01',
    name: 'Markas Ambulans PMI Kota',
    agency: 'medical',
    agencyLabel: 'Medis & Ambulans PSC/PMI',
    lat: 5.182,
    lng: 97.1405,
    address: 'Jl. Pase No. 4, Kota Lhokseumawe',
    personnelCount: 5,
    availableVehicles: ['Ambulans Medis 01', 'Motor First Responder'],
  },
  {
    code: 'POS-EMS-02',
    name: 'Posko IGD RSUD Cut Meutia',
    agency: 'medical',
    agencyLabel: 'Medis & Trauma Center',
    lat: 5.155,
    lng: 97.135,
    address: 'Jl. Banda Aceh-Medan, Buket Rata',
    personnelCount: 8,
    availableVehicles: ['Ambulans Trauma Center 01', 'Ambulans ICU 02'],
  },
  {
    code: 'POLSEK-01',
    name: 'Polsek Banda Sakti (Patroli Presisi)',
    agency: 'police',
    agencyLabel: 'Kepolisian Sektor',
    lat: 5.181,
    lng: 97.147,
    address: 'Jl. Samudera No. 12, Banda Sakti',
    personnelCount: 8,
    availableVehicles: ['Patroli Mobil Sabhara 01', 'Motor TRC 02'],
  },
  {
    code: 'POLSEK-02',
    name: 'Polsek Muara Satu (Patroli Presisi)',
    agency: 'police',
    agencyLabel: 'Kepolisian Sektor',
    lat: 5.239,
    lng: 97.015,
    address: 'Batuphat Barat, Muara Satu',
    personnelCount: 5,
    availableVehicles: ['Patroli Lantas 01'],
  },
  {
    code: 'POSKO-BPBD',
    name: 'Posko Induk TRC BPBD Kota',
    agency: 'disaster',
    agencyLabel: 'Penanggulangan Bencana',
    lat: 5.174,
    lng: 97.149,
    address: 'Jl. T. Hamzah Bendahara, Lhokseumawe',
    personnelCount: 7,
    availableVehicles: ['Truk Evakuasi 01', 'Perahu Karet SAR'],
  },
];

export function cleanText(value) {
  return String(value ?? '').trim();
}

export function parseBoolean(value, fallback = false) {
  if (value === undefined || value === null || value === '') return fallback;
  return value === true || String(value).toLowerCase() === 'true' || String(value) === '1';
}

export function isoNow() {
  return new Date().toISOString();
}

export function createPdpToken(seed = '') {
  return `PDP-SHA256-${createHash('sha256')
    .update(`${seed}:${randomUUID()}:${Date.now()}`)
    .digest('hex')
    .slice(0, 10)
    .toUpperCase()}`;
}

export function haversineMeters(lat1, lng1, lat2, lng2) {
  const radians = (value) => (value * Math.PI) / 180;
  const dLat = radians(lat2 - lat1);
  const dLng = radians(lng2 - lng1);
  const a =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(radians(lat1)) * Math.cos(radians(lat2)) * Math.sin(dLng / 2) ** 2;
  return 6371000 * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}

export function findNearestResponder(lat, lng, category) {
  const preferredAgency = {
    fire: 'fire',
    medical: 'medical',
    accident: 'medical',
    crime: 'police',
    suspicious: 'police',
    disaster: 'disaster',
  }[category];

  let best;
  let minScore = Number.POSITIVE_INFINITY;
  for (const station of stations) {
    const distanceKm = haversineMeters(lat, lng, station.lat, station.lng) / 1000;
    const score = preferredAgency === station.agency ? distanceKm * 0.85 : distanceKm;
    if (score < minScore) {
      minScore = score;
      best = {
        code: station.code,
        name: station.name,
        agency: station.agency,
        distanceKm: Number(distanceKm.toFixed(2)),
        etaMinutes: Math.round(Math.max(1.2, (distanceKm / 40) * 60) * 10) / 10,
      };
    }
  }
  return best;
}

export function enrichIncident(incident) {
  return {
    ...incident,
    nearestResponder:
      incident.nearestResponder ??
      findNearestResponder(
        Number(incident.lat ?? 5.1802),
        Number(incident.lng ?? 97.142),
        incident.category ?? 'accident',
      ),
  };
}

export function incidentId(isSOS, year = new Date().getFullYear()) {
  const random = Math.floor(100 + Math.random() * 900);
  return `${isSOS ? 'SOS' : 'INC'}-${year}-${random}`;
}

export function categoryLabel(category) {
  return (
    {
      accident: 'Kecelakaan Lalu Lintas',
      suspicious: 'Aktivitas Mencurigakan',
      fire: 'Kebakaran',
      crime: 'Tindak Kriminalitas',
      disaster: 'Bencana Alam / Banjir',
      medical: 'Medis & Ambulans',
    }[category] ?? 'Laporan Insiden'
  );
}

export function sampleMediaUrl(category) {
  return (
    {
      accident: 'https://images.unsplash.com/photo-1590556409324-aa1d726e5c3c?w=600&auto=format&fit=crop&q=80',
      suspicious: 'https://images.unsplash.com/photo-1509198397868-475647b2a1e5?w=600&auto=format&fit=crop&q=80',
      fire: 'https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?w=600&auto=format&fit=crop&q=80',
      crime: 'https://images.unsplash.com/photo-1589829545856-d10d557cf95f?w=600&auto=format&fit=crop&q=80',
      disaster: 'https://images.unsplash.com/photo-1527482797697-8795b05a13fe?w=600&auto=format&fit=crop&q=80',
      medical: 'https://images.unsplash.com/photo-1587745416684-47953f16f02f?w=600&auto=format&fit=crop&q=80',
    }[category] ?? 'https://images.unsplash.com/photo-1590556409324-aa1d726e5c3c?w=600&auto=format&fit=crop&q=80'
  );
}

export function responseMinutesSince(timestamp, minimum, maximum) {
  const created = new Date(timestamp || isoNow()).getTime();
  const minutes = Math.max(minimum, (Date.now() - created) / 60000);
  return Math.min(Math.round(minutes * 10) / 10, maximum);
}
