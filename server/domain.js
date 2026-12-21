import { createHash, randomUUID } from 'node:crypto';

export const stations = [
  {
    code: 'POS-DK-01',
    name: 'Pos Damkar Sektor Kota (Banda Sakti)',
    agency: 'fire',
    agencyLabel: 'Pemadam Kebakaran',
    lat: 5.1782,
    lng: 97.1445,
    address: 'Jl. T. Hamzah Bendahara, Kuta Blang, Banda Sakti, Lhokseumawe',
    personnelCount: 6,
    availableVehicles: ['Mobil Tangki 01', 'Rescue Van 01'],
  },
  {
    code: 'POS-DK-02',
    name: 'Pos Damkar Induk Alue Awe (Muara Dua)',
    agency: 'fire',
    agencyLabel: 'Pemadam Kebakaran',
    lat: 5.1342,
    lng: 97.1488,
    address: 'Jl. Elak, Lr. Tgk. Ie Bungong, Alue Awe, Muara Dua, Lhokseumawe',
    personnelCount: 8,
    availableVehicles: ['Mobil Tangki 02', 'Mobil Suplai Air 03'],
  },
  {
    code: 'POS-EMS-01',
    name: 'Markas PMI & PSC 119 Kota Lhokseumawe',
    agency: 'medical',
    agencyLabel: 'Medis & Ambulans PSC/PMI',
    lat: 5.1831,
    lng: 97.1498,
    address: 'Jl. Samudera, Mon Geudong, Banda Sakti, Lhokseumawe',
    personnelCount: 6,
    availableVehicles: ['Ambulans PMI 01', 'Motor First Responder'],
  },
  {
    code: 'POS-EMS-02',
    name: 'Posko IGD RSUD Cut Meutia',
    agency: 'medical',
    agencyLabel: 'Medis & Trauma Center',
    lat: 5.1222,
    lng: 97.1564,
    address: 'Jl. Banda Aceh-Medan Km. 6, Buket Rata, Blang Mangat, Lhokseumawe',
    personnelCount: 8,
    availableVehicles: ['Ambulans Trauma 01', 'Ambulans ICU 02'],
  },
  {
    code: 'POS-EMS-03',
    name: 'Posko IGD RS Arun Lhokseumawe',
    agency: 'medical',
    agencyLabel: 'Medis & Ambulans Muara Satu',
    lat: 5.2115,
    lng: 97.0608,
    address: 'Jl. Plaju, Komplek PT Arun, Batuphat Timur, Muara Satu, Lhokseumawe',
    personnelCount: 6,
    availableVehicles: ['Ambulans Arun 01', 'Unit Evakuasi Medis'],
  },
  {
    code: 'POLRES-01',
    name: 'SPKT Polres Lhokseumawe (Patroli Presisi)',
    agency: 'police',
    agencyLabel: 'Kepolisian Resor',
    lat: 5.1804,
    lng: 97.1222,
    address: 'Jl. Medan-Banda Aceh No. 1, Meunasah Mesjid, Muara Dua, Lhokseumawe',
    personnelCount: 10,
    availableVehicles: ['Patroli Sabhara 01', 'Unit Resmob 02'],
  },
  {
    code: 'POLSEK-01',
    name: 'Polsek Banda Sakti',
    agency: 'police',
    agencyLabel: 'Kepolisian Sektor',
    lat: 5.176,
    lng: 97.1407,
    address: 'Jl. Pase, Keude Aceh, Banda Sakti, Lhokseumawe',
    personnelCount: 8,
    availableVehicles: ['Patroli Presisi 01', 'Motor TRC 02'],
  },
  {
    code: 'POLSEK-02',
    name: 'Polsek Muara Satu',
    agency: 'police',
    agencyLabel: 'Kepolisian Sektor',
    lat: 5.2095,
    lng: 97.0715,
    address: 'Jl. Medan-Banda Aceh No. 82, Blang Pulo, Muara Satu, Lhokseumawe',
    personnelCount: 6,
    availableVehicles: ['Patroli Lantas 01', 'Motor Samapta 02'],
  },
  {
    code: 'POSKO-BPBD',
    name: 'Posko Induk TRC BPBD Kota Lhokseumawe',
    agency: 'disaster',
    agencyLabel: 'Penanggulangan Bencana',
    lat: 5.1336,
    lng: 97.1494,
    address: 'Jl. Elak, Lr. Tgk. Ie Bungong, Alue Awe, Muara Dua, Lhokseumawe',
    personnelCount: 8,
    availableVehicles: ['Truk Evakuasi TRC 01', 'Perahu Karet SAR'],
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

  const matchingStations = preferredAgency
    ? stations.filter((station) => station.agency === preferredAgency)
    : stations;
  const candidateStations = matchingStations.length > 0 ? matchingStations : stations;

  let best;
  let minDistanceKm = Number.POSITIVE_INFINITY;
  for (const station of candidateStations) {
    const distanceKm = haversineMeters(lat, lng, station.lat, station.lng) / 1000;
    if (distanceKm < minDistanceKm) {
      minDistanceKm = distanceKm;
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
  const base = 'https://siap-siaga-ten.vercel.app/images/incidents';
  return (
    {
      accident: `${base}/accident_cunda.jpg`,
      suspicious: `${base}/suspicious_panggoi.jpg`,
      fire: `${base}/fire_pasar_inpres.jpg`,
      crime: `${base}/crime_terminal.jpg`,
      disaster: `${base}/flood_pusong.jpg`,
      medical: `${base}/medical_unimal.jpg`,
    }[category] ?? `${base}/accident_cunda.jpg`
  );
}

export function responseMinutesSince(timestamp, minimum, maximum) {
  const created = new Date(timestamp || isoNow()).getTime();
  const minutes = Math.max(minimum, (Date.now() - created) / 60000);
  return Math.min(Math.round(minutes * 10) / 10, maximum);
}
