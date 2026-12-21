/**
 * Siap Siaga — Web GIS Command Center & Executive Analytics (EOC v2.0)
 * Real-time Common Operational Picture (COP), Haversine Smart Clustering (< 150m),
 * Golden Hour SLA Compliance, UU PDP No. 27/2022 SHA-256 Privacy, & Quad-Agency Dispatch.
 */

const AppState = {
  incidents: [],
  currentRole: 'dispatcher',
  selectedIncidentId: null,
  queueFilter: 'all',
  queueSearch: '',
  audioMuted: false,
  currentTileKey: 'dark',
  layersVisible: {
    stations: true,
    patrols: true,
    clusterRing: true
  },
  centerCoords: { lat: 5.1802, lng: 97.1420 },
  maps: {
    dispatcher: null,
    admin: null,
    tileLayer: null
  },
  markers: {
    dispatcher: [],
    admin: [],
    stations: [],
    patrols: [],
    routeLine: null,
    routeOriginUnit: null,
    routeTargetIncident: null,
    clusterCircle: null
  },
  charts: {
    categories: null,
    agencies: null
  },
  lastIncidentsHash: '',
  dispatchDrafts: {}
};

const DISPATCH_UNIT_OPTIONS = [
  { code: 'POS-EMS-01', value: '[POS-EMS-01] Markas PMI & PSC 119 Kota Lhokseumawe', label: '🚑 [POS-EMS-01] PMI & PSC 119 Kota' },
  { code: 'POS-EMS-02', value: '[POS-EMS-02] Posko IGD RSUD Cut Meutia', label: '🏥 [POS-EMS-02] IGD RSUD Cut Meutia' },
  { code: 'POS-EMS-03', value: '[POS-EMS-03] Posko IGD RS Arun Lhokseumawe', label: '🏥 [POS-EMS-03] IGD RS Arun Muara Satu' },
  { code: 'POS-DK-01', value: '[POS-DK-01] Pos Damkar Sektor Kota (Banda Sakti)', label: '🚒 [POS-DK-01] Damkar Sektor Kota' },
  { code: 'POS-DK-02', value: '[POS-DK-02] Pos Damkar Induk Alue Awe (Muara Dua)', label: '🚒 [POS-DK-02] Damkar Induk Alue Awe' },
  { code: 'POLRES-01', value: '[POLRES-01] SPKT Polres Lhokseumawe (Patroli Presisi)', label: '🚓 [POLRES-01] SPKT Polres Lhokseumawe' },
  { code: 'POLSEK-01', value: '[POLSEK-01] Polsek Banda Sakti', label: '🚓 [POLSEK-01] Polsek Banda Sakti' },
  { code: 'POLSEK-02', value: '[POLSEK-02] Polsek Muara Satu', label: '🚓 [POLSEK-02] Polsek Muara Satu' },
  { code: 'POSKO-BPBD', value: '[POSKO-BPBD] Posko Induk TRC BPBD Kota Lhokseumawe', label: '🛡️ [POSKO-BPBD] TRC BPBD Kota' }
];

function getDefaultDispatchUnitForCategory(category) {
  if (category === 'fire') return '[POS-DK-01] Pos Damkar Sektor Kota (Banda Sakti)';
  if (category === 'crime' || category === 'suspicious') return '[POLRES-01] SPKT Polres Lhokseumawe (Patroli Presisi)';
  if (category === 'disaster') return '[POSKO-BPBD] Posko Induk TRC BPBD Kota Lhokseumawe';
  return '[POS-EMS-01] Markas PMI & PSC 119 Kota Lhokseumawe';
}

function getSelectedDispatchUnit(inc) {
  if (!inc) return DISPATCH_UNIT_OPTIONS[0].value;
  const draft = AppState.dispatchDrafts[inc.id];
  if (draft && draft.unit) return draft.unit;

  const assigned = (inc.assignedUnit || '').trim();
  if (assigned) {
    const exactMatch = DISPATCH_UNIT_OPTIONS.find((opt) => opt.value === assigned);
    if (exactMatch) return exactMatch.value;
    const codeMatch = DISPATCH_UNIT_OPTIONS.find((opt) => assigned.includes(opt.code));
    if (codeMatch) return codeMatch.value;
    return assigned;
  }

  return getDefaultDispatchUnitForCategory(inc.category);
}

window.onDispatchDraftChange = function (incidentId, field, value) {
  if (!incidentId) return;
  if (!AppState.dispatchDrafts[incidentId]) {
    AppState.dispatchDrafts[incidentId] = {};
  }
  AppState.dispatchDrafts[incidentId][field] = value;
};

function escapeHtml(val) {
  return String(val ?? '')
    .replace(/&/g, '&amp;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;');
}

function sanitizeMediaUrl(url) {
  const raw = String(url ?? '').trim();
  if (!raw) return '';
  if (/^(https?:\/\/|\/|\.\/|api\/|assets\/|icons\/)/i.test(raw)) {
    return raw;
  }
  return '';
}

const TILE_PROVIDERS = {
  dark: {
    url: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    attribution: '&copy; OpenStreetMap Contributors • Tactical Dark Radar',
    darkFilter: true
  },
  street: {
    url: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    attribution: '&copy; OpenStreetMap Contributors',
    darkFilter: false
  },
  satellite: {
    url: 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
    attribution: '&copy; Esri World Imagery',
    darkFilter: false
  }
};

const STATIONS = [
  {
    code: 'POS-DK-01',
    name: 'Pos Damkar Sektor Kota (Banda Sakti)',
    agency: 'fire',
    lat: 5.1782,
    lng: 97.1445,
    address: 'Jl. T. Hamzah Bendahara, Kuta Blang, Banda Sakti, Lhokseumawe',
    personnelCount: 6,
    availableVehicles: ['Mobil Tangki 01', 'Rescue Van 01'],
    icon: 'fire-extinguisher',
    color: '#ef4444'
  },
  {
    code: 'POS-DK-02',
    name: 'Pos Damkar Induk Alue Awe (Muara Dua)',
    agency: 'fire',
    lat: 5.1342,
    lng: 97.1488,
    address: 'Jl. Elak, Lr. Tgk. Ie Bungong, Alue Awe, Muara Dua, Lhokseumawe',
    personnelCount: 8,
    availableVehicles: ['Mobil Tangki 02', 'Mobil Suplai Air 03'],
    icon: 'fire-extinguisher',
    color: '#ef4444'
  },
  {
    code: 'POS-EMS-01',
    name: 'Markas PMI & PSC 119 Kota Lhokseumawe',
    agency: 'medical',
    lat: 5.1831,
    lng: 97.1498,
    address: 'Jl. Samudera, Mon Geudong, Banda Sakti, Lhokseumawe',
    personnelCount: 6,
    availableVehicles: ['Ambulans PMI 01', 'Motor First Responder'],
    icon: 'truck-medical',
    color: '#10b981'
  },
  {
    code: 'POS-EMS-02',
    name: 'Posko IGD RSUD Cut Meutia',
    agency: 'medical',
    lat: 5.1222,
    lng: 97.1564,
    address: 'Jl. Banda Aceh-Medan Km. 6, Buket Rata, Blang Mangat, Lhokseumawe',
    personnelCount: 8,
    availableVehicles: ['Ambulans Trauma 01', 'Ambulans ICU 02'],
    icon: 'hospital',
    color: '#10b981'
  },
  {
    code: 'POS-EMS-03',
    name: 'Posko IGD RS Arun Lhokseumawe',
    agency: 'medical',
    lat: 5.2115,
    lng: 97.0608,
    address: 'Jl. Plaju, Komplek PT Arun, Batuphat Timur, Muara Satu, Lhokseumawe',
    personnelCount: 6,
    availableVehicles: ['Ambulans Arun 01', 'Unit Evakuasi Medis'],
    icon: 'hospital',
    color: '#10b981'
  },
  {
    code: 'POLRES-01',
    name: 'SPKT Polres Lhokseumawe (Patroli Presisi)',
    agency: 'police',
    lat: 5.1804,
    lng: 97.1222,
    address: 'Jl. Medan-Banda Aceh No. 1, Meunasah Mesjid, Muara Dua, Lhokseumawe',
    personnelCount: 10,
    availableVehicles: ['Patroli Sabhara 01', 'Unit Resmob 02'],
    icon: 'shield-halved',
    color: '#3b82f6'
  },
  {
    code: 'POLSEK-01',
    name: 'Polsek Banda Sakti',
    agency: 'police',
    lat: 5.1760,
    lng: 97.1407,
    address: 'Jl. Pase, Keude Aceh, Banda Sakti, Lhokseumawe',
    personnelCount: 8,
    availableVehicles: ['Patroli Presisi 01', 'Motor TRC 02'],
    icon: 'shield-halved',
    color: '#3b82f6'
  },
  {
    code: 'POLSEK-02',
    name: 'Polsek Muara Satu',
    agency: 'police',
    lat: 5.2095,
    lng: 97.0715,
    address: 'Jl. Medan-Banda Aceh No. 82, Blang Pulo, Muara Satu, Lhokseumawe',
    personnelCount: 6,
    availableVehicles: ['Patroli Lantas 01', 'Motor Samapta 02'],
    icon: 'shield-halved',
    color: '#3b82f6'
  },
  {
    code: 'POSKO-BPBD',
    name: 'Posko Induk TRC BPBD Kota Lhokseumawe',
    agency: 'disaster',
    lat: 5.1336,
    lng: 97.1494,
    address: 'Jl. Elak, Lr. Tgk. Ie Bungong, Alue Awe, Muara Dua, Lhokseumawe',
    personnelCount: 8,
    availableVehicles: ['Truk Evakuasi TRC 01', 'Perahu Karet SAR'],
    icon: 'helmet-safety',
    color: '#f59e0b'
  }
];

const PATROL_UNITS = [
  {
    code: 'PATROLI-LANTAS-01',
    name: 'Patroli Satlantas Banda Sakti',
    corridor: 'Jl. Merdeka – Jl. Samudera – Jl. Panglateh – Jl. Pase – Jl. Stadion',
    agency: 'police',
    icon: 'car-on',
    color: '#3b82f6',
    officer: 'Aipda Hendra & Bripka Rudi',
    lat: 5.180200,
    lng: 97.142200,
    speedKmH: 38,
    status: 'Patroli Bergerak (Siaga)'
  },
  {
    code: 'PATROLI-SABHARA-02',
    name: 'Tim Reaksi Cepat Sabhara',
    corridor: 'Jl. Raya Medan–Banda Aceh (Jalan Lintas) – Jl. Merdeka Barat – Jl. Stadion – Jl. Pase',
    agency: 'police',
    icon: 'motorcycle',
    color: '#8b5cf6',
    officer: 'Briptu Ilham & Bripda Rizki',
    lat: 5.177000,
    lng: 97.138500,
    speedKmH: 42,
    status: 'Patroli Kring Malam'
  },
  {
    code: 'AMBULANS-PMI-01',
    name: 'Ambulans Mobile PMI Siaga',
    corridor: 'Jl. Merdeka – Jl. Listrik – Jl. Darussalam – Jl. Malikussaleh – Jl. Samudera',
    agency: 'medical',
    icon: 'truck-medical',
    color: '#10b981',
    officer: 'dr. Faisal & Ns. Maya',
    lat: 5.182000,
    lng: 97.140500,
    speedKmH: 35,
    status: 'Standby Medis Mobile'
  },
  {
    code: 'DAMKAR-QUICK-01',
    name: 'Rescue Van Quick Damkar',
    corridor: 'Jl. Panglateh – Jl. Merdeka – Jl. Perdagangan – Jl. Sukaramai – Jl. Pase – Jl. Reklamasi',
    agency: 'fire',
    icon: 'fire-flame-curved',
    faIcon: 'truck-droplet',
    color: '#ef4444',
    officer: 'Danru Taufik & 3 Personel',
    lat: 5.178500,
    lng: 97.144000,
    speedKmH: 36,
    status: 'Siaga Hidran Sektor Kota'
  }
];

// --- GEOSPATIAL MATH ---
function haversineDistanceKm(lat1, lon1, lat2, lon2) {
  const R = 6371;
  const dLat = ((lat2 - lat1) * Math.PI) / 180;
  const dLon = ((lon2 - lon1) * Math.PI) / 180;
  const a =
    Math.sin(dLat / 2) * Math.sin(dLat / 2) +
    Math.cos((lat1 * Math.PI) / 180) *
      Math.cos((lat2 * Math.PI) / 180) *
      Math.sin(dLon / 2) *
      Math.sin(dLon / 2);
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  return R * c;
}

const PATROL_VISUAL_SPEED_SCALE = 2.0;

function initPatrolRoadRoutes() {
  const routeMap = (typeof window !== 'undefined' && window.PATROL_ROAD_ROUTES) ? window.PATROL_ROAD_ROUTES : {};
  PATROL_UNITS.forEach((unit) => {
    const rawPts = Array.isArray(routeMap[unit.code]) && routeMap[unit.code].length >= 2
      ? routeMap[unit.code]
      : [[unit.lat, unit.lng], [unit.lat, unit.lng]];

    unit.routePoints = rawPts;
    unit.segmentLengths = [];
    unit.cumulativeLengths = [0];
    let totalM = 0;

    for (let i = 0; i < rawPts.length - 1; i++) {
      const segM = haversineDistanceKm(rawPts[i][0], rawPts[i][1], rawPts[i + 1][0], rawPts[i + 1][1]) * 1000;
      unit.segmentLengths.push(segM);
      totalM += segM;
      unit.cumulativeLengths.push(totalM);
    }

    unit.totalLengthM = totalM;
    unit.distanceM = 0;
    unit.lat = rawPts[0][0];
    unit.lng = rawPts[0][1];
  });
}

function getPatrolPointAtDistance(unit, distM) {
  const pts = unit.routePoints;
  const total = unit.totalLengthM;
  if (!pts || pts.length < 2 || !total || total <= 0) {
    return [unit.lat, unit.lng];
  }

  const wrapped = ((distM % total) + total) % total;
  const cum = unit.cumulativeLengths;
  let lo = 0;
  let hi = unit.segmentLengths.length - 1;

  while (lo < hi) {
    const mid = (lo + hi) >> 1;
    if (cum[mid + 1] <= wrapped) {
      lo = mid + 1;
    } else {
      hi = mid;
    }
  }

  const segLen = unit.segmentLengths[lo];
  const t = segLen > 0 ? (wrapped - cum[lo]) / segLen : 0;
  const p0 = pts[lo];
  const p1 = pts[lo + 1];
  return [
    p0[0] + (p1[0] - p0[0]) * t,
    p0[1] + (p1[1] - p0[1]) * t
  ];
}

initPatrolRoadRoutes();

function getNearestStation(incident) {
  let nearest = null;
  let min = Infinity;
  STATIONS.forEach((s) => {
    const d = haversineDistanceKm(incident.lat, incident.lng, s.lat, s.lng);
    if (d < min) {
      min = d;
      nearest = { ...s, distanceKm: d, etaMinutes: Math.max(1.2, (d / 40) * 60) };
    }
  });
  return nearest;
}

function getNearestPatrol(incident) {
  let nearest = null;
  let min = Infinity;
  PATROL_UNITS.forEach((p) => {
    const d = haversineDistanceKm(incident.lat, incident.lng, p.lat, p.lng);
    if (d < min) {
      min = d;
      nearest = { ...p, distanceKm: d, etaMinutes: Math.max(1.0, (d / 42) * 60) };
    }
  });
  return nearest;
}

function getClosestResponder(incident) {
  const stn = getNearestStation(incident);
  const ptl = getNearestPatrol(incident);
  if (!ptl) return stn;
  if (!stn) return ptl;
  return ptl.distanceKm < stn.distanceKm ? ptl : stn;
}

function getSelectedIncident() {
  if (AppState.selectedIncidentId) {
    const found = AppState.incidents.find((i) => i.id === AppState.selectedIncidentId);
    if (found) return found;
  }
  return AppState.incidents[0] || null;
}

// --- TIME HELPERS ---
function formatTimeHM(isoString) {
  if (!isoString) return '-';
  try {
    const d = new Date(isoString);
    if (isNaN(d.getTime())) return '-';
    return d.toLocaleTimeString('id-ID', { hour: '2-digit', minute: '2-digit', second: '2-digit' }) + ' WIB';
  } catch (_) {
    return '-';
  }
}

function formatRelativeTime(isoString) {
  if (!isoString) return 'Baru saja';
  const diffSec = Math.max(0, Math.floor((Date.now() - new Date(isoString).getTime()) / 1000));
  if (diffSec < 60) return `${diffSec} dtk lalu`;
  const diffMin = Math.floor(diffSec / 60);
  if (diffMin < 60) return `${diffMin} mnt lalu`;
  const diffHour = Math.floor(diffMin / 60);
  if (diffHour < 24) return `${diffHour} jam lalu`;
  return new Date(isoString).toLocaleDateString('id-ID');
}

function startLiveClock() {
  const clockEl = document.getElementById('live-clock-display');
  const tick = () => {
    if (clockEl) {
      clockEl.textContent = new Date().toLocaleTimeString('id-ID', {
        hour: '2-digit',
        minute: '2-digit',
        second: '2-digit'
      }) + ' WIB';
    }
  };
  tick();
  setInterval(tick, 1000);
}

// --- INITIALIZATION ---
document.addEventListener('DOMContentLoaded', () => {
  if ('serviceWorker' in navigator) {
    navigator.serviceWorker.register('sw.js').catch(() => {});
  }
  startLiveClock();
  initRoleSwitcher();
  initDispatcherMap();
  loadData();

  setInterval(() => {
    if (document.visibilityState === 'visible') {
      pollLatestIncidents();
    }
  }, 2000);
});

// --- AUDIO ALERT SYNTHESIZER ---
const SoundFX = {
  audioCtx: null,
  getAudioContext() {
    if (!this.audioCtx) {
      this.audioCtx = new (window.AudioContext || window.webkitAudioContext)();
    }
    if (this.audioCtx.state === 'suspended') {
      this.audioCtx.resume();
    }
    return this.audioCtx;
  },
  playAlert(type = 'beep') {
    if (AppState.audioMuted) return;
    try {
      const ctx = this.getAudioContext();
      const osc = ctx.createOscillator();
      const gain = ctx.createGain();
      osc.connect(gain);
      gain.connect(ctx.destination);
      const now = ctx.currentTime;

      if (type === 'siren') {
        osc.type = 'sawtooth';
        osc.frequency.setValueAtTime(860, now);
        osc.frequency.linearRampToValueAtTime(590, now + 0.25);
        osc.frequency.linearRampToValueAtTime(860, now + 0.5);
        osc.frequency.linearRampToValueAtTime(590, now + 0.75);
        osc.frequency.linearRampToValueAtTime(880, now + 1.0);
        gain.gain.setValueAtTime(0.22, now);
        gain.gain.linearRampToValueAtTime(0.01, now + 1.05);
        osc.start(now);
        osc.stop(now + 1.05);
        return;
      }

      osc.type = 'sine';
      osc.frequency.setValueAtTime(type === 'success' ? 880 : 660, now);
      gain.gain.setValueAtTime(0.2, now);
      gain.gain.exponentialRampToValueAtTime(0.01, now + 0.24);
      osc.start(now);
      osc.stop(now + 0.24);
    } catch (_) {}
  }
};

window.toggleAudioMute = function () {
  AppState.audioMuted = !AppState.audioMuted;
  const btn = document.getElementById('btn-audio-toggle');
  if (btn) {
    btn.classList.toggle('active', !AppState.audioMuted);
    btn.innerHTML = `<i class="fas ${AppState.audioMuted ? 'fa-volume-mute' : 'fa-volume-up'}"></i>`;
  }
  showToast(
    AppState.audioMuted ? 'Suara sirine darurat dinonaktifkan.' : 'Suara sirine darurat diaktifkan.',
    'info',
    'Pengaturan Audio'
  );
};

// --- TOAST NOTIFICATIONS ---
function showToast(message, type = 'info', title = 'Pemberitahuan Sistem') {
  const container = document.getElementById('toast-container');
  if (!container) return;

  const icons = {
    info: 'fa-circle-info',
    success: 'fa-circle-check',
    warning: 'fa-triangle-exclamation',
    danger: 'fa-radiation'
  };

  const toast = document.createElement('div');
  toast.className = `toast toast-${type}`;
  toast.innerHTML = `
    <i class="fas ${icons[type] || 'fa-bell'} fa-lg" style="color:${type === 'danger' ? '#ef4444' : type === 'success' ? '#10b981' : type === 'warning' ? '#f59e0b' : '#38bdf8'}"></i>
    <div style="flex:1">
      <div style="font-weight:800;font-size:0.82rem">${title}</div>
      <div style="font-size:0.76rem;color:#cbd5e1;margin-top:2px">${message}</div>
    </div>
    <button style="background:none;border:none;color:#94a3b8;cursor:pointer;padding:4px" onclick="this.parentElement.remove()">
      <i class="fas fa-times"></i>
    </button>
  `;
  container.appendChild(toast);
  setTimeout(() => {
    toast.style.opacity = '0';
    toast.style.transform = 'translateX(100%)';
    toast.style.transition = 'all 0.28s ease';
    setTimeout(() => toast.remove(), 280);
  }, 4500);
}

// --- API SYNC ---
async function loadData() {
  try {
    const res = await fetch('api/incidents.php', { cache: 'no-store' });
    if (res.ok) {
      const json = await res.json();
      if (json.success && Array.isArray(json.data)) {
        AppState.incidents = json.data;
        if (!AppState.selectedIncidentId && AppState.incidents.length > 0) {
          AppState.selectedIncidentId = AppState.incidents[0].id;
        }
        AppState.lastIncidentsHash = JSON.stringify(AppState.incidents);
        saveDataLocally();
        setSyncOnline(true);
        renderAll({ forceDetail: true });
        return;
      }
    }
  } catch (e) {
    setSyncOnline(false);
  }

  const saved = localStorage.getItem('siaga_incidents_data');
  if (saved) {
    try {
      AppState.incidents = JSON.parse(saved);
    } catch (_) {}
  }
  AppState.lastIncidentsHash = JSON.stringify(AppState.incidents);
  renderAll({ forceDetail: true });
}

let isPollingIncidents = false;

async function pollLatestIncidents() {
  if (isPollingIncidents) return;
  isPollingIncidents = true;
  try {
    const res = await fetch('api/incidents.php', { cache: 'no-store' });
    if (!res.ok) return;
    const json = await res.json();
    if (!json.success || !Array.isArray(json.data)) return;

    setSyncOnline(true);
    const nextHash = JSON.stringify(json.data);
    if (nextHash === AppState.lastIncidentsHash) {
      return;
    }

    const prevIds = new Set(AppState.incidents.map((i) => i.id));
    const prevWitnessTotal = AppState.incidents.reduce((acc, i) => acc + (parseInt(i.witnessCount, 10) || 1), 0);

    AppState.incidents = json.data;
    AppState.lastIncidentsHash = nextHash;
    saveDataLocally();

    const newItems = json.data.filter((i) => !prevIds.has(i.id));
    const newWitnessTotal = json.data.reduce((acc, i) => acc + (parseInt(i.witnessCount, 10) || 1), 0);

    if (newItems.length > 0) {
      const newest = newItems[0];
      const isSOS = newest.id.startsWith('SOS') || newest.urgency === 'critical';
      if (isSOS) {
        showToast(
          `🚨 [${newest.id}] ${newest.title} di ${newest.locationName}!`,
          'danger',
          'ALARM SINYAL SOS PRIORITAS UTAMA'
        );
        SoundFX.playAlert('siren');
        AppState.selectedIncidentId = newest.id;
        if (AppState.maps.dispatcher) {
          AppState.maps.dispatcher.setView([newest.lat, newest.lng], 16);
        }
      } else {
        showToast(`Laporan baru #${newest.id} diterima dari Aplikasi Mobile.`, 'warning', 'Laporan Masuk');
        SoundFX.playAlert('beep');
      }
    } else if (newWitnessTotal > prevWitnessTotal) {
      showToast(
        'Smart Clustering (< 150m) menggabungkan saksi baru ke insiden aktif.',
        'warning',
        'Anti-Duplikasi Haversine Aktif'
      );
      SoundFX.playAlert('beep');
    }

    renderAll();
  } catch (_) {
    setSyncOnline(false);
  } finally {
    isPollingIncidents = false;
  }
}

function setSyncOnline(online) {
  const pill = document.getElementById('api-sync-pill');
  const label = document.getElementById('api-sync-label');
  if (!pill || !label) return;
  if (online) {
    pill.style.background = 'rgba(16, 185, 129, 0.12)';
    pill.style.borderColor = 'rgba(16, 185, 129, 0.35)';
    pill.style.color = '#34d399';
    label.textContent = 'Mobile Sync Aktif';
  } else {
    pill.style.background = 'rgba(245, 158, 11, 0.14)';
    pill.style.borderColor = 'rgba(245, 158, 11, 0.4)';
    pill.style.color = '#fbbf24';
    label.textContent = 'Mode Cache Lokal';
  }
}

function saveDataLocally() {
  localStorage.setItem('siaga_incidents_data', JSON.stringify(AppState.incidents));
}

// --- VIEW SWITCHER ---
function initRoleSwitcher() {
  document.querySelectorAll('.role-btn').forEach((btn) => {
    btn.addEventListener('click', () => switchView(btn.dataset.role));
  });
}

window.switchView = function (role) {
  AppState.currentRole = role;
  document.querySelectorAll('.role-btn').forEach((b) => b.classList.toggle('active', b.dataset.role === role));
  document.querySelectorAll('.app-view').forEach((v) => v.classList.remove('active'));

  const target = document.getElementById(`view-${role}`);
  if (target) target.classList.add('active');

  setTimeout(() => {
    if (role === 'dispatcher') {
      initDispatcherMap();
      if (AppState.maps.dispatcher) AppState.maps.dispatcher.invalidateSize();
    } else if (role === 'admin') {
      initAdminMap();
      if (AppState.maps.admin) AppState.maps.admin.invalidateSize();
      renderAdminCharts();
    }
  }, 80);

  renderAll();
};

// --- LEAFLET TACTICAL RADAR ---
const MapIcons = {
  createIncidentIcon(incident) {
    const colors = {
      accident: '#ef4444',
      suspicious: '#f59e0b',
      fire: '#dc2626',
      disaster: '#3b82f6',
      crime: '#8b5cf6',
      medical: '#10b981'
    };
    const icons = {
      accident: 'car-burst',
      suspicious: 'user-secret',
      fire: 'fire-flame-curved',
      disaster: 'house-tsunami',
      crime: 'shield-halved',
      medical: 'heart-pulse'
    };
    const isResolved = incident.status === 'resolved';
    const color = isResolved ? '#059669' : colors[incident.category] || '#ef4444';
    const iconName = isResolved ? 'check' : icons[incident.category] || 'triangle-exclamation';
    const isSOS = !isResolved && (incident.id.startsWith('SOS') || incident.urgency === 'critical');

    return L.divIcon({
      className: 'custom-leaflet-marker',
      html: `
        <div style="position:relative;width:40px;height:40px;display:flex;align-items:center;justify-content:center">
          ${isSOS ? `<div style="position:absolute;inset:-4px;border-radius:50%;background:${color}44;border:1.5px solid ${color};animation:radarPulseWave 1.6s infinite"></div>` : ''}
          <div style="width:36px;height:36px;background:${color};border-radius:50%;border:2.5px solid #ffffff;box-shadow:0 0 16px ${color};display:flex;align-items:center;justify-content:center;color:white;font-size:15px;position:relative;z-index:2">
            <i class="fas fa-${iconName}"></i>
          </div>
        </div>
      `,
      iconSize: [40, 40],
      iconAnchor: [20, 20],
      popupAnchor: [0, -20]
    });
  }
};

function initDispatcherMap() {
  const container = document.getElementById('map-dispatcher');
  if (!container) return;

  if (!AppState.maps.dispatcher) {
    AppState.maps.dispatcher = L.map('map-dispatcher', { zoomControl: true }).setView(
      [AppState.centerCoords.lat, AppState.centerCoords.lng],
      14
    );
    const provider = TILE_PROVIDERS[AppState.currentTileKey];
    container.classList.toggle('map-dark-radar', Boolean(provider.darkFilter));
    AppState.maps.tileLayer = L.tileLayer(provider.url, {
      attribution: provider.attribution,
      maxZoom: 19
    }).addTo(AppState.maps.dispatcher);

    AppState.maps.dispatcher.on('mousemove', (e) => {
      const lbl = document.getElementById('radar-cursor-coords');
      if (lbl) {
        lbl.textContent = `Radar Cursor: ${e.latlng.lat.toFixed(5)}° N, ${e.latlng.lng.toFixed(5)}° E`;
      }
    });

    AppState.maps.dispatcher.on('zoomstart', () => {
      isDispatcherMapZooming = true;
    });
    AppState.maps.dispatcher.on('zoomend', () => {
      isDispatcherMapZooming = false;
      syncPatrolMarkerPositions();
    });
  }

  renderDispatcherMapLayers();
  startPatrolSimulation();
}

window.switchMapTile = function (tileKey) {
  if (!TILE_PROVIDERS[tileKey] || !AppState.maps.dispatcher) return;
  AppState.currentTileKey = tileKey;

  document.querySelectorAll('.basemap-btn').forEach((b) => {
    b.classList.toggle('active', b.dataset.layer === tileKey);
  });

  if (AppState.maps.tileLayer) {
    AppState.maps.tileLayer.remove();
  }
  const provider = TILE_PROVIDERS[tileKey];
  const container = document.getElementById('map-dispatcher');
  if (container) {
    container.classList.toggle('map-dark-radar', Boolean(provider.darkFilter));
  }
  AppState.maps.tileLayer = L.tileLayer(provider.url, {
    attribution: provider.attribution,
    maxZoom: 19
  }).addTo(AppState.maps.dispatcher);
};

window.toggleMapLayer = function (layerName, isChecked) {
  AppState.layersVisible[layerName] = isChecked;
  renderDispatcherMapLayers();
};

window.recenterDispatcherMap = function () {
  if (AppState.maps.dispatcher) {
    AppState.maps.dispatcher.setView([AppState.centerCoords.lat, AppState.centerCoords.lng], 14);
  }
};

function renderDispatcherMapLayers() {
  if (!AppState.maps.dispatcher) return;

  // 1. Incident markers
  AppState.markers.dispatcher.forEach((m) => m.remove());
  AppState.markers.dispatcher = [];

  AppState.incidents.forEach((inc) => {
    if (inc.status === 'rejected') return;
    const marker = L.marker([inc.lat, inc.lng], { icon: MapIcons.createIncidentIcon(inc) })
      .addTo(AppState.maps.dispatcher)
      .bindPopup(`
        <div style="font-family:'Plus Jakarta Sans',sans-serif;min-width:215px;color:#0f172a">
          <div style="font-size:10px;font-weight:800;color:#dc2626;margin-bottom:2px">#${escapeHtml(inc.id)} • ${escapeHtml(inc.categoryLabel)}</div>
          <div style="font-size:13px;font-weight:800;margin-bottom:4px">${escapeHtml(inc.title)}</div>
          <div style="font-size:11px;color:#475569;margin-bottom:4px"><i class="fas fa-location-dot"></i> ${escapeHtml(inc.locationName)}</div>
          ${inc.witnessCount > 1 ? `<div style="font-size:11px;font-weight:700;color:#d97706;margin-bottom:6px"><i class="fas fa-layer-group"></i> ${parseInt(inc.witnessCount, 10) || 1} Saksi Tergabung (&lt;150m)</div>` : ''}
          <button onclick="window.selectDispatcherIncident('${escapeHtml(inc.id)}')" style="width:100%;background:#0f172a;color:#fbbf24;border:none;padding:6px 10px;border-radius:6px;font-size:11px;font-weight:800;cursor:pointer">
            Buka Panel Komando
          </button>
        </div>
      `);
    AppState.markers.dispatcher.push(marker);
  });

  // 2. Fixed Stations
  AppState.markers.stations.forEach((m) => m.remove());
  AppState.markers.stations = [];
  if (AppState.layersVisible.stations) {
    STATIONS.forEach((station) => {
      const stationIcon = L.divIcon({
        className: 'station-leaflet-marker',
        html: `
          <div class="station-pin" style="background:${station.color}">
            <i class="fas fa-${station.icon}"></i>
          </div>
          <div class="station-code-badge">${station.code}</div>
        `,
        iconSize: [40, 50],
        iconAnchor: [20, 25],
        popupAnchor: [0, -24]
      });

      const marker = L.marker([station.lat, station.lng], { icon: stationIcon })
        .addTo(AppState.maps.dispatcher)
        .bindPopup(`
          <div style="font-family:'Plus Jakarta Sans',sans-serif;min-width:220px;font-size:12px;color:#0f172a">
            <div style="display:flex;align-items:center;gap:6px;margin-bottom:6px">
              <span style="background:${station.color};color:white;font-weight:800;padding:2px 6px;border-radius:4px;font-size:10px">${station.code}</span>
              <strong>${station.name}</strong>
            </div>
            <div style="color:#475569;margin-bottom:3px"><i class="fas fa-location-dot"></i> ${station.address}</div>
            <div style="color:#475569;margin-bottom:3px"><i class="fas fa-users"></i> Personel Siaga: <b>${station.personnelCount} Orang</b></div>
            <div style="color:#475569;margin-bottom:8px"><i class="fas fa-truck"></i> Armada: ${station.availableVehicles.join(', ')}</div>
            <button onclick="window.assignStationToCurrentIncident('${station.code}', '${station.name}')" style="width:100%;background:${station.color};color:white;border:none;padding:6px 10px;border-radius:5px;font-size:11px;cursor:pointer;font-weight:800">
              <i class="fas fa-paper-plane"></i> Disposisi Pos Ini ke TKP Aktif
            </button>
          </div>
        `);
      AppState.markers.stations.push(marker);
    });
  }

  // 3. Moving Patrols
  renderPatrolMarkers();

  // 4. Route line & 150m Clustering Ring for Selected Incident
  const sel = getSelectedIncident();
  if (sel) {
    drawDispatcherOverlays(sel);
  }
}

function renderPatrolMarkers() {
  if (!AppState.maps.dispatcher) return;

  if (!AppState.layersVisible.patrols) {
    AppState.markers.patrols.forEach((item) => item.marker.remove());
    AppState.markers.patrols = [];
    return;
  }

  if (AppState.markers.patrols.length === 0) {
    AppState.markers.patrols = PATROL_UNITS.map((patrol) => {
      const iconCls = patrol.faIcon || patrol.icon;
      const patrolIcon = L.divIcon({
        className: 'patrol-leaflet-marker',
        html: `
          <div class="patrol-marker-inner">
            <div class="patrol-radar-halo" style="background:${patrol.color}33;border:1.5px solid ${patrol.color}99"></div>
            <div class="patrol-pin" style="background:${patrol.color};box-shadow:0 0 12px ${patrol.color}">
              <i class="fas fa-${iconCls}"></i>
            </div>
          </div>
        `,
        iconSize: [42, 42],
        iconAnchor: [21, 21],
        popupAnchor: [0, -20]
      });

      const marker = L.marker([patrol.lat, patrol.lng], { icon: patrolIcon })
        .addTo(AppState.maps.dispatcher)
        .bindPopup(getPatrolPopupHtml(patrol));

      return { unit: patrol, marker };
    });
  } else {
    syncPatrolMarkerPositions();
  }
}

function syncPatrolMarkerPositions() {
  AppState.markers.patrols.forEach((item) => {
    item.marker.setLatLng([item.unit.lat, item.unit.lng]);
  });

  if (
    AppState.markers.routeLine &&
    AppState.markers.routeOriginUnit &&
    AppState.markers.routeTargetIncident
  ) {
    const origin = AppState.markers.routeOriginUnit;
    const target = AppState.markers.routeTargetIncident;
    AppState.markers.routeLine.setLatLngs([
      [origin.lat, origin.lng],
      [target.lat, target.lng]
    ]);
  }
}

function getPatrolPopupHtml(patrol) {
  return `
    <div style="font-family:'Plus Jakarta Sans',sans-serif;min-width:210px;font-size:12px;color:#0f172a">
      <div style="display:flex;align-items:center;gap:6px;margin-bottom:5px">
        <span style="background:${patrol.color};color:white;font-weight:800;padding:2px 6px;border-radius:4px;font-size:10px">${patrol.code}</span>
        <strong>${patrol.name}</strong>
      </div>
      <div style="color:#059669;font-weight:700;margin-bottom:3px"><i class="fas fa-satellite-dish"></i> ${patrol.status}</div>
      ${patrol.corridor ? `<div style="color:#334155;margin-bottom:3px;font-size:11px"><i class="fas fa-road"></i> Koridor: ${patrol.corridor}</div>` : ''}
      <div style="color:#475569;margin-bottom:3px"><i class="fas fa-gauge-high"></i> Kecepatan: <b>${patrol.speedKmH} km/jam</b></div>
      <div style="color:#475569;margin-bottom:8px"><i class="fas fa-user-shield"></i> Personel: ${patrol.officer}</div>
      <button onclick="window.assignUnitToIncidentFromPatrol('${patrol.code}', '${patrol.name}')" style="width:100%;background:#2563eb;color:white;border:none;padding:6px 10px;border-radius:5px;font-size:11px;cursor:pointer;font-weight:800">
        <i class="fas fa-bolt"></i> Disposisi Cepat Patroli Ini
      </button>
    </div>
  `;
}

let patrolRafId = null;
let lastPatrolFrameTs = null;
let isDispatcherMapZooming = false;

function startPatrolSimulation() {
  if (patrolRafId !== null) return;
  lastPatrolFrameTs = null;

  const stepPatrolFrame = (now) => {
    if (lastPatrolFrameTs !== null) {
      const dt = Math.min((now - lastPatrolFrameTs) / 1000, 0.2);
      PATROL_UNITS.forEach((unit) => {
        if (!unit.totalLengthM || unit.totalLengthM <= 0) return;
        const speedMs = (unit.speedKmH / 3.6) * PATROL_VISUAL_SPEED_SCALE;
        unit.distanceM = (unit.distanceM + speedMs * dt) % unit.totalLengthM;
        const [lat, lng] = getPatrolPointAtDistance(unit, unit.distanceM);
        unit.lat = lat;
        unit.lng = lng;
      });

      if (
        !isDispatcherMapZooming &&
        AppState.maps.dispatcher &&
        AppState.currentRole === 'dispatcher'
      ) {
        syncPatrolMarkerPositions();
      }
    }
    lastPatrolFrameTs = now;
    patrolRafId = requestAnimationFrame(stepPatrolFrame);
  };

  patrolRafId = requestAnimationFrame(stepPatrolFrame);
}

function drawDispatcherOverlays(incident) {
  if (!AppState.maps.dispatcher || !incident) return;

  if (AppState.markers.routeLine) {
    AppState.markers.routeLine.remove();
    AppState.markers.routeLine = null;
  }
  AppState.markers.routeOriginUnit = null;
  AppState.markers.routeTargetIncident = null;

  if (AppState.markers.clusterCircle) {
    AppState.markers.clusterCircle.remove();
    AppState.markers.clusterCircle = null;
  }

  // 150m Haversine Smart Clustering Radius Ring
  if (AppState.layersVisible.clusterRing) {
    AppState.markers.clusterCircle = L.circle([incident.lat, incident.lng], {
      radius: 150,
      color: '#f59e0b',
      weight: 1.5,
      dashArray: '5, 5',
      fillColor: '#f59e0b',
      fillOpacity: 0.08
    })
      .addTo(AppState.maps.dispatcher)
      .bindTooltip('Radius Anti-Duplikasi Haversine (150 Meter)', { direction: 'top' });
  }

  // Route Line from Assigned Station or Closest Responder
  if (incident.status !== 'resolved' && incident.status !== 'rejected') {
    let origin = null;
    if (incident.assignedUnit) {
      const matchedStation = STATIONS.find((s) => incident.assignedUnit.includes(s.code));
      const matchedPatrol = PATROL_UNITS.find((p) => incident.assignedUnit.includes(p.code));
      origin = matchedStation || matchedPatrol;
    }
    if (!origin) {
      origin = getClosestResponder(incident);
    }

    if (origin) {
      const distKm = haversineDistanceKm(origin.lat, origin.lng, incident.lat, incident.lng);
      const etaMin = Math.max(1.1, (distKm / 40) * 60);

      AppState.markers.routeLine = L.polyline(
        [
          [origin.lat, origin.lng],
          [incident.lat, incident.lng]
        ],
        {
          color: '#34d399',
          weight: 3.5,
          opacity: 0.92,
          dashArray: '8, 7',
          lineCap: 'round'
        }
      ).addTo(AppState.maps.dispatcher);

      if (PATROL_UNITS.includes(origin)) {
        AppState.markers.routeOriginUnit = origin;
        AppState.markers.routeTargetIncident = incident;
      }

      AppState.markers.routeLine.bindTooltip(
        `<b>Rute Taktis Tercepat</b><br/>[${origin.code}] &rarr; #${incident.id}<br/>Jarak: <b>${distKm.toFixed(2)} km</b> • ETA: <b>${etaMin.toFixed(1)} Menit</b>`,
        { sticky: true }
      );
    }
  }
}

// --- ADMIN HEATMAP ---
function initAdminMap() {
  const container = document.getElementById('map-admin');
  if (!container) return;

  if (!AppState.maps.admin) {
    container.classList.add('map-dark-radar');
    AppState.maps.admin = L.map('map-admin').setView([AppState.centerCoords.lat, AppState.centerCoords.lng], 13);
    L.tileLayer(TILE_PROVIDERS.dark.url, {
      attribution: TILE_PROVIDERS.dark.attribution,
      maxZoom: 19
    }).addTo(AppState.maps.admin);
  } else {
    AppState.maps.admin.invalidateSize();
  }

  AppState.markers.admin.forEach((m) => m.remove());
  AppState.markers.admin = [];

  AppState.incidents.forEach((inc) => {
    if (inc.status === 'rejected') return;
    const col = inc.urgency === 'critical' ? '#ef4444' : inc.urgency === 'high' ? '#f59e0b' : '#38bdf8';
    const baseRadius = inc.urgency === 'critical' ? 380 : 240;
    const witnessBoost = ((parseInt(inc.witnessCount, 10) || 1) - 1) * 70;

    const heatOuter = L.circle([inc.lat, inc.lng], {
      color: col,
      weight: 1,
      fillColor: col,
      fillOpacity: 0.28,
      radius: baseRadius + witnessBoost
    }).addTo(AppState.maps.admin);

    heatOuter.bindPopup(
      `<div style="color:#0f172a;font-size:12px"><b>#${escapeHtml(inc.id)}: ${escapeHtml(inc.title)}</b><br/>Kategori: ${escapeHtml(inc.categoryLabel)}<br/>Saksi Klaster: ${parseInt(inc.witnessCount, 10) || 1} orang</div>`
    );
    AppState.markers.admin.push(heatOuter);
  });
}

// --- UI RENDERING ---
function renderAll(options = {}) {
  const activeCount = AppState.incidents.filter(
    (i) => i.status !== 'resolved' && i.status !== 'rejected'
  ).length;
  const navBadge = document.getElementById('nav-badge-active');
  if (navBadge) navBadge.textContent = activeCount;

  renderDispatcherFeed();
  renderDispatcherDetailPanel(Boolean(options.forceDetail));
  if (AppState.currentRole === 'dispatcher') {
    renderDispatcherMapLayers();
  } else if (AppState.currentRole === 'admin') {
    initAdminMap();
    renderAdminDashboard();
    renderAdminCharts();
  } else {
    renderAdminDashboard();
  }
}

function getCategoryBadge(category) {
  const map = {
    accident: 'tag-red',
    suspicious: 'tag-amber',
    fire: 'tag-red',
    disaster: 'tag-blue',
    crime: 'tag-purple',
    medical: 'tag-green'
  };
  return map[category] || 'tag-blue';
}

function getStatusBadge(status, officerStatus = '') {
  if (status === 'resolved') {
    return '<span class="status-badge status-resolved"><i class="fas fa-check-double"></i> Tuntas Selesai</span>';
  }
  if (officerStatus === 'on_scene') {
    return '<span class="status-badge status-verified"><i class="fas fa-street-view"></i> Petugas di TKP</span>';
  }
  if (officerStatus === 'en_route') {
    return '<span class="status-badge status-responding"><i class="fas fa-truck-fast"></i> Meluncur ke TKP</span>';
  }
  if (status === 'responding') {
    return '<span class="status-badge status-responding"><i class="fas fa-paper-plane"></i> Unit Terdisposisi</span>';
  }
  if (status === 'verified') {
    return '<span class="status-badge status-verified"><i class="fas fa-circle-check"></i> Terverifikasi</span>';
  }
  if (status === 'rejected') {
    return '<span class="status-badge status-rejected"><i class="fas fa-ban"></i> Ditolak (Hoaks)</span>';
  }
  return '<span class="status-badge status-pending"><i class="fas fa-hourglass-half"></i> Menunggu Verifikasi</span>';
}

// --- QUEUE FILTER & SEARCH ---
window.setQueueFilter = function (filter) {
  AppState.queueFilter = filter;
  document.querySelectorAll('#queue-filter-pills .filter-pill').forEach((btn) => {
    btn.classList.toggle('active', btn.dataset.filter === filter);
  });
  renderDispatcherFeed();
};

window.handleQueueSearch = function (val) {
  AppState.queueSearch = (val || '').trim().toLowerCase();
  renderDispatcherFeed();
};

function getFilteredQueueIncidents() {
  return AppState.incidents.filter((inc) => {
    if (AppState.queueFilter === 'sos') {
      if (!(inc.id.startsWith('SOS') || inc.urgency === 'critical') || inc.status === 'resolved') return false;
    } else if (AppState.queueFilter !== 'all') {
      if (inc.status !== AppState.queueFilter) return false;
    }

    if (AppState.queueSearch) {
      const hay = `${inc.id} ${inc.title} ${inc.locationName} ${inc.categoryLabel} ${inc.reporterName}`.toLowerCase();
      if (!hay.includes(AppState.queueSearch)) return false;
    }
    return true;
  });
}

function renderDispatcherFeed() {
  const feed = document.getElementById('dispatcher-feed-list');
  if (!feed) return;

  const selected = getSelectedIncident();
  const list = getFilteredQueueIncidents();

  if (list.length === 0) {
    feed.innerHTML = `
      <div style="text-align:center;padding:2.2rem 1rem;color:var(--text-muted);font-size:0.8rem">
        <i class="fas fa-inbox fa-2x" style="margin-bottom:0.5rem;opacity:0.5"></i>
        <div>Tidak ada tiket yang sesuai filter.</div>
      </div>
    `;
    return;
  }

  feed.innerHTML = list
    .map((inc) => {
      const isSelected = selected && selected.id === inc.id;
      const isSOS = inc.id.startsWith('SOS') || inc.urgency === 'critical';
      const witnessCount = parseInt(inc.witnessCount, 10) || 1;
      return `
        <div class="incident-item ${isSelected ? 'active' : ''} ${isSOS ? 'is-sos' : ''}" onclick="window.selectDispatcherIncident('${escapeHtml(inc.id)}')">
          <div class="incident-item-header">
            <span class="ticket-id-label">${isSOS ? '🚨 ' : ''}#${escapeHtml(inc.id)}</span>
            <span class="incident-time">${formatRelativeTime(inc.timestamp)}</span>
          </div>
          <div class="incident-title">${escapeHtml(inc.title)}</div>
          <div class="incident-location"><i class="fas fa-location-dot" style="color:var(--accent-red)"></i> ${escapeHtml(inc.locationName)}</div>
          <div class="queue-badges-row">
            ${getStatusBadge(inc.status, inc.officerStatus)}
            ${witnessCount > 1 ? `<span class="cluster-badge"><i class="fas fa-layer-group"></i> ${witnessCount} Saksi</span>` : ''}
            ${inc.isAnonymous ? `<span class="pdp-shield-badge"><i class="fas fa-user-shield"></i> UU PDP</span>` : ''}
          </div>
          ${inc.assignedUnit ? `<div style="font-size:0.7rem;color:#93c5fd;margin-top:0.35rem;font-weight:600"><i class="fas fa-truck-pickup"></i> ${escapeHtml(inc.assignedUnit)}</div>` : ''}
        </div>
      `;
    })
    .join('');
}

function renderDispatcherDetailPanel(force = false) {
  const panel = document.getElementById('dispatcher-detail-panel');
  if (!panel) return;

  const inc = getSelectedIncident();
  if (!inc) {
    delete panel.dataset.incidentId;
    delete panel.dataset.incidentHash;
    panel.innerHTML = `
      <div style="color:var(--text-muted);text-align:center;padding:3rem 1rem">
        <i class="fas fa-satellite-dish fa-2x" style="margin-bottom:0.6rem"></i>
        <div>Pilih salah satu tiket insiden di antrean kiri untuk membuka Panel Komando.</div>
      </div>
    `;
    return;
  }

  const incHash = JSON.stringify(inc);
  const activeEl = document.activeElement;
  const isEditingPanel = Boolean(
    activeEl &&
      panel.contains(activeEl) &&
      (activeEl.id === 'assign-unit-select' || activeEl.id === 'dispatch-note-input')
  );

  if (!force && panel.dataset.incidentId === String(inc.id)) {
    if (panel.dataset.incidentHash === incHash) {
      return;
    }
    if (isEditingPanel) {
      return;
    }
  }

  const prevScrollTop = panel.dataset.incidentId === String(inc.id) ? panel.scrollTop : 0;
  const selectedUnit = getSelectedDispatchUnit(inc);
  const hasMatchingOption = DISPATCH_UNIT_OPTIONS.some((opt) => opt.value === selectedUnit);
  const unitOptionsHtml = [
    ...(hasMatchingOption
      ? []
      : [`<option value="${escapeHtml(selectedUnit)}" selected>🚔 ${escapeHtml(selectedUnit)}</option>`]),
    ...DISPATCH_UNIT_OPTIONS.map(
      (opt) =>
        `<option value="${escapeHtml(opt.value)}" ${opt.value === selectedUnit ? 'selected' : ''}>${opt.label}</option>`
    )
  ].join('');
  const draft = AppState.dispatchDrafts[inc.id];
  const draftNote = draft && draft.note !== undefined ? draft.note : inc.dispatcherNotes || '';

  const bestResp = getClosestResponder(inc);
  const nearestStn = getNearestStation(inc);
  const etaVal = inc.responseTimeMinutes
    ? parseFloat(inc.responseTimeMinutes).toFixed(1)
    : bestResp
    ? bestResp.etaMinutes.toFixed(1)
    : '3.5';
  const isGoldenCompliant = parseFloat(etaVal) <= 10.0;
  const witnessCount = parseInt(inc.witnessCount, 10) || 1;
  const safeMediaUrl = sanitizeMediaUrl(inc.mediaUrl);
  const safeResolutionMediaUrl = sanitizeMediaUrl(inc.resolutionMediaUrl);
  const hasDualEvidence = Boolean(safeMediaUrl && safeResolutionMediaUrl);

  panel.innerHTML = `
    <!-- Header -->
    <div style="display:flex;justify-content:space-between;align-items:flex-start;gap:8px;margin-bottom:0.75rem;padding-bottom:0.7rem;border-bottom:1px solid var(--border-color)">
      <div>
        <div style="display:flex;gap:6px;align-items:center;flex-wrap:wrap;margin-bottom:4px">
          <span class="incident-tag ${getCategoryBadge(inc.category)}">${escapeHtml(inc.categoryLabel)}</span>
          <span style="font-family:var(--font-mono);font-size:0.72rem;color:#fbbf24;font-weight:700">#${escapeHtml(inc.id)}</span>
        </div>
        <h3 style="font-size:1.02rem;font-weight:900;line-height:1.3">${escapeHtml(inc.title)}</h3>
        <div style="font-size:0.72rem;color:var(--text-muted);margin-top:3px">
          <i class="far fa-calendar-check"></i> Masuk: ${new Date(inc.timestamp).toLocaleString('id-ID')}
        </div>
      </div>
      <div style="flex-shrink:0">${getStatusBadge(inc.status, inc.officerStatus)}</div>
    </div>

    <!-- Golden Hour SLA Box -->
    <div class="golden-hour-container ${isGoldenCompliant ? '' : 'warning'}">
      <div class="golden-hour-header">
        <span style="font-size:0.75rem;font-weight:800;color:${isGoldenCompliant ? '#34d399' : '#fbbf24'};display:flex;align-items:center;gap:5px">
          <i class="fas fa-stopwatch"></i> Standar Golden Hour (&le; 10 Menit)
        </span>
        <span class="golden-hour-badge ${isGoldenCompliant ? '' : 'warning'}">
          <i class="fas ${isGoldenCompliant ? 'fa-check-circle' : 'fa-triangle-exclamation'}"></i>
          ${isGoldenCompliant ? 'SESUAI SPM' : 'ATENSI SLA'}
        </span>
      </div>
      <div style="font-size:0.73rem;color:var(--text-secondary)">
        Rekomendasi Terdekat: <strong style="color:#f8fafc">[${bestResp ? bestResp.code : '-'}] ${bestResp ? bestResp.name : '-'}</strong>
      </div>
      <div class="golden-metrics-grid">
        <div class="golden-metric-item">
          <div class="golden-metric-val" style="color:${isGoldenCompliant ? '#34d399' : '#fbbf24'}">${etaVal} Mnt</div>
          <div class="golden-metric-lbl">${inc.responseTimeMinutes ? 'Respon Aktual' : 'Estimasi Tiba'}</div>
        </div>
        <div class="golden-metric-item">
          <div class="golden-metric-val">${bestResp ? bestResp.distanceKm.toFixed(2) + ' km' : '-'}</div>
          <div class="golden-metric-lbl">Jarak Armada</div>
        </div>
        <div class="golden-metric-item">
          <div class="golden-metric-val">${nearestStn ? nearestStn.code : '-'}</div>
          <div class="golden-metric-lbl">Pos Stasiun</div>
        </div>
      </div>
    </div>

    <!-- Smart Clustering (< 150m) -->
    ${
      inc.isClustered || witnessCount > 1
        ? `
      <div class="cluster-alert-box">
        <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:4px">
          <span style="font-size:0.77rem;font-weight:800;color:#fbbf24;display:flex;align-items:center;gap:5px">
            <i class="fas fa-layer-group"></i> Smart Clustering Haversine (&lt; 150m)
          </span>
          <span class="cluster-badge">${witnessCount} Saksi Valid</span>
        </div>
        <p style="font-size:0.73rem;color:#e2e8f0;line-height:1.35">
          Sistem menggabungkan <strong>${witnessCount} laporan warga</strong> di titik koordinat yang sama untuk mencegah duplikasi pengiriman unit darurat.
        </p>
        ${
          Array.isArray(inc.additionalWitnesses) && inc.additionalWitnesses.length > 0
            ? `
          <div class="cluster-witness-list">
            ${inc.additionalWitnesses
              .map(
                (w, idx) => `
              <div class="cluster-witness-item">
                <div style="display:flex;justify-content:space-between;font-weight:700;color:#f8fafc;font-size:0.71rem">
                  <span><i class="fas fa-user-check" style="color:#fbbf24"></i> Saksi #${idx + 2}: ${escapeHtml(w.reporterName || 'Warga')}</span>
                  <span style="color:#94a3b8">${formatRelativeTime(w.timestamp)}</span>
                </div>
                <div style="color:#cbd5e1;margin-top:2px">"${escapeHtml(w.description || w.notes || 'Turut mengonfirmasi kejadian di TKP.')}"</div>
              </div>
            `
              )
              .join('')}
          </div>
        `
            : ''
        }
      </div>
    `
        : ''
    }

    <!-- Description & Reporter / UU PDP Privacy -->
    <div style="background:rgba(0,0,0,0.32);padding:0.72rem;border-radius:var(--radius-sm);border:1px solid var(--border-color);margin-bottom:0.8rem;font-size:0.8rem">
      <div style="font-weight:800;font-size:0.74rem;color:#cbd5e1;margin-bottom:3px"><i class="fas fa-align-left"></i> Keterangan Kejadian:</div>
      <p style="color:var(--text-secondary);line-height:1.4">${escapeHtml(inc.description || 'Tidak ada catatan tambahan.')}</p>
    </div>

    <div style="display:grid;grid-template-columns:1fr 1fr;gap:0.55rem;margin-bottom:0.85rem;font-size:0.75rem">
      <div style="background:var(--bg-glass);padding:0.6rem;border-radius:var(--radius-sm);border:1px solid var(--border-color)">
        <span style="color:var(--text-muted);display:block;font-size:0.68rem">Identitas Pelapor:</span>
        <strong style="color:${inc.isAnonymous ? '#6ee7b7' : '#f8fafc'}">
          ${inc.isAnonymous ? '<i class="fas fa-user-shield"></i> Anonim UU PDP' : escapeHtml(inc.reporterName)}
        </strong>
        <div style="color:var(--text-secondary);font-family:var(--font-mono);font-size:0.66rem;margin-top:2px">
          ${inc.isAnonymous ? escapeHtml(inc.anonymousToken || 'SHA-256 MASKED') : escapeHtml(inc.reporterPhone)}
        </div>
      </div>
      <div style="background:var(--bg-glass);padding:0.6rem;border-radius:var(--radius-sm);border:1px solid var(--border-color)">
        <span style="color:var(--text-muted);display:block;font-size:0.68rem">Koordinat Lokasi TKP:</span>
        <strong style="color:#fca5a5;display:block;white-space:nowrap;overflow:hidden;text-overflow:ellipsis" title="${escapeHtml(inc.locationName)}">${escapeHtml(inc.locationName)}</strong>
        <div style="color:#38bdf8;font-family:var(--font-mono);font-size:0.66rem;margin-top:2px">
          ${Number(inc.lat).toFixed(5)}, ${Number(inc.lng).toFixed(5)}
        </div>
      </div>
    </div>

    <!-- Evidence Photos (Before & After) -->
    ${
      safeMediaUrl || safeResolutionMediaUrl
        ? `
      <div style="margin-bottom:0.85rem">
        <div style="font-size:0.74rem;font-weight:800;color:var(--text-secondary);margin-bottom:0.4rem;display:flex;justify-content:space-between">
          <span><i class="fas fa-camera"></i> Dokumentasi Visual (Klik untuk Perbesar)</span>
          ${hasDualEvidence ? '<span style="color:#34d399">Before &amp; After TKP</span>' : ''}
        </div>
        <div class="evidence-grid ${hasDualEvidence ? 'dual' : ''}">
          ${
            safeMediaUrl
              ? `
            <div class="evidence-card" onclick="window.openLightbox('${escapeHtml(safeMediaUrl)}', 'Bukti Awal Warga — #${escapeHtml(inc.id)}')">
              <img src="${escapeHtml(safeMediaUrl)}" alt="Bukti Awal">
              <span class="evidence-tag"><i class="fas fa-mobile-screen"></i> Foto Awal TKP</span>
            </div>
          `
              : ''
          }
          ${
            safeResolutionMediaUrl
              ? `
            <div class="evidence-card" style="border-color:#10b981" onclick="window.openLightbox('${escapeHtml(safeResolutionMediaUrl)}', 'Bukti Selesai Petugas — #${escapeHtml(inc.id)}')">
              <img src="${escapeHtml(safeResolutionMediaUrl)}" alt="Bukti Penanganan">
              <span class="evidence-tag" style="background:rgba(6,95,70,0.92);border-color:#10b981"><i class="fas fa-check-circle"></i> Pasca Penanganan</span>
            </div>
          `
              : ''
          }
        </div>
      </div>
    `
        : ''
    }

    <!-- 5-Stage SOP Audit Trail -->
    <div style="background:var(--bg-glass);padding:0.7rem;border-radius:var(--radius-md);margin-bottom:0.85rem;border:1px solid var(--border-color)">
      <div style="font-size:0.74rem;font-weight:800;color:var(--text-secondary);margin-bottom:0.45rem;display:flex;justify-content:space-between">
        <span><i class="fas fa-clock-rotate-left"></i> Audit Trail Waktu Tanggap (SOP 5 Tahap)</span>
        <span style="color:#38bdf8;font-size:0.66rem">Real-Time Sync</span>
      </div>
      <div style="display:grid;grid-template-columns:repeat(5, 1fr);gap:4px;font-size:0.65rem;text-align:center">
        <div style="background:rgba(0,0,0,0.35);padding:5px 3px;border-radius:5px;border-top:2px solid #38bdf8">
          <div style="color:#94a3b8">1. Masuk</div>
          <strong style="color:#f8fafc;display:block;margin-top:2px">${formatTimeHM(inc.createdTimestamp || inc.timestamp).replace(' WIB', '')}</strong>
        </div>
        <div style="background:rgba(0,0,0,0.35);padding:5px 3px;border-radius:5px;border-top:2px solid ${inc.dispatchedAt ? '#f59e0b' : '#475569'}">
          <div style="color:#94a3b8">2. Disposisi</div>
          <strong style="color:${inc.dispatchedAt ? '#fbbf24' : '#64748b'};display:block;margin-top:2px">${inc.dispatchedAt ? formatTimeHM(inc.dispatchedAt).replace(' WIB', '') : 'Menunggu'}</strong>
        </div>
        <div style="background:rgba(0,0,0,0.35);padding:5px 3px;border-radius:5px;border-top:2px solid ${inc.enRouteAt ? '#f59e0b' : '#475569'}">
          <div style="color:#94a3b8">3. Meluncur</div>
          <strong style="color:${inc.enRouteAt ? '#fbbf24' : '#64748b'};display:block;margin-top:2px">${inc.enRouteAt ? formatTimeHM(inc.enRouteAt).replace(' WIB', '') : '-'}</strong>
        </div>
        <div style="background:rgba(0,0,0,0.35);padding:5px 3px;border-radius:5px;border-top:2px solid ${inc.onSceneAt ? '#3b82f6' : '#475569'}">
          <div style="color:#94a3b8">4. Di TKP</div>
          <strong style="color:${inc.onSceneAt ? '#60a5fa' : '#64748b'};display:block;margin-top:2px">${inc.onSceneAt ? formatTimeHM(inc.onSceneAt).replace(' WIB', '') : '-'}</strong>
        </div>
        <div style="background:rgba(0,0,0,0.35);padding:5px 3px;border-radius:5px;border-top:2px solid ${inc.resolvedAt ? '#10b981' : '#475569'}">
          <div style="color:#94a3b8">5. Tuntas</div>
          <strong style="color:${inc.resolvedAt ? '#34d399' : '#64748b'};display:block;margin-top:2px">${inc.resolvedAt ? formatTimeHM(inc.resolvedAt).replace(' WIB', '') : '-'}</strong>
        </div>
      </div>
    </div>

    <!-- Disposisi Unit Lapangan -->
    <div style="background:rgba(245,158,11,0.06);padding:0.75rem;border-radius:var(--radius-md);margin-bottom:0.8rem;border:1px solid rgba(245,158,11,0.28)">
      <div style="font-size:0.76rem;font-weight:800;color:var(--accent-amber);margin-bottom:0.45rem;display:flex;justify-content:space-between;align-items:center">
        <span><i class="fas fa-walkie-talkie"></i> Disposisi Armada Petugas (Flutter Responder)</span>
        ${inc.officerStatus ? `<span style="font-family:var(--font-mono);font-size:0.65rem;padding:1px 6px;border-radius:4px;background:rgba(59,130,246,0.2);color:#93c5fd">${inc.officerStatus.toUpperCase()}</span>` : ''}
      </div>

      ${
        inc.assignedUnit
          ? `
        <div style="font-size:0.75rem;margin-bottom:0.55rem;background:rgba(0,0,0,0.35);padding:0.5rem 0.6rem;border-radius:6px;border-left:3px solid #10b981">
          <div><strong style="color:#f8fafc">Armada Aktif:</strong> ${escapeHtml(inc.assignedUnit)}</div>
          ${inc.assignedOfficer ? `<div style="color:#cbd5e1"><strong>Personel:</strong> ${escapeHtml(inc.assignedOfficer)}</div>` : ''}
          ${inc.officerNotes ? `<div style="margin-top:3px;color:#6ee7b7"><strong>Laporan Lapangan:</strong> "${escapeHtml(inc.officerNotes)}"</div>` : ''}
        </div>
      `
          : ''
      }

      <div style="display:flex;gap:0.45rem;align-items:center">
        <select id="assign-unit-select" class="form-select" style="padding:0.45rem 0.6rem;font-size:0.76rem;flex:1" onchange="window.onDispatchDraftChange('${inc.id}', 'unit', this.value)">
          ${unitOptionsHtml}
        </select>
        <button class="btn-action btn-dispatch" style="padding:0.48rem 0.85rem;white-space:nowrap" onclick="window.assignUnitToIncident('${inc.id}')">
          <i class="fas fa-paper-plane"></i> Tugaskan
        </button>
      </div>
    </div>

    <!-- Dispatcher Instruction Note & Status Controls -->
    <div class="form-group" style="margin-bottom:0.5rem">
      <label class="form-label" style="font-size:0.73rem">Instruksi Komando Dispatcher:</label>
      <input type="text" id="dispatch-note-input" class="form-input" style="padding:0.48rem 0.7rem;font-size:0.76rem" value="${escapeHtml(draftNote)}" oninput="window.onDispatchDraftChange('${inc.id}', 'note', this.value)" placeholder="Ketik instruksi taktis untuk petugas lapangan...">
    </div>

    <div class="action-btn-group">
      <button class="btn-action btn-verify" onclick="window.updateIncidentStatus('${inc.id}', 'verified')">
        <i class="fas fa-check"></i> Verifikasi
      </button>
      <button class="btn-action btn-dispatch" onclick="window.updateIncidentStatus('${inc.id}', 'responding')">
        <i class="fas fa-truck-fast"></i> Kirim Tim
      </button>
      <button class="btn-action btn-resolve" onclick="window.updateIncidentStatus('${inc.id}', 'resolved')">
        <i class="fas fa-check-double"></i> Tuntas
      </button>
      <button class="btn-action btn-reject" onclick="window.updateIncidentStatus('${inc.id}', 'rejected')">
        <i class="fas fa-ban"></i> Hoaks
      </button>
    </div>
  `;

  panel.dataset.incidentId = String(inc.id);
  panel.dataset.incidentHash = incHash;
  panel.scrollTop = prevScrollTop;
}

// --- SUPER ADMIN ANALYTICS & CHARTS ---
window.renderAdminDashboard = function () {
  const validIncidents = AppState.incidents.filter((i) => i.status !== 'rejected');
  const total = AppState.incidents.length;
  const active = AppState.incidents.filter(
    (i) => i.status === 'pending' || i.status === 'verified' || i.status === 'responding'
  ).length;
  const resolved = AppState.incidents.filter((i) => i.status === 'resolved').length;
  const resolvedRate = validIncidents.length > 0 ? Math.round((resolved / validIncidents.length) * 100) : 0;

  // Dynamic Average Response Time & Golden Hour Compliance
  const responseList = validIncidents
    .map((i) => parseFloat(i.responseTimeMinutes))
    .filter((v) => !isNaN(v) && v > 0);

  const avgResponse =
    responseList.length > 0
      ? (responseList.reduce((a, b) => a + b, 0) / responseList.length).toFixed(1)
      : '4.2';

  const goldenCount = responseList.filter((v) => v <= 10.0).length;
  const goldenPct = responseList.length > 0 ? Math.round((goldenCount / responseList.length) * 100) : 100;

  const duplicatesPrevented = AppState.incidents.reduce((sum, i) => {
    const wc = parseInt(i.witnessCount, 10) || 1;
    return sum + Math.max(0, wc - 1);
  }, 0);

  const setTxt = (id, txt) => {
    const el = document.getElementById(id);
    if (el) el.textContent = txt;
  };

  setTxt('stat-total-incidents', total);
  setTxt('stat-active-incidents', active);
  setTxt('stat-avg-response', `${avgResponse} Mnt`);
  setTxt('stat-golden-rate', `${goldenPct}%`);
  setTxt('stat-clustered-saved', `${duplicatesPrevented} Laporan`);
  setTxt('stat-resolved-rate', `${resolvedRate}%`);

  // Filter Audit Table
  const searchQ = (document.getElementById('admin-search-input')?.value || '').trim().toLowerCase();
  const catFilter = document.getElementById('admin-category-filter')?.value || 'all';
  const statusFilter = document.getElementById('admin-status-filter')?.value || 'all';

  const filteredTable = AppState.incidents.filter((inc) => {
    if (catFilter !== 'all' && inc.category !== catFilter) return false;
    if (statusFilter !== 'all' && inc.status !== statusFilter) return false;
    if (searchQ) {
      const hay = `${inc.id} ${inc.title} ${inc.locationName} ${inc.reporterName} ${inc.assignedUnit || ''}`.toLowerCase();
      if (!hay.includes(searchQ)) return false;
    }
    return true;
  });

  const tableBody = document.getElementById('admin-incidents-table-body');
  if (tableBody) {
    tableBody.innerHTML = filteredTable
      .map((inc) => {
        const wc = parseInt(inc.witnessCount, 10) || 1;
        return `
          <tr>
            <td style="font-family:var(--font-mono);font-weight:700;color:#38bdf8">#${escapeHtml(inc.id)}</td>
            <td>
              <div style="font-weight:700;color:#f8fafc">${escapeHtml(inc.title)}</div>
              <div style="font-size:0.7rem;color:var(--text-muted)">${new Date(inc.timestamp).toLocaleString('id-ID')}</div>
            </td>
            <td><span class="incident-tag ${getCategoryBadge(inc.category)}">${escapeHtml(inc.categoryLabel)}</span></td>
            <td>
              <div style="max-width:210px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap">${escapeHtml(inc.locationName)}</div>
              ${wc > 1 ? `<span class="cluster-badge" style="margin-top:2px"><i class="fas fa-layer-group"></i> Klaster ${wc} Saksi</span>` : ''}
            </td>
            <td>
              ${
                inc.isAnonymous
                  ? `<span class="pdp-shield-badge"><i class="fas fa-lock"></i> ${escapeHtml(inc.anonymousToken || 'UU PDP ANONIM')}</span>`
                  : `<span style="font-size:0.76rem">${escapeHtml(inc.reporterName)}</span>`
              }
            </td>
            <td>
              <div style="font-size:0.75rem;color:#cbd5e1">${inc.assignedUnit ? escapeHtml(inc.assignedUnit) : '<span style="color:#64748b">Belum Disposisi</span>'}</div>
              ${inc.responseTimeMinutes ? `<div style="font-size:0.68rem;color:#34d399;font-weight:700"><i class="fas fa-stopwatch"></i> ${escapeHtml(inc.responseTimeMinutes)} Menit</div>` : ''}
            </td>
            <td>${getStatusBadge(inc.status, inc.officerStatus)}</td>
            <td>
              <button onclick="window.focusIncidentOnRadar('${escapeHtml(inc.id)}')" class="btn-admin-outline" style="padding:4px 9px;font-size:0.72rem">
                <i class="fas fa-crosshairs"></i> Radar
              </button>
            </td>
          </tr>
        `;
      })
      .join('');
  }
};

function renderAdminCharts() {
  if (typeof Chart === 'undefined') return;

  const catCanvas = document.getElementById('chart-categories');
  const agencyCanvas = document.getElementById('chart-agencies');
  if (!catCanvas || !agencyCanvas) return;

  const catOrder = [
    { key: 'accident', label: 'Lakalantas', color: '#ef4444' },
    { key: 'fire', label: 'Kebakaran', color: '#dc2626' },
    { key: 'medical', label: 'Medis', color: '#10b981' },
    { key: 'crime', label: 'Kriminalitas', color: '#8b5cf6' },
    { key: 'suspicious', label: 'Mencurigakan', color: '#f59e0b' },
    { key: 'disaster', label: 'Bencana', color: '#3b82f6' }
  ];

  const catCounts = catOrder.map((c) => AppState.incidents.filter((i) => i.category === c.key).length);

  if (AppState.charts.categories) AppState.charts.categories.destroy();
  AppState.charts.categories = new Chart(catCanvas, {
    type: 'doughnut',
    data: {
      labels: catOrder.map((c) => c.label),
      datasets: [
        {
          data: catCounts,
          backgroundColor: catOrder.map((c) => c.color),
          borderColor: '#0f172a',
          borderWidth: 2
        }
      ]
    },
    options: {
      responsive: true,
      maintainAspectRatio: false,
      plugins: {
        legend: {
          position: 'right',
          labels: { color: '#cbd5e1', font: { family: 'Plus Jakarta Sans', size: 11 } }
        }
      }
    }
  });

  // Quad-Agency Workload Chart
  const agencyCounts = {
    'Medis (PMI/RSUD)': AppState.incidents.filter((i) => i.category === 'medical' || i.category === 'accident').length,
    'Damkar Kota': AppState.incidents.filter((i) => i.category === 'fire').length,
    'Polsek / Satlantas': AppState.incidents.filter((i) => i.category === 'crime' || i.category === 'suspicious').length,
    'TRC BPBD': AppState.incidents.filter((i) => i.category === 'disaster').length
  };

  if (AppState.charts.agencies) AppState.charts.agencies.destroy();
  AppState.charts.agencies = new Chart(agencyCanvas, {
    type: 'bar',
    data: {
      labels: Object.keys(agencyCounts),
      datasets: [
        {
          label: 'Jumlah Penugasan Insiden',
          data: Object.values(agencyCounts),
          backgroundColor: ['#10b981', '#ef4444', '#3b82f6', '#f59e0b'],
          borderRadius: 6
        }
      ]
    },
    options: {
      responsive: true,
      maintainAspectRatio: false,
      scales: {
        x: { ticks: { color: '#cbd5e1', font: { size: 10 } }, grid: { display: false } },
        y: { beginAtZero: true, ticks: { stepSize: 1, color: '#94a3b8' }, grid: { color: 'rgba(255,255,255,0.06)' } }
      },
      plugins: {
        legend: { display: false }
      }
    }
  });
}

// --- DISPATCHER GLOBAL ACTIONS ---
window.focusIncidentOnRadar = function (id) {
  if (AppState.currentRole !== 'dispatcher') {
    window.switchView('dispatcher');
    setTimeout(() => {
      window.selectDispatcherIncident(id);
    }, 110);
  } else {
    window.selectDispatcherIncident(id);
  }
};

window.selectDispatcherIncident = function (id) {
  const inc = AppState.incidents.find((i) => i.id === id);
  if (!inc) return;
  AppState.selectedIncidentId = inc.id;
  renderDispatcherFeed();
  renderDispatcherDetailPanel(true);

  if (AppState.maps.dispatcher) {
    AppState.maps.dispatcher.setView([inc.lat, inc.lng], 16);
    drawDispatcherOverlays(inc);
  }
};

window.updateIncidentStatus = function (id, newStatus) {
  const inc = AppState.incidents.find((i) => i.id === id);
  if (!inc) return;

  const noteInput = document.getElementById('dispatch-note-input');
  if (noteInput && noteInput.value.trim()) {
    inc.dispatcherNotes = noteInput.value.trim();
  }
  if (AppState.dispatchDrafts[id]) {
    delete AppState.dispatchDrafts[id].note;
  }

  inc.status = newStatus;
  if (newStatus === 'resolved') {
    inc.resolvedAt = new Date().toISOString();
    inc.officerStatus = 'resolved';
  } else {
    inc.resolvedAt = null;
    if (newStatus === 'verified' || newStatus === 'rejected') {
      inc.officerStatus = '';
    } else if (newStatus === 'responding' && (!inc.officerStatus || inc.officerStatus === 'resolved')) {
      inc.officerStatus = 'dispatched';
    }
  }

  AppState.lastIncidentsHash = JSON.stringify(AppState.incidents);
  saveDataLocally();
  renderAll({ forceDetail: true });

  fetch('api/incidents.php', {
    method: 'PUT',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      id: id,
      status: newStatus,
      dispatcherNotes: inc.dispatcherNotes
    })
  })
    .then((r) => r.json())
    .then((res) => {
      if (res.success && res.data) {
        const idx = AppState.incidents.findIndex((x) => x.id === id);
        if (idx !== -1) AppState.incidents[idx] = res.data;
        AppState.lastIncidentsHash = JSON.stringify(AppState.incidents);
        renderAll({ forceDetail: true });
      }
    })
    .catch(() => {});

  const labels = {
    verified: 'diverifikasi valid',
    responding: 'diteruskan ke armada lapangan',
    resolved: 'ditutup / selesai ditangani',
    rejected: 'ditolak sebagai laporan hoaks'
  };
  SoundFX.playAlert('success');
  showToast(`Tiket #${id} telah ${labels[newStatus] || 'diperbarui'}.`, 'success', 'Status Diperbarui');
};

function executeDispatchAssignment(incidentId, unitFullName, officerRoleTitle) {
  const inc = AppState.incidents.find((i) => i.id === incidentId);
  if (!inc) return;

  const noteInput = document.getElementById('dispatch-note-input');
  const customNote = noteInput && noteInput.value.trim() ? noteInput.value.trim() : '';

  fetch('api/officer_actions.php', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      action: 'assign_unit',
      incidentId: incidentId,
      unitName: unitFullName,
      officerName: officerRoleTitle,
      dispatcherNotes: customNote || `Disposisi Komando: ${unitFullName} segera meluncur ke titik koordinat TKP.`
    })
  })
    .then((r) => r.json())
    .then((res) => {
      if (res.success && res.data) {
        const idx = AppState.incidents.findIndex((x) => x.id === incidentId);
        if (idx !== -1) AppState.incidents[idx] = res.data;
        delete AppState.dispatchDrafts[incidentId];
        AppState.lastIncidentsHash = JSON.stringify(AppState.incidents);
        saveDataLocally();
        renderAll({ forceDetail: true });
        SoundFX.playAlert('success');
        showToast(`Tiket #${incidentId} berhasil dikirim ke aplikasi mobile ${unitFullName}!`, 'success', 'Disposisi Terkirim');
      } else {
        showToast(res.message || 'Gagal mendisposisikan unit ke tiket insiden.', 'danger', 'Disposisi Gagal');
      }
    })
    .catch(() => {
      showToast('Gagal menghubungi server API, periksa koneksi Apache/PHP.', 'danger', 'Koneksi Gagal');
    });
}

window.assignUnitToIncident = function (id) {
  const select = document.getElementById('assign-unit-select');
  const unitName = select ? select.value : '[POS-EMS-01] Markas Ambulans PMI Kota';
  executeDispatchAssignment(id, unitName, 'Regu Siaga Aktif');
};

window.assignStationToCurrentIncident = function (code, name) {
  const inc = getSelectedIncident();
  if (!inc) return;
  executeDispatchAssignment(inc.id, `[${code}] ${name}`, `Posko ${code}`);
};

window.assignUnitToIncidentFromPatrol = function (code, name) {
  const inc = getSelectedIncident();
  if (!inc) return;
  executeDispatchAssignment(inc.id, `[${code}] ${name}`, `Patroli Bergerak ${code}`);
};

// --- MANUAL 112 ENTRY & DEMO SOS SIMULATION ---
window.openManualReportModal = function () {
  document.getElementById('modal-manual-report')?.classList.add('active');
};

window.closeManualReportModal = function () {
  document.getElementById('modal-manual-report')?.classList.remove('active');
};

window.submitManualReport = async function (e) {
  e.preventDefault();
  const payload = {
    category: document.getElementById('manual-category').value,
    urgency: document.getElementById('manual-urgency').value,
    title: document.getElementById('manual-title').value.trim(),
    locationName: document.getElementById('manual-location').value.trim(),
    lat: parseFloat(document.getElementById('manual-lat').value) || 5.1802,
    lng: parseFloat(document.getElementById('manual-lng').value) || 97.142,
    description: document.getElementById('manual-desc').value.trim() || 'Diterima melalui operator panggilan suara 112.',
    reporterName: document.getElementById('manual-reporter').value.trim() || 'Penelepon 112',
    reporterPhone: document.getElementById('manual-phone').value.trim() || 'Via Call 112',
    isAnonymous: document.getElementById('manual-anon').checked,
    isSOS: document.getElementById('manual-urgency').value === 'critical'
  };

  try {
    const res = await fetch('api/incidents.php', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload)
    });
    const json = await res.json();
    if (json.success && json.data) {
      window.closeManualReportModal();
      document.getElementById('form-manual-report').reset();
      await loadData();
      window.selectDispatcherIncident(json.data.id);
      SoundFX.playAlert(payload.isSOS ? 'siren' : 'success');
      showToast(json.message, json.clustered ? 'warning' : 'success', json.clustered ? 'Smart Clustering Aktif' : 'Tiket 112 Diterbitkan');
    }
  } catch (_) {
    showToast('Gagal menyimpan tiket panggilan 112.', 'danger');
  }
};

window.triggerDemoSOS = async function () {
  const scenarios = [
    {
      category: 'fire',
      title: '🚨 SINYAL SOS: Kebakaran Dapur Rumah Makan',
      description: 'Tabung gas bocor memicu api besar di area dapur. Warga sekitar membutuhkan mobil pemadam segera!',
      locationName: 'Jl. Sukaramai No. 18, Pasar Lhokseumawe',
      lat: 5.1792 + (Math.random() - 0.5) * 0.006,
      lng: 97.1495 + (Math.random() - 0.5) * 0.006
    },
    {
      category: 'medical',
      title: '🚨 SINYAL SOS: Korban Kecelakaan Kerja Pingsan',
      description: 'Pekerja terjatuh dari perancah bangunan, membutuhkan tim medis ambulans dan tandu evakuasi segera.',
      locationName: 'Jl. Iskandar Muda, Kampung Jawa Lama',
      lat: 5.1842 + (Math.random() - 0.5) * 0.006,
      lng: 97.1412 + (Math.random() - 0.5) * 0.006
    },
    {
      category: 'accident',
      title: '🚨 SINYAL SOS: Tabrakan Beruntun di Jalan Lintas',
      description: 'Kecelakaan antara truk barang dan 2 sepeda motor, lalu lintas tersendat parah.',
      locationName: 'Jl. Medan-Banda Aceh, Cunda, Lhokseumawe',
      lat: 5.1715 + (Math.random() - 0.5) * 0.005,
      lng: 97.1335 + (Math.random() - 0.5) * 0.005
    }
  ];
  const pick = scenarios[Math.floor(Math.random() * scenarios.length)];

  try {
    const res = await fetch('api/incidents.php', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        ...pick,
        urgency: 'critical',
        isAnonymous: true,
        isSOS: true
      })
    });
    const json = await res.json();
    if (json.success && json.data) {
      await loadData();
      if (AppState.currentRole !== 'dispatcher') window.switchView('dispatcher');
      window.selectDispatcherIncident(json.data.id);
      SoundFX.playAlert('siren');
      showToast(
        `Sinyal darurat #${json.data.id} aktif di radar! Unit terdekat telah direkomendasikan.`,
        'danger',
        'SIMULASI SOS AKTIF'
      );
    }
  } catch (_) {
    showToast('Pastikan web dibuka melalui server PHP (Laragon/XAMPP atau php -S).', 'warning');
  }
};

window.resetDemoData = async function () {
  try {
    const res = await fetch('api/incidents.php', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ action: 'reset_demo' })
    });
    const json = await res.json();
    if (json.success) {
      AppState.selectedIncidentId = null;
      AppState.dispatchDrafts = {};
      AppState.lastIncidentsHash = '';
      await loadData();
      showToast('Basis data insiden dikembalikan ke skenario demo awal.', 'success', 'Reset Berhasil');
    }
  } catch (_) {
    showToast('Gagal mereset data demo.', 'danger');
  }
};

// --- LIGHTBOX VIEWER ---
window.openLightbox = function (imgUrl, caption) {
  const modal = document.getElementById('modal-lightbox');
  const img = document.getElementById('lightbox-img');
  const cap = document.getElementById('lightbox-caption');
  if (!modal || !img) return;
  img.src = imgUrl;
  if (cap) cap.textContent = caption || 'Bukti Visual Lapangan';
  modal.classList.add('active');
};

window.closeLightbox = function () {
  document.getElementById('modal-lightbox')?.classList.remove('active');
};

// --- EXPORT CSV & PRINT PDF ---
window.exportIncidentsCSV = function () {
  if (AppState.incidents.length === 0) {
    showToast('Tidak ada data insiden untuk diekspor.', 'warning');
    return;
  }

  const headers = [
    'ID Tiket',
    'Waktu Kejadian',
    'Kategori',
    'Judul Insiden',
    'Lokasi TKP',
    'Latitude',
    'Longitude',
    'Urgensi',
    'Status',
    'Jumlah Saksi Klaster',
    'Pelapor / Token UU PDP',
    'Unit Ditugaskan',
    'Waktu Respon (Menit)',
    'Catatan Penyelesaian'
  ];

  const rows = AppState.incidents.map((inc) => [
    inc.id,
    inc.timestamp,
    inc.categoryLabel,
    `"${(inc.title || '').replace(/"/g, '""')}"`,
    `"${(inc.locationName || '').replace(/"/g, '""')}"`,
    inc.lat,
    inc.lng,
    inc.urgency,
    inc.status,
    inc.witnessCount || 1,
    `"${inc.isAnonymous ? inc.anonymousToken || 'Anonim UU PDP' : inc.reporterName}"`,
    `"${(inc.assignedUnit || '-').replace(/"/g, '""')}"`,
    inc.responseTimeMinutes || '-',
    `"${(inc.officerNotes || inc.dispatcherNotes || '-').replace(/"/g, '""')}"`
  ]);

  const csvContent = '\uFEFF' + [headers.join(','), ...rows.map((r) => r.join(','))].join('\n');
  const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = `Rekap_Audit_SiapSiaga_${new Date().toISOString().slice(0, 10)}.csv`;
  document.body.appendChild(a);
  a.click();
  document.body.removeChild(a);
  URL.revokeObjectURL(url);

  showToast('File CSV (kompatibel Microsoft Excel) berhasil diunduh.', 'success', 'Ekspor Berhasil');
};

window.printExecutiveReport = function () {
  window.print();
};
