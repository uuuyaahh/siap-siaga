/**
 * Siap Siaga Web Command Center & Admin Dashboard
 * Strictly for Dispatchers (Live Radar & Action Panel) and Super Admins (Analytics & Data Export).
 * Syncs in real-time with Flutter Mobile App via PHP REST API.
 */

const AppState = {
  incidents: [],
  currentRole: 'dispatcher', // 'dispatcher' or 'admin'
  selectedIncident: null,
  currentLocation: { lat: 5.1802, lng: 97.1420 },
  maps: {
    dispatcher: null,
    admin: null
  },
  markers: {
    dispatcher: [],
    admin: [],
    stations: [],
    patrols: [],
    routeLine: null
  }
};

// --- TACTICAL STATIONS & MOVING PATROL UNITS ---
const STATIONS = [
  {
    code: 'POS-DK-01',
    name: 'Pos Damkar Sektor Kota (Banda Sakti)',
    agency: 'fire',
    lat: 5.1785,
    lng: 97.1440,
    address: 'Jl. Merdeka No. 10, Banda Sakti',
    personnelCount: 4,
    availableVehicles: ['Mobil Tangki 01', 'Rescue Van 01'],
    icon: 'fire-extinguisher',
    color: '#ef4444'
  },
  {
    code: 'POS-DK-02',
    name: 'Pos Damkar Sektor Muara Satu',
    agency: 'fire',
    lat: 5.2350,
    lng: 97.0120,
    address: 'Jl. Medan-Banda Aceh Km. 260',
    personnelCount: 3,
    availableVehicles: ['Mobil Tangki 02'],
    icon: 'fire-extinguisher',
    color: '#ef4444'
  },
  {
    code: 'POS-EMS-01',
    name: 'Markas Ambulans PMI Kota',
    agency: 'medical',
    lat: 5.1820,
    lng: 97.1405,
    address: 'Jl. Pase No. 4, Lhokseumawe',
    personnelCount: 3,
    availableVehicles: ['Ambulans Medis 01', 'Ambulans Jenazah 02'],
    icon: 'hospital',
    color: '#10b981'
  },
  {
    code: 'POS-EMS-02',
    name: 'Posko IGD RSUD Cut Meutia',
    agency: 'medical',
    lat: 5.1550,
    lng: 97.1350,
    address: 'Jl. Banda Aceh-Medan Buket Rata',
    personnelCount: 5,
    availableVehicles: ['Ambulans Trauma Center 01'],
    icon: 'ambulance',
    color: '#10b981'
  },
  {
    code: 'POLSEK-01',
    name: 'Polsek Banda Sakti (Patroli Presisi)',
    agency: 'police',
    lat: 5.1810,
    lng: 97.1470,
    address: 'Jl. Samudera No. 12',
    personnelCount: 6,
    availableVehicles: ['Patroli Mobil Sabhara 01', 'Motor TRC 02'],
    icon: 'shield-alt',
    color: '#3b82f6'
  },
  {
    code: 'POLSEK-02',
    name: 'Polsek Muara Satu (Patroli Presisi)',
    agency: 'police',
    lat: 5.2390,
    lng: 97.0150,
    address: 'Batuphat Barat, Muara Satu',
    personnelCount: 4,
    availableVehicles: ['Patroli Lantas 01'],
    icon: 'shield-alt',
    color: '#3b82f6'
  },
  {
    code: 'POSKO-BPBD',
    name: 'Posko Induk TRC BPBD Kota',
    agency: 'disaster',
    lat: 5.1740,
    lng: 97.1490,
    address: 'Jl. T. Hamzah Bendahara',
    personnelCount: 5,
    availableVehicles: ['Truk Evakuasi 01', 'Perahu Karet SAR'],
    icon: 'campground',
    color: '#f59e0b'
  }
];

const PATROL_UNITS = [
  {
    code: 'PATROLI-LANTAS-01',
    name: 'Patroli Satlantas Banda Sakti',
    agency: 'police',
    icon: 'car',
    color: '#3b82f6',
    officer: 'Aipda Hendra & Bripka Rudi',
    waypoints: [
      { lat: 5.1830, lng: 97.1450 },
      { lat: 5.1805, lng: 97.1430 },
      { lat: 5.1765, lng: 97.1410 },
      { lat: 5.1780, lng: 97.1460 }
    ],
    step: 0,
    lat: 5.1830,
    lng: 97.1450,
    speedKmH: 35,
    status: 'Patroli Bergerak (Siaga)'
  },
  {
    code: 'PATROLI-SABHARA-02',
    name: 'Tim Reaksi Cepat Sabhara',
    agency: 'police',
    icon: 'motorcycle',
    color: '#8b5cf6',
    officer: 'Briptu Ilham & Bripda Rizki',
    waypoints: [
      { lat: 5.1790, lng: 97.1380 },
      { lat: 5.1750, lng: 97.1430 },
      { lat: 5.1720, lng: 97.1470 },
      { lat: 5.1760, lng: 97.1400 }
    ],
    step: 0,
    lat: 5.1790,
    lng: 97.1380,
    speedKmH: 40,
    status: 'Patroli Bergerak (Siaga)'
  },
  {
    code: 'AMBULANS-PMI-01',
    name: 'Ambulans Mobile PMI Siaga',
    agency: 'medical',
    icon: 'ambulance',
    color: '#10b981',
    officer: 'dr. Faisal & Ns. Maya',
    waypoints: [
      { lat: 5.1850, lng: 97.1390 },
      { lat: 5.1815, lng: 97.1415 },
      { lat: 5.1840, lng: 97.1470 },
      { lat: 5.1870, lng: 97.1430 }
    ],
    step: 0,
    lat: 5.1850,
    lng: 97.1390,
    speedKmH: 30,
    status: 'Standby Bergerak'
  },
  {
    code: 'DAMKAR-QUICK-01',
    name: 'Rescue Van Quick Damkar',
    agency: 'fire',
    icon: 'truck',
    color: '#ef4444',
    officer: 'Danru Taufik & 2 Personel',
    waypoints: [
      { lat: 5.1770, lng: 97.1455 },
      { lat: 5.1800, lng: 97.1485 },
      { lat: 5.1825, lng: 97.1440 },
      { lat: 5.1790, lng: 97.1420 }
    ],
    step: 0,
    lat: 5.1770,
    lng: 97.1455,
    speedKmH: 38,
    status: 'Patroli Siaga'
  }
];

// Haversine calculation for Golden Hour Response Time
function haversineDistanceKm(lat1, lon1, lat2, lon2) {
  const R = 6371; // Earth radius in km
  const dLat = (lat2 - lat1) * Math.PI / 180;
  const dLon = (lon2 - lon1) * Math.PI / 180;
  const a = Math.sin(dLat/2) * Math.sin(dLat/2) +
            Math.cos(lat1 * Math.PI / 180) * Math.cos(lat2 * Math.PI / 180) *
            Math.sin(dLon/2) * Math.sin(dLon/2);
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1-a));
  return R * c;
}

function getNearestStation(incident) {
  let nearest = null;
  let min = Infinity;
  STATIONS.forEach(s => {
    const d = haversineDistanceKm(incident.lat, incident.lng, s.lat, s.lng);
    if (d < min) {
      min = d;
      nearest = { ...s, distanceKm: d, etaMinutes: (d / 40) * 60 };
    }
  });
  return nearest;
}

function getNearestPatrol(incident) {
  let nearest = null;
  let min = Infinity;
  PATROL_UNITS.forEach(p => {
    const d = haversineDistanceKm(incident.lat, incident.lng, p.lat, p.lng);
    if (d < min) {
      min = d;
      nearest = { ...p, distanceKm: d, etaMinutes: (d / 40) * 60 };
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

// --- INITIALIZATION ---
document.addEventListener('DOMContentLoaded', () => {
  initRoleSwitcher();
  loadData();

  // Auto-sync polling every 4 seconds from Flutter Mobile App
  setInterval(() => {
    if (document.visibilityState === 'visible') {
      pollLatestIncidents();
    }
  }, 4000);
});

// --- API DATA HANDLER ---
async function loadData() {
  try {
    const res = await fetch('api/incidents.php');
    if (res.ok) {
      const json = await res.json();
      if (json.success && json.data) {
        AppState.incidents = json.data;
        saveDataLocally();
        renderAll();
        return;
      }
    }
  } catch (e) {
    console.warn('API error, checking cache:', e);
  }

  // Fallback to local storage
  const saved = localStorage.getItem('siaga_incidents_data');
  if (saved) {
    try {
      AppState.incidents = JSON.parse(saved);
    } catch (_) {}
  }
  renderAll();
}

async function pollLatestIncidents() {
  try {
    const res = await fetch('api/incidents.php');
    if (res.ok) {
      const json = await res.json();
      if (json.success && json.data) {
        const prevCount = AppState.incidents.length;
        AppState.incidents = json.data;

        if (json.data.length > prevCount) {
          const newest = json.data[0];
          const isSOS = newest && (newest.id.startsWith('SOS') || newest.urgency === 'critical' || newest.status === 'responding');
          
          if (isSOS) {
            showToast(`🚨 [SINYAL SOS WARGA] #${newest.id}: ${newest.title} di ${newest.locationName}!`, 'danger', 'ALARM DARURAT PRIORITAS UTAMA');
            SoundFX.playAlert('siren');
            
            // Auto focus incident on dispatcher map if in dispatcher view
            if (AppState.currentRole === 'dispatcher' && window.selectDispatcherIncident) {
              window.selectDispatcherIncident(newest.id);
            }
          } else {
            showToast(`Laporan baru #${newest.id} diterima dari Aplikasi Mobile!`, 'warning', 'Laporan Baru Masuk');
            SoundFX.playAlert('beep');
          }
        }

        renderAll();
      }
    }
  } catch (_) {}
}

function saveDataLocally() {
  localStorage.setItem('siaga_incidents_data', JSON.stringify(AppState.incidents));
}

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
    try {
      const ctx = this.getAudioContext();
      
      if (type === 'siren') {
        const osc = ctx.createOscillator();
        const gain = ctx.createGain();
        osc.connect(gain);
        gain.connect(ctx.destination);
        osc.type = 'sawtooth';
        const now = ctx.currentTime;
        
        // Siren warble frequency sweep
        osc.frequency.setValueAtTime(850, now);
        osc.frequency.linearRampToValueAtTime(600, now + 0.25);
        osc.frequency.linearRampToValueAtTime(850, now + 0.50);
        osc.frequency.linearRampToValueAtTime(600, now + 0.75);
        osc.frequency.linearRampToValueAtTime(850, now + 1.00);
        
        gain.gain.setValueAtTime(0.28, now);
        gain.gain.linearRampToValueAtTime(0.01, now + 1.05);
        
        osc.start(now);
        osc.stop(now + 1.05);
        return;
      }

      const osc = ctx.createOscillator();
      const gain = ctx.createGain();
      osc.connect(gain);
      gain.connect(ctx.destination);

      osc.type = 'sine';
      osc.frequency.setValueAtTime(type === 'success' ? 880 : 650, ctx.currentTime);
      gain.gain.setValueAtTime(0.25, ctx.currentTime);
      gain.gain.exponentialRampToValueAtTime(0.01, ctx.currentTime + 0.25);
      osc.start();
      osc.stop(ctx.currentTime + 0.25);
    } catch (_) {}
  }
};

// --- TOAST NOTIFICATIONS ---
function showToast(message, type = 'info', title = 'Pemberitahuan') {
  const container = document.getElementById('toast-container');
  if (!container) return;

  const icons = {
    info: 'fa-info-circle',
    success: 'fa-check-circle',
    warning: 'fa-radiation',
    danger: 'fa-exclamation-triangle'
  };

  const toast = document.createElement('div');
  toast.className = `toast toast-${type}`;
  toast.innerHTML = `
    <i class="fas ${icons[type] || 'fa-bell'} fa-lg"></i>
    <div style="flex:1">
      <div style="font-weight:700;font-size:0.85rem">${title}</div>
      <div style="font-size:0.8rem;color:#d1d5db">${message}</div>
    </div>
    <button style="background:none;border:none;color:#9ca3af;cursor:pointer;padding:4px" onclick="this.parentElement.remove()">
      <i class="fas fa-times"></i>
    </button>
  `;

  container.appendChild(toast);
  setTimeout(() => {
    toast.style.opacity = '0';
    toast.style.transform = 'translateX(100%)';
    toast.style.transition = 'all 0.3s ease';
    setTimeout(() => toast.remove(), 300);
  }, 4500);
}

// --- ROLE SWITCHER (DISPATCHER & ADMIN ONLY) ---
function initRoleSwitcher() {
  const buttons = document.querySelectorAll('.role-btn');
  buttons.forEach(btn => {
    btn.addEventListener('click', () => {
      const role = btn.dataset.role;
      switchView(role);
    });
  });
}

function switchView(role) {
  AppState.currentRole = role;

  document.querySelectorAll('.role-btn').forEach(b => {
    b.classList.toggle('active', b.dataset.role === role);
  });

  document.querySelectorAll('.app-view').forEach(v => v.classList.remove('active'));
  const target = document.getElementById(`view-${role}`);
  if (target) target.classList.add('active');

  setTimeout(() => {
    if (role === 'dispatcher') initDispatcherMap();
    if (role === 'admin') initAdminMap();
  }, 100);

  renderAll();
}

// --- LEAFLET RADAR MAPS ---
const MapIcons = {
  createIcon(category) {
    const colors = {
      accident: '#ef4444',
      suspicious: '#f59e0b',
      fire: '#dc2626',
      disaster: '#3b82f6',
      crime: '#8b5cf6',
      medical: '#10b981'
    };
    const iconNames = {
      accident: 'car-crash',
      suspicious: 'user-secret',
      fire: 'fire',
      disaster: 'cloud-showers-heavy',
      crime: 'shield-alt',
      medical: 'heartbeat'
    };

    const color = colors[category] || '#ef4444';
    const iconName = iconNames[category] || 'exclamation-circle';

    return L.divIcon({
      className: 'custom-leaflet-marker',
      html: `
        <div style="
          width: 38px; height: 38px; 
          background: ${color}; 
          border-radius: 50%; 
          border: 3px solid white; 
          box-shadow: 0 0 15px ${color}; 
          display: flex; align-items: center; justify-content: center; 
          color: white; font-size: 16px;
        ">
          <i class="fas fa-${iconName}"></i>
        </div>
      `,
      iconSize: [38, 38],
      iconAnchor: [19, 19],
      popupAnchor: [0, -20]
    });
  }
};

function renderStationMarkers() {
  if (!AppState.maps.dispatcher) return;

  AppState.markers.stations.forEach(m => m.remove());
  AppState.markers.stations = [];

  STATIONS.forEach(station => {
    const stationIcon = L.divIcon({
      className: 'station-leaflet-marker',
      html: `
        <div class="station-pin" style="background:${station.color};">
          <i class="fas fa-${station.icon}"></i>
        </div>
        <div class="station-code-badge">${station.code}</div>
      `,
      iconSize: [40, 52],
      iconAnchor: [20, 26],
      popupAnchor: [0, -26]
    });

    const marker = L.marker([station.lat, station.lng], { icon: stationIcon })
      .addTo(AppState.maps.dispatcher)
      .bindPopup(`
        <div style="font-family: var(--font-sans); min-width: 220px; font-size: 12px;">
          <div style="display:flex;align-items:center;gap:6px;margin-bottom:6px">
            <span style="background:${station.color};color:white;font-weight:800;padding:2px 6px;border-radius:3px;font-size:10px">${station.code}</span>
            <strong style="color:#111827;font-size:12px">${station.name}</strong>
          </div>
          <div style="color:#4b5563;margin-bottom:3px;"><i class="fas fa-map-marker-alt"></i> ${station.address}</div>
          <div style="color:#4b5563;margin-bottom:3px;"><i class="fas fa-user-shield"></i> Personel Siaga: <b>${station.personnelCount} Orang</b></div>
          <div style="color:#4b5563;margin-bottom:8px;"><i class="fas fa-truck"></i> Armada: ${station.availableVehicles.join(', ')}</div>
          <button onclick="window.assignStationToCurrentIncident('${station.code}', '${station.name}')" 
                  style="width:100%;background:${station.color};color:white;border:none;padding:6px 10px;border-radius:4px;font-size:11px;cursor:pointer;font-weight:700">
            <i class="fas fa-paper-plane"></i> Tugaskan Armada Pos Ini
          </button>
        </div>
      `);

    AppState.markers.stations.push(marker);
  });
}

function getPatrolPopupHtml(patrol) {
  return `
    <div style="font-family: var(--font-sans); min-width: 210px; font-size: 12px;">
      <div style="display:flex;align-items:center;gap:6px;margin-bottom:5px">
        <span style="background:${patrol.color};color:white;font-weight:800;padding:2px 6px;border-radius:3px;font-size:10px">${patrol.code}</span>
        <strong style="color:#111827;">${patrol.name}</strong>
      </div>
      <div style="color:#059669;font-weight:700;margin-bottom:3px;"><i class="fas fa-satellite-dish"></i> ${patrol.status}</div>
      <div style="color:#4b5563;margin-bottom:3px;"><i class="fas fa-tachometer-alt"></i> Kecepatan: <b>${patrol.speedKmH} km/jam</b></div>
      <div style="color:#4b5563;margin-bottom:8px;"><i class="fas fa-id-badge"></i> Petugas: ${patrol.officer}</div>
      <button onclick="window.assignUnitToIncidentFromPatrol('${patrol.code}', '${patrol.name}')" 
              style="width:100%;background:#3b82f6;color:white;border:none;padding:6px 10px;border-radius:4px;font-size:11px;cursor:pointer;font-weight:700">
        <i class="fas fa-bolt"></i> Disposisi Cepat Unit Ini
      </button>
    </div>
  `;
}

function renderPatrolMarkers() {
  if (!AppState.maps.dispatcher) return;

  if (!AppState.markers.patrols || AppState.markers.patrols.length === 0) {
    AppState.markers.patrols = PATROL_UNITS.map(patrol => {
      const patrolIcon = L.divIcon({
        className: 'patrol-leaflet-marker',
        html: `
          <div class="patrol-radar-halo" style="background:${patrol.color}33;border-color:${patrol.color}88"></div>
          <div class="patrol-radar-halo-2" style="background:${patrol.color}22;border-color:${patrol.color}66"></div>
          <div class="patrol-pin" style="background:${patrol.color};box-shadow:0 0 12px ${patrol.color}">
            <i class="fas fa-${patrol.icon}"></i>
          </div>
        `,
        iconSize: [44, 44],
        iconAnchor: [22, 22],
        popupAnchor: [0, -22]
      });

      const marker = L.marker([patrol.lat, patrol.lng], { icon: patrolIcon })
        .addTo(AppState.maps.dispatcher)
        .bindPopup(getPatrolPopupHtml(patrol));

      return { unit: patrol, marker: marker };
    });
  } else {
    AppState.markers.patrols.forEach(item => {
      item.marker.setLatLng([item.unit.lat, item.unit.lng]);
      item.marker.setPopupContent(getPatrolPopupHtml(item.unit));
    });
  }
}

let patrolTimer = null;
function startPatrolSimulation() {
  if (patrolTimer) return;
  patrolTimer = setInterval(() => {
    PATROL_UNITS.forEach(unit => {
      const nextIdx = (unit.step + 1) % unit.waypoints.length;
      const target = unit.waypoints[nextIdx];

      unit.lat += (target.lat - unit.lat) * 0.18;
      unit.lng += (target.lng - unit.lng) * 0.18;

      const dLat = Math.abs(target.lat - unit.lat);
      const dLng = Math.abs(target.lng - unit.lng);
      if (dLat < 0.0003 && dLng < 0.0003) {
        unit.step = nextIdx;
      }
    });

    if (AppState.maps.dispatcher && AppState.currentRole === 'dispatcher') {
      // renderPatrolMarkers();
      if (AppState.selectedIncident) {
        drawDispatcherRouteLine(AppState.selectedIncident);
      }
    }
  }, 3500);
}

function drawDispatcherRouteLine(incident) {
  if (!AppState.maps.dispatcher || !incident) return;

  if (AppState.markers.routeLine) {
    AppState.markers.routeLine.remove();
    AppState.markers.routeLine = null;
  }

  const responder = getClosestResponder(incident);
  if (!responder) return;

  const latlngs = [
    [responder.lat, responder.lng],
    [incident.lat, incident.lng]
  ];

  AppState.markers.routeLine = L.polyline(latlngs, {
    color: '#f59e0b',
    weight: 4,
    opacity: 0.9,
    dashArray: '8, 8',
    lineCap: 'round'
  }).addTo(AppState.maps.dispatcher);

  AppState.markers.routeLine.bindTooltip(
    `<b>Jalur Cepat Respons Darurat</b><br/>Dari: [${responder.code}] ${responder.name}<br/>Jarak: <b>${responder.distanceKm.toFixed(2)} km</b> | ETA: <b>${responder.etaMinutes.toFixed(1)} Menit</b>`,
    { permanent: false, direction: 'center', opacity: 0.95 }
  );
}

function initDispatcherMap() {
  const container = document.getElementById('map-dispatcher');
  if (!container) return;

  if (!AppState.maps.dispatcher) {
    AppState.maps.dispatcher = L.map('map-dispatcher').setView([AppState.currentLocation.lat, AppState.currentLocation.lng], 14);
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
      attribution: '© OpenStreetMap'
    }).addTo(AppState.maps.dispatcher);
  } else {
    AppState.maps.dispatcher.invalidateSize();
  }

  // Clear existing markers
  AppState.markers.dispatcher.forEach(m => m.remove());
  AppState.markers.dispatcher = [];

  AppState.incidents.forEach(inc => {
    const marker = L.marker([inc.lat, inc.lng], { icon: MapIcons.createIcon(inc.category) })
      .addTo(AppState.maps.dispatcher)
      .bindPopup(`
        <div style="font-family: var(--font-sans); min-width: 200px;">
          <strong style="font-size: 13px; color: #111827;">#${inc.id}: ${inc.title}</strong><br/>
          <span style="font-size: 11px; color: #4b5563;">Status: <b>${inc.status.toUpperCase()}</b></span><br/>
          <span style="font-size: 11px; color: #6b7280;">Lokasi: ${inc.locationName}</span><br/>
          ${inc.isClustered || (inc.witnessCount && inc.witnessCount > 1) ? `<div style="font-size:11px;color:#d97706;font-weight:700;margin:3px 0"><i class="fas fa-layer-group"></i> ${inc.witnessCount || 2} Saksi Tergabung (&lt; 150m)</div>` : ''}
          <div style="margin-top: 8px;">
            <button onclick="window.selectDispatcherIncident('${inc.id}')" style="background:#f59e0b;color:#111827;border:none;padding:5px 10px;border-radius:4px;font-size:11px;cursor:pointer;font-weight:700">
              Kelola di Panel Tindakan
            </button>
          </div>
        </div>
      `);
    AppState.markers.dispatcher.push(marker);
  });

  // Render tactical stations and moving patrols
  renderStationMarkers();
  // renderPatrolMarkers();
  // startPatrolSimulation();

  if (AppState.selectedIncident) {
    drawDispatcherRouteLine(AppState.selectedIncident);
  }
}

function initAdminMap() {
  const container = document.getElementById('map-admin');
  if (!container) return;

  if (!AppState.maps.admin) {
    AppState.maps.admin = L.map('map-admin').setView([AppState.currentLocation.lat, AppState.currentLocation.lng], 13);
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
      attribution: '© OpenStreetMap'
    }).addTo(AppState.maps.admin);
  } else {
    AppState.maps.admin.invalidateSize();
  }

  AppState.markers.admin.forEach(m => m.remove());
  AppState.markers.admin = [];

  AppState.incidents.forEach(inc => {
    const circle = L.circle([inc.lat, inc.lng], {
      color: inc.urgency === 'critical' ? '#ef4444' : inc.urgency === 'high' ? '#f59e0b' : '#3b82f6',
      fillColor: inc.urgency === 'critical' ? '#ef4444' : inc.urgency === 'high' ? '#f59e0b' : '#3b82f6',
      fillOpacity: 0.35,
      radius: inc.urgency === 'critical' ? 350 : 200
    }).addTo(AppState.maps.admin);

    circle.bindPopup(`<b>#${inc.id}: ${inc.title}</b><br/>Urgensi: ${inc.urgency.toUpperCase()}`);
    AppState.markers.admin.push(circle);
  });
}

// --- RENDER FUNCTIONS ---
function renderAll() {
  renderDispatcherFeed();
  renderAdminDashboard();
}

function getCategoryBadge(category) {
  const colors = {
    accident: 'tag-red',
    suspicious: 'tag-amber',
    fire: 'tag-red',
    disaster: 'tag-blue',
    crime: 'tag-purple',
    medical: 'tag-green'
  };
  return colors[category] || 'tag-blue';
}

function getStatusBadge(status, officerStatus = '') {
  if (status === 'resolved') {
    return '<span class="status-badge status-resolved"><i class="fas fa-check-double"></i> Selesai Ditangani</span>';
  }
  if (officerStatus === 'on_scene') {
    return '<span class="status-badge" style="background:rgba(59,130,246,0.2);color:#60a5fa;border:1px solid #3b82f6"><i class="fas fa-street-view"></i> Petugas Tiba di TKP</span>';
  }
  if (officerStatus === 'en_route') {
    return '<span class="status-badge" style="background:rgba(245,158,11,0.2);color:#fbbf24;border:1px solid #f59e0b"><i class="fas fa-shuttle-van"></i> Petugas Menuju TKP</span>';
  }
  if (status === 'responding') {
    return '<span class="status-badge status-responding"><i class="fas fa-truck-moving"></i> Armada Ditugaskan</span>';
  }
  if (status === 'verified') {
    return '<span class="status-badge status-verified"><i class="fas fa-check"></i> Terverifikasi</span>';
  }
  if (status === 'rejected') {
    return '<span class="status-badge status-rejected"><i class="fas fa-times"></i> Ditolak (Hoaks)</span>';
  }
  return '<span class="status-badge status-pending"><i class="fas fa-clock"></i> Menunggu Verifikasi</span>';
}

function formatRelativeTime(isoString) {
  const diffSec = Math.floor((Date.now() - new Date(isoString).getTime()) / 1000);
  if (diffSec < 60) return `${diffSec} dtk lalu`;
  const diffMin = Math.floor(diffSec / 60);
  if (diffMin < 60) return `${diffMin} mnt lalu`;
  const diffHour = Math.floor(diffMin / 60);
  if (diffHour < 24) return `${diffHour} jam lalu`;
  return new Date(isoString).toLocaleDateString('id-ID');
}

// Render Dispatcher Queue & Detail Panel
function renderDispatcherFeed() {
  const feed = document.getElementById('dispatcher-feed-list');
  if (!feed) return;

  feed.innerHTML = AppState.incidents.map(inc => `
    <div class="incident-item ${AppState.selectedIncident && AppState.selectedIncident.id === inc.id ? 'active' : ''}" 
         style="${AppState.selectedIncident && AppState.selectedIncident.id === inc.id ? 'border-color:var(--accent-amber);background:var(--bg-card-hover)' : ''}"
         onclick="window.selectDispatcherIncident('${inc.id}')">
      <div class="incident-item-header">
        <span style="font-size:0.75rem;font-weight:700;color:var(--accent-amber)">#${inc.id}</span>
        <span class="incident-time">${formatRelativeTime(inc.timestamp)}</span>
      </div>
      <div class="incident-title">${inc.title}</div>
      <div class="incident-location"><i class="fas fa-map-marker-alt"></i> ${inc.locationName}</div>
      <div style="margin-top:0.3rem">${getStatusBadge(inc.status, inc.officerStatus)}</div>
      ${(inc.isClustered || (inc.witnessCount && inc.witnessCount > 1)) ? `
        <div class="cluster-badge"><i class="fas fa-layer-group"></i> ${inc.witnessCount || 2} Saksi Tergabung (&lt; 150m)</div>
      ` : ''}
      ${inc.assignedUnit ? `<div style="font-size:0.75rem;color:#60a5fa;margin-top:0.25rem"><i class="fas fa-id-badge"></i> Unit: ${inc.assignedUnit}</div>` : ''}
    </div>
  `).join('');

  renderDispatcherDetailPanel();
}

function renderDispatcherDetailPanel() {
  const panel = document.getElementById('dispatcher-detail-panel');
  if (!panel) return;

  const inc = AppState.selectedIncident || AppState.incidents[0];
  if (!inc) {
    panel.innerHTML = '<div style="color:var(--text-muted);text-align:center;padding:2rem">Pilih salah satu insiden dari daftar untuk melakukan tindakan.</div>';
    return;
  }

  // Calculate Golden Hour metrics
  const nearestStn = getNearestStation(inc);
  const nearestPtl = getNearestPatrol(inc);
  const bestResp = getClosestResponder(inc);
  const etaMins = bestResp ? bestResp.etaMinutes.toFixed(1) : '3.5';
  const isGoldenHourCompliant = parseFloat(etaMins) <= 10.0;

  panel.innerHTML = `
    <div style="display:flex;justify-content:space-between;align-items:flex-start;margin-bottom:0.75rem;">
      <div>
        <span class="incident-tag ${getCategoryBadge(inc.category)}">${inc.categoryLabel}</span>
        <h3 style="font-size:1.2rem;font-weight:800;margin-top:0.3rem">${inc.title}</h3>
        <p style="font-size:0.8rem;color:var(--text-muted)">Tiket: #${inc.id} | Dibuat: ${new Date(inc.timestamp).toLocaleString('id-ID')}</p>
      </div>
      <div>${getStatusBadge(inc.status)}</div>
    </div>

    <!-- Metrik Golden Hour Response Time -->
    <div class="golden-hour-container ${isGoldenHourCompliant ? '' : 'warning'}">
      <div class="golden-hour-header">
        <span style="font-size:0.82rem;font-weight:700;color:${isGoldenHourCompliant ? '#34d399' : '#fbbf24'};display:flex;align-items:center;gap:6px">
          <i class="fas fa-stopwatch"></i> Metrik Golden Hour Response Time (Target &lt; 10 Menit)
        </span>
        <span class="golden-hour-badge ${isGoldenHourCompliant ? '' : 'warning'}">
          <i class="fas ${isGoldenHourCompliant ? 'fa-check-circle' : 'fa-exclamation-triangle'}"></i>
          ${isGoldenHourCompliant ? 'GOLDEN HOUR COMPLIANT' : 'PERINGATAN WAKTU RESPON'}
        </span>
      </div>
      <div style="font-size:0.78rem;color:var(--text-secondary);margin-bottom:0.5rem">
        Unit penanggap terdekat: <strong>[${bestResp ? bestResp.code : '-'}] ${bestResp ? bestResp.name : '-'}</strong>
      </div>
      <div class="golden-metrics-grid">
        <div class="golden-metric-item">
          <div class="golden-metric-val" style="color:${isGoldenHourCompliant ? '#34d399' : '#fbbf24'}">${etaMins} Mnt</div>
          <div class="golden-metric-lbl">Estimasi Tiba (ETA)</div>
        </div>
        <div class="golden-metric-item">
          <div class="golden-metric-val">${bestResp ? bestResp.distanceKm.toFixed(2) + ' km' : '-'}</div>
          <div class="golden-metric-lbl">Jarak ke TKP</div>
        </div>
        <div class="golden-metric-item">
          <div class="golden-metric-val">${nearestPtl ? nearestPtl.distanceKm.toFixed(2) + ' km' : '-'}</div>
          <div class="golden-metric-lbl">Pos Stasiun Terdekat</div>
        </div>
      </div>
    </div>

    <!-- Smart Incident Clustering (< 150m Anti-Duplikasi) -->
    ${(inc.isClustered || (inc.witnessCount && inc.witnessCount > 1)) ? `
      <div class="cluster-alert-box">
        <div style="display:flex;align-items:center;justify-content:space-between">
          <span style="font-size:0.84rem;font-weight:800;color:#fbbf24;display:flex;align-items:center;gap:6px">
            <i class="fas fa-layer-group"></i> Smart Incident Clustering Aktif
          </span>
          <span class="cluster-badge"><i class="fas fa-shield-alt"></i> Anti-Duplikasi Otomatis</span>
        </div>
        <p style="font-size:0.8rem;color:#f3f4f6;margin:0.4rem 0 0.5rem 0">
          Sistem mendeteksi <strong>${inc.witnessCount || (inc.additionalWitnesses ? inc.additionalWitnesses.length + 1 : 2)} saksi warga</strong> melaporkan kejadian serupa di radius &lt; 150 meter. Tiket digabung otomatis untuk mencegah redudansi panggilan darurat.
        </p>
        ${inc.additionalWitnesses && inc.additionalWitnesses.length > 0 ? `
          <div class="cluster-witness-list">
            <span style="font-size:0.75rem;font-weight:700;color:#d1d5db;">Laporan Saksi Tambahan yang Tergabung:</span>
            ${inc.additionalWitnesses.map((w, idx) => `
              <div class="cluster-witness-item">
                <div style="display:flex;justify-content:space-between;font-weight:600;color:#f9fafb;">
                  <span><i class="fas fa-user"></i> Saksi #${idx + 2}: ${w.reporterName || 'Warga Anonim'}</span>
                  <span style="font-size:0.72rem;color:#9ca3af">${formatRelativeTime(w.timestamp)}</span>
                </div>
                <div style="color:#d1d5db;margin-top:2px;">"${w.description || 'Konfirmasi kejadian serupa di TKP.'}"</div>
                ${w.mediaUrl ? `<div style="margin-top:4px"><a href="${w.mediaUrl}" target="_blank" style="color:#60a5fa;text-decoration:underline;font-size:0.72rem"><i class="fas fa-camera"></i> Lihat Foto Saksi #${idx+2}</a></div>` : ''}
              </div>
            `).join('')}
          </div>
        ` : ''}
      </div>
    ` : ''}

    <div style="background:rgba(0,0,0,0.3);padding:0.85rem;border-radius:var(--radius-md);margin-bottom:1rem;font-size:0.88rem;">
      <strong>Deskripsi dari Warga (Mobile):</strong>
      <p style="color:var(--text-secondary);margin-top:0.25rem;">${inc.description || 'Tidak ada deskripsi tambahan.'}</p>
    </div>

    <div style="display:grid;grid-template-columns:1fr 1fr;gap:0.75rem;margin-bottom:1rem;font-size:0.82rem;">
      <div style="background:var(--bg-glass);padding:0.65rem;border-radius:var(--radius-sm);border:1px solid var(--border-color)">
        <span style="color:var(--text-muted);display:block">Pelapor:</span>
        <strong>${inc.isAnonymous ? '<i class="fas fa-user-secret"></i> ' + inc.reporterName : inc.reporterName}</strong>
        <div style="color:var(--text-secondary)">${inc.reporterPhone}</div>
      </div>
      <div style="background:var(--bg-glass);padding:0.65rem;border-radius:var(--radius-sm);border:1px solid var(--border-color)">
        <span style="color:var(--text-muted);display:block">Lokasi Kejadian:</span>
        <strong style="color:var(--accent-red)"><i class="fas fa-map-marker-alt"></i> ${inc.locationName}</strong>
      </div>
    </div>

    ${inc.mediaUrl ? `
      <div style="margin-bottom:1rem;">
        <span style="font-size:0.8rem;font-weight:600;color:var(--text-secondary);display:block;margin-bottom:0.35rem">Bukti Foto / Media dari Mobile:</span>
        <div style="max-height:180px;border-radius:var(--radius-md);overflow:hidden;border:1px solid var(--border-color)">
          ${inc.mediaType === 'video' ? `<video src="${inc.mediaUrl}" controls style="width:100%;height:180px;object-fit:cover"></video>` : `<img src="${inc.mediaUrl}" alt="Bukti" style="width:100%;height:180px;object-fit:cover"/>`}
        </div>
      </div>
    ` : ''}

    <!-- Rekam Jejak Waktu Tanggap (Audit Trail SOP) -->
    <div style="background:var(--bg-glass);padding:0.85rem;border-radius:var(--radius-md);margin-bottom:1rem;border:1px solid var(--border-color)">
      <div style="font-size:0.82rem;font-weight:700;color:var(--text-secondary);margin-bottom:0.6rem;display:flex;align-items:center;justify-content:space-between">
        <span><i class="fas fa-history"></i> Rekam Jejak Waktu Tanggap (Audit Trail)</span>
        <span style="font-size:0.72rem;color:#9ca3af">Kepatuhan Standar SOP</span>
      </div>
      <div style="display:grid;grid-template-columns:repeat(auto-fit, minmax(115px, 1fr));gap:0.4rem;font-size:0.75rem;">
        <div style="background:rgba(0,0,0,0.3);padding:0.45rem;border-radius:4px;border-left:3px solid #3b82f6">
          <div style="color:#9ca3af">1. Masuk</div>
          <strong style="color:#e5e7eb">${formatTimeHM(inc.createdTimestamp || inc.timestamp)}</strong>
        </div>
        <div style="background:rgba(0,0,0,0.3);padding:0.45rem;border-radius:4px;border-left:3px solid ${inc.dispatchedAt ? '#10b981' : '#6b7280'}">
          <div style="color:#9ca3af">2. Disposisi</div>
          <strong style="color:${inc.dispatchedAt ? '#34d399' : '#9ca3af'}">${inc.dispatchedAt ? formatTimeHM(inc.dispatchedAt) : (inc.assignedUnit ? 'Terdisposisi' : 'Belum')}</strong>
        </div>
        <div style="background:rgba(0,0,0,0.3);padding:0.45rem;border-radius:4px;border-left:3px solid ${inc.enRouteAt ? '#f59e0b' : '#6b7280'}">
          <div style="color:#9ca3af">3. Menuju TKP</div>
          <strong style="color:${inc.enRouteAt ? '#fbbf24' : '#9ca3af'}">${inc.enRouteAt ? formatTimeHM(inc.enRouteAt) : (inc.officerStatus === 'en_route' || inc.officerStatus === 'on_scene' || inc.status === 'resolved' ? 'Dalam Perjalanan' : 'Menunggu')}</strong>
        </div>
        <div style="background:rgba(0,0,0,0.3);padding:0.45rem;border-radius:4px;border-left:3px solid ${inc.onSceneAt ? '#3b82f6' : '#6b7280'}">
          <div style="color:#9ca3af">4. Tiba TKP</div>
          <strong style="color:${inc.onSceneAt ? '#60a5fa' : '#9ca3af'}">${inc.onSceneAt ? formatTimeHM(inc.onSceneAt) : (inc.officerStatus === 'on_scene' || inc.status === 'resolved' ? 'Tiba di TKP' : 'Belum')}</strong>
        </div>
        <div style="background:rgba(0,0,0,0.3);padding:0.45rem;border-radius:4px;border-left:3px solid ${inc.resolvedAt ? '#10b981' : '#6b7280'}">
          <div style="color:#9ca3af">5. Selesai</div>
          <strong style="color:${inc.resolvedAt ? '#34d399' : '#9ca3af'}">${inc.resolvedAt ? formatTimeHM(inc.resolvedAt) : (inc.status === 'resolved' ? 'Selesai' : 'Belum')}</strong>
        </div>
      </div>
    </div>

    <!-- Disposisi Petugas Lapangan -->
    <div style="background:var(--bg-glass);padding:0.85rem;border-radius:var(--radius-md);margin-bottom:1rem;border:1px solid var(--border-color)">
      <div style="font-size:0.82rem;font-weight:700;color:var(--accent-amber);margin-bottom:0.5rem;display:flex;align-items:center;justify-content:space-between">
        <span><i class="fas fa-truck-pickup"></i> Disposisi Petugas Lapangan (Mobile Responder)</span>
        ${inc.officerStatus ? `<span style="font-size:0.75rem;padding:2px 8px;border-radius:4px;background:rgba(59,130,246,0.2);color:#93c5fd;font-weight:700">${inc.officerStatus.toUpperCase()}</span>` : ''}
      </div>

      ${inc.assignedUnit ? `
        <div style="font-size:0.82rem;margin-bottom:0.6rem;color:#e5e7eb;background:rgba(0,0,0,0.25);padding:0.5rem;border-radius:4px;">
          <div><strong>Unit Ditugaskan:</strong> ${inc.assignedUnit}</div>
          ${inc.assignedOfficer ? `<div><strong>Petugas / Pos:</strong> ${inc.assignedOfficer}</div>` : ''}
          ${inc.officerNotes ? `<div style="margin-top:0.3rem;color:#a7f3d0"><strong>Laporan Lapangan:</strong> "${inc.officerNotes}"</div>` : ''}
        </div>
      ` : ''}

      <div style="display:flex;gap:0.5rem;align-items:center">
        <select id="assign-unit-select" class="form-input" style="padding:0.45rem;font-size:0.82rem;flex:1">
          <option value="[POS-EMS-01] Markas Ambulans PMI Kota" ${inc.category === 'medical' ? 'selected' : ''}>🚑 [POS-EMS-01] Ambulans PMI Kota</option>
          <option value="[POS-EMS-02] Posko IGD RSUD Cut Meutia" ${inc.category === 'medical' ? 'selected' : ''}>🏥 [POS-EMS-02] Trauma Center RSUD Cut Meutia</option>
          <option value="[POS-DK-01] Pos Damkar Sektor Kota" ${inc.category === 'fire' ? 'selected' : ''}>🚒 [POS-DK-01] Damkar Banda Sakti</option>
          <option value="[POS-DK-02] Pos Damkar Sektor Muara Satu" ${inc.category === 'fire' ? 'selected' : ''}>🚒 [POS-DK-02] Damkar Muara Satu</option>
          <option value="[POLSEK-01] Polsek Banda Sakti" ${inc.category === 'crime' || inc.category === 'suspicious' ? 'selected' : ''}>🚓 [POLSEK-01] Polsek Banda Sakti (Patroli Presisi)</option>
          <option value="[POLSEK-02] Polsek Muara Satu" ${inc.category === 'crime' || inc.category === 'suspicious' ? 'selected' : ''}>🚓 [POLSEK-02] Polsek Muara Satu</option>
          <option value="[POSKO-BPBD] Posko Induk TRC BPBD" ${inc.category === 'disaster' || inc.category === 'accident' ? 'selected' : ''}>🛡️ [POSKO-BPBD] Tim TRC Bencana Alam</option>
        </select>
        <button class="btn-action btn-dispatch" style="padding:0.45rem 0.85rem;font-size:0.8rem;white-space:nowrap" onclick="window.assignUnitToIncident('${inc.id}')">
          <i class="fas fa-paper-plane"></i> Tugaskan
        </button>
      </div>
    </div>

    ${inc.resolutionMediaUrl ? `
      <div style="background:rgba(16,185,129,0.12);border:1px solid rgba(16,185,129,0.4);padding:0.85rem;border-radius:var(--radius-md);margin-bottom:1rem;">
        <span style="font-size:0.82rem;font-weight:700;color:#34d399;display:flex;align-items:center;gap:6px;margin-bottom:0.4rem">
          <i class="fas fa-clipboard-check"></i> Bukti Hasil Penanganan Petugas Lapangan:
        </span>
        <div style="max-height:180px;border-radius:var(--radius-md);overflow:hidden;border:1px solid #10b981;margin-bottom:0.5rem">
          <img src="${inc.resolutionMediaUrl}" alt="Bukti Penanganan" style="width:100%;height:180px;object-fit:cover"/>
        </div>
        <div style="font-size:0.82rem;color:#d1fae5">
          <strong>Catatan Penyelesaian:</strong> ${inc.officerNotes || 'Situasi berhasil ditangani dengan aman.'}
        </div>
        ${inc.resolvedAt ? `<div style="font-size:0.75rem;color:#9ca3af;margin-top:0.25rem">Waktu Penanganan: ${new Date(inc.resolvedAt).toLocaleString('id-ID')}</div>` : ''}
      </div>
    ` : ''}

    <div class="form-group" style="margin-bottom:0.75rem">
      <label class="form-label" style="font-size:0.8rem">Catatan Instruksi Petugas Lapangan:</label>
      <input type="text" id="dispatch-note-input" class="form-input" style="padding:0.5rem" value="${inc.dispatcherNotes || ''}" placeholder="Tulis instruksi atau catatan penanganan..."/>
    </div>

    <div class="action-btn-group">
      <button class="btn-action btn-verify" onclick="window.updateIncidentStatus('${inc.id}', 'verified')">
        <i class="fas fa-check"></i> Verifikasi
      </button>
      <button class="btn-action btn-dispatch" onclick="window.updateIncidentStatus('${inc.id}', 'responding')">
        <i class="fas fa-truck-moving"></i> Kirim Tim
      </button>
      <button class="btn-action btn-resolve" onclick="window.updateIncidentStatus('${inc.id}', 'resolved')">
        <i class="fas fa-check-double"></i> Selesai
      </button>
      <button class="btn-action btn-reject" onclick="window.updateIncidentStatus('${inc.id}', 'rejected')">
        <i class="fas fa-ban"></i> Hoaks
      </button>
    </div>
  `;
}

// Render Super Admin Dashboard
function renderAdminDashboard() {
  const totalEl = document.getElementById('stat-total-incidents');
  const activeEl = document.getElementById('stat-active-incidents');
  const responseEl = document.getElementById('stat-avg-response');
  const resolvedEl = document.getElementById('stat-resolved-rate');
  const tableBody = document.getElementById('admin-incidents-table-body');

  const total = AppState.incidents.length;
  const active = AppState.incidents.filter(i => i.status === 'pending' || i.status === 'responding' || i.status === 'verified').length;
  const resolved = AppState.incidents.filter(i => i.status === 'resolved').length;
  const resolvedRate = total > 0 ? Math.round((resolved / total) * 100) : 0;

  if (totalEl) totalEl.innerText = total;
  if (activeEl) activeEl.innerText = active;
  if (responseEl) responseEl.innerText = '3.8 Menit';
  if (resolvedEl) resolvedEl.innerText = `${resolvedRate}%`;

  if (tableBody) {
    tableBody.innerHTML = AppState.incidents.map(inc => `
      <tr>
        <td style="font-weight:700;color:var(--accent-blue)">#${inc.id}</td>
        <td>
          <div style="font-weight:600">${inc.title}</div>
          <div style="font-size:0.75rem;color:var(--text-muted)">${new Date(inc.timestamp).toLocaleDateString('id-ID')}</div>
        </td>
        <td><span class="incident-tag ${getCategoryBadge(inc.category)}">${inc.categoryLabel}</span></td>
        <td style="max-width:200px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap">${inc.locationName}</td>
        <td>${getStatusBadge(inc.status)}</td>
        <td>
          <button onclick="window.selectDispatcherIncident('${inc.id}'); switchView('dispatcher');" style="background:var(--bg-glass);border:1px solid var(--border-color);color:white;padding:4px 8px;border-radius:4px;font-size:0.75rem;cursor:pointer">
            <i class="fas fa-eye"></i> Buka di Radar
          </button>
        </td>
      </tr>
    `).join('');
  }
}

// --- GLOBAL ACTIONS ---
window.selectDispatcherIncident = function(id) {
  const inc = AppState.incidents.find(i => i.id === id);
  if (inc) {
    AppState.selectedIncident = inc;
    renderDispatcherFeed();

    if (AppState.maps.dispatcher) {
      AppState.maps.dispatcher.setView([inc.lat, inc.lng], 16);
      drawDispatcherRouteLine(inc);
    }
  }
};

window.updateIncidentStatus = function(id, newStatus) {
  const inc = AppState.incidents.find(i => i.id === id);
  if (!inc) return;

  const noteInput = document.getElementById('dispatch-note-input');
  if (noteInput && noteInput.value.trim()) {
    inc.dispatcherNotes = noteInput.value.trim();
  }

  inc.status = newStatus;
  saveDataLocally();
  renderAll();

  // Send PUT update to PHP REST API
  fetch('api/incidents.php', {
    method: 'PUT',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      id: id,
      status: newStatus,
      dispatcherNotes: inc.dispatcherNotes
    })
  }).catch(err => console.warn('API update error:', err));

  const statusNames = {
    verified: 'diverifikasi',
    responding: 'diteruskan ke unit lapangan',
    resolved: 'diselesaikan',
    rejected: 'ditandai sebagai hoaks'
  };

  showToast(`Insiden #${id} berhasil ${statusNames[newStatus] || 'diperbarui'}.`, 'success', 'Status Berubah');
};

function executeDispatchAssignment(incidentId, unitFullName, officerRoleTitle) {
  const inc = AppState.incidents.find(i => i.id === incidentId);
  if (!inc) return;

  inc.status = 'responding';
  inc.assignedUnit = unitFullName;
  inc.assignedOfficer = officerRoleTitle;
  inc.officerStatus = 'dispatched';
  inc.dispatchedAt = new Date().toISOString();
  inc.dispatcherNotes = `Disposisi cepat Command Center: ${unitFullName} diperintahkan segera meluncur ke TKP.`;

  saveDataLocally();
  renderAll();

  // Send assignment to officer_actions.php API
  fetch('api/officer_actions.php', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      action: 'assign_unit',
      incidentId: incidentId,
      unitName: unitFullName,
      officerName: officerRoleTitle
    })
  })
  .then(res => res.json())
  .then(res => {
    if (res.success) {
      showToast(`Insiden #${incidentId} berhasil didisposisikan ke ${unitFullName}!`, 'success', 'Disposisi Terkirim');
      SoundFX.playAlert('beep');
    }
  })
  .catch(err => console.warn('Disposisi error:', err));
}

window.assignStationToCurrentIncident = function(code, name) {
  const inc = AppState.selectedIncident || AppState.incidents[0];
  if (!inc) {
    showToast('Pilih insiden terlebih dahulu dari daftar antrean.', 'warning');
    return;
  }
  executeDispatchAssignment(inc.id, `[${code}] ${name}`, `Posko ${code}`);
};

window.assignUnitToIncidentFromPatrol = function(code, name) {
  const inc = AppState.selectedIncident || AppState.incidents[0];
  if (!inc) {
    showToast('Pilih insiden terlebih dahulu dari daftar antrean.', 'warning');
    return;
  }
  executeDispatchAssignment(inc.id, `[${code}] ${name}`, `Unit Patroli Bergerak ${code}`);
};

window.assignUnitToIncident = function(id) {
  const select = document.getElementById('assign-unit-select');
  const unitName = select ? select.value : 'Armada Reaksi Cepat';
  executeDispatchAssignment(id, unitName, 'Petugas Siaga');
};

window.exportIncidentsCSV = function() {
  if (AppState.incidents.length === 0) {
    showToast('Tidak ada data insiden untuk diekspor.', 'warning');
    return;
  }

  let csvContent = 'data:text/csv;charset=utf-8,';
  csvContent += 'ID,Kategori,Judul,Lokasi,Latitude,Longitude,Pelapor,Status,Waktu\n';

  AppState.incidents.forEach(inc => {
    const row = [
      inc.id,
      `"${inc.categoryLabel}"`,
      `"${inc.title.replace(/"/g, '""')}"`,
      `"${inc.locationName.replace(/"/g, '""')}"`,
      inc.lat,
      inc.lng,
      `"${inc.reporterName}"`,
      inc.status,
      `"${inc.timestamp}"`
    ].join(',');
    csvContent += row + '\n';
  });

  const encodedUri = encodeURI(csvContent);
  const link = document.createElement('a');
  link.setAttribute('href', encodedUri);
  link.setAttribute('download', `Laporan_SiapSiaga_${new Date().toISOString().slice(0, 10)}.csv`);
  document.body.appendChild(link);
  link.click();
  document.body.removeChild(link);

  showToast('Laporan insiden berhasil diunduh dalam format CSV.', 'success', 'Ekspor Selesai');
};
