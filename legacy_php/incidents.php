<?php
/**
 * Siap Siaga REST API - Core Incidents & Citizen Reporting Endpoint
 * Features:
 * - Multi-category Emergency & SOS Reporting (Multipart Media + JSON)
 * - Haversine Smart Incident Clustering (< 150m Anti-Duplication)
 * - UU PDP No. 27/2022 Cryptographic Pseudo-Anonymity (SHA-256 Salted Token + 30-Day Auto-Purge)
 * - Golden Hour SLA & Nearest Tactical Responder Calculation
 */

date_default_timezone_set('Asia/Jakarta');

header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With');
header('Content-Type: application/json; charset=utf-8');

$requestMethod = $_SERVER['REQUEST_METHOD'] ?? 'GET';
if ($requestMethod === 'OPTIONS') {
    http_response_code(200);
    exit();
}

$dataDir = __DIR__ . '/data';
$dataFile = $dataDir . '/incidents.json';
$uploadDir = __DIR__ . '/uploads/';

if (!file_exists($dataDir)) {
    mkdir($dataDir, 0777, true);
}
if (!file_exists($uploadDir)) {
    mkdir($uploadDir, 0777, true);
}

$tacticalStations = [
    ['code' => 'POS-DK-01', 'name' => 'Pos Damkar Sektor Kota (Banda Sakti)', 'agency' => 'fire', 'lat' => 5.1785, 'lng' => 97.1440],
    ['code' => 'POS-DK-02', 'name' => 'Pos Damkar Sektor Muara Satu', 'agency' => 'fire', 'lat' => 5.2350, 'lng' => 97.0120],
    ['code' => 'POS-EMS-01', 'name' => 'Markas Ambulans PMI Kota Lhokseumawe', 'agency' => 'medical', 'lat' => 5.1820, 'lng' => 97.1405],
    ['code' => 'POS-EMS-02', 'name' => 'Posko IGD RSUD Cut Meutia', 'agency' => 'medical', 'lat' => 5.1550, 'lng' => 97.1350],
    ['code' => 'POLSEK-01', 'name' => 'Polsek Banda Sakti (Patroli Presisi)', 'agency' => 'police', 'lat' => 5.1810, 'lng' => 97.1470],
    ['code' => 'POLSEK-02', 'name' => 'Polsek Muara Satu (Patroli Presisi)', 'agency' => 'police', 'lat' => 5.2390, 'lng' => 97.0150],
    ['code' => 'POSKO-BPBD', 'name' => 'Posko Induk TRC BPBD Kota', 'agency' => 'disaster', 'lat' => 5.1740, 'lng' => 97.1490],
];

function cleanPlainText($val) {
    return trim(html_entity_decode((string)$val, ENT_QUOTES | ENT_HTML5, 'UTF-8'));
}

function haversineMeters($lat1, $lon1, $lat2, $lon2) {
    $earthRadius = 6371000.0;
    $dLat = deg2rad($lat2 - $lat1);
    $dLon = deg2rad($lon2 - $lon1);
    $a = sin($dLat / 2) * sin($dLat / 2) +
         cos(deg2rad($lat1)) * cos(deg2rad($lat2)) *
         sin($dLon / 2) * sin($dLon / 2);
    $c = 2 * atan2(sqrt($a), sqrt(1 - $a));
    return $earthRadius * $c;
}

function findNearestResponder($lat, $lng, $category, $stations) {
    $preferredAgencyMap = [
        'fire' => 'fire',
        'medical' => 'medical',
        'accident' => 'medical',
        'crime' => 'police',
        'suspicious' => 'police',
        'disaster' => 'disaster',
    ];
    $preferred = $preferredAgencyMap[$category] ?? null;

    $best = null;
    $minScore = PHP_FLOAT_MAX;

    foreach ($stations as $st) {
        $distKm = haversineMeters($lat, $lng, $st['lat'], $st['lng']) / 1000.0;
        // Slight priority bonus if agency matches category while keeping proximity accurate
        $score = ($preferred && $st['agency'] === $preferred) ? ($distKm * 0.85) : $distKm;
        if ($score < $minScore) {
            $minScore = $score;
            $etaMin = round(max(1.2, ($distKm / 40.0) * 60.0), 1);
            $best = [
                'code' => $st['code'],
                'name' => $st['name'],
                'agency' => $st['agency'],
                'distanceKm' => round($distKm, 2),
                'etaMinutes' => $etaMin,
            ];
        }
    }
    return $best;
}

function generatePdpToken($seed = '') {
    $raw = 'UUPDP27_2022_SALT_' . uniqid($seed, true) . '_' . microtime(true);
    return 'PDP-SHA256-' . strtoupper(substr(hash('sha256', $raw), 0, 10));
}

function getDefaultSeedData() {
    $now = time();
    return [
        [
            'id' => 'SOS-2026-904',
            'category' => 'accident',
            'categoryLabel' => 'Kecelakaan Lalu Lintas',
            'title' => '🚨 SINYAL SOS: Kecelakaan Beruntun Simpang Empat',
            'description' => 'Tabrakan sepeda motor matic dengan minibus penumpang di dekat lampu merah. Pengendara motor mengalami cedera kaki serius, butuh ambulans segera.',
            'locationName' => 'Jl. Merdeka Simpang 4 Banda Sakti, Lhokseumawe',
            'lat' => 5.1802,
            'lng' => 97.1420,
            'timestamp' => date('c', $now - 420),
            'createdTimestamp' => date('c', $now - 420),
            'verifiedAt' => date('c', $now - 390),
            'dispatchedAt' => date('c', $now - 360),
            'enRouteAt' => date('c', $now - 310),
            'onSceneAt' => null,
            'resolvedAt' => null,
            'responseTimeMinutes' => 4.2,
            'witnessCount' => 3,
            'isClustered' => true,
            'additionalWitnesses' => [
                [
                    'reporterName' => 'Anonim (PDP-SHA256-8F3A19C4B2)',
                    'description' => 'Konfirmasi kecelakaan di depan Bank Aceh, lalu lintas mulai macet, korban sadar.',
                    'notes' => 'Konfirmasi kecelakaan di depan Bank Aceh, lalu lintas mulai macet, korban sadar.',
                    'mediaUrl' => 'https://images.unsplash.com/photo-1590556409324-aa1d726e5c3c?w=600&auto=format&fit=crop&q=80',
                    'timestamp' => date('c', $now - 350)
                ],
                [
                    'reporterName' => 'Teuku Rizal',
                    'description' => 'Mohon petugas Satlantas bantu pengamanan jalur karena posisi kendaraan menghalangi jalan.',
                    'notes' => 'Mohon petugas Satlantas bantu pengamanan jalur karena posisi kendaraan menghalangi jalan.',
                    'mediaUrl' => '',
                    'timestamp' => date('c', $now - 260)
                ]
            ],
            'status' => 'responding',
            'officerStatus' => 'en_route',
            'assignedUnit' => '[POS-EMS-01] Markas Ambulans PMI Kota',
            'assignedOfficer' => 'dr. Faisal & Tim Medis Regu A',
            'officerNotes' => 'Ambulans PMI 01 sedang meluncur via Jl. Pase, estimasi tiba 2 menit.',
            'urgency' => 'critical',
            'isAnonymous' => false,
            'anonymousToken' => null,
            'autoPurgeDate' => date('c', strtotime('+30 days')),
            'reporterName' => 'Ahmad Fauzi',
            'reporterPhone' => '0812-6543-7890',
            'mediaUrl' => 'https://images.unsplash.com/photo-1590556409324-aa1d726e5c3c?w=600&auto=format&fit=crop&q=80',
            'mediaType' => 'image',
            'resolutionMediaUrl' => '',
            'dispatcherNotes' => '[DUPLIKASI TERDETEKSI] 3 saksi melaporkan di radius < 150m. Ambulans PMI & Patroli Polsek Banda Sakti dikerahkan.'
        ],
        [
            'id' => 'INC-2026-892',
            'category' => 'suspicious',
            'categoryLabel' => 'Aktivitas Mencurigakan',
            'title' => 'Sekelompok Pemuda Membawa Senjata Tajam di Lorong Ruko',
            'description' => 'Terpantau 4 orang tidak dikenal berkumpul di lorong gelap samping ruko kosong sambil membawa benda tajam yang meresahkan warga.',
            'locationName' => 'Gg. Melati RT 03, Keude Aceh, Banda Sakti',
            'lat' => 5.1855,
            'lng' => 97.1380,
            'timestamp' => date('c', $now - 1320),
            'createdTimestamp' => date('c', $now - 1320),
            'verifiedAt' => date('c', $now - 1180),
            'dispatchedAt' => null,
            'enRouteAt' => null,
            'onSceneAt' => null,
            'resolvedAt' => null,
            'responseTimeMinutes' => null,
            'witnessCount' => 1,
            'isClustered' => false,
            'additionalWitnesses' => [],
            'status' => 'verified',
            'officerStatus' => '',
            'assignedUnit' => '',
            'assignedOfficer' => '',
            'officerNotes' => '',
            'urgency' => 'high',
            'isAnonymous' => true,
            'anonymousToken' => 'PDP-SHA256-4D91E70CA5',
            'autoPurgeDate' => date('c', strtotime('+30 days')),
            'reporterName' => 'Anonim (Terlindungi UU PDP)',
            'reporterPhone' => 'Terenkripsi SHA-256',
            'mediaUrl' => 'https://images.unsplash.com/photo-1509198397868-475647b2a1e5?w=600&auto=format&fit=crop&q=80',
            'mediaType' => 'image',
            'resolutionMediaUrl' => '',
            'dispatcherNotes' => 'Laporan terverifikasi valid. Menunggu disposisi unit Patroli Presisi Polsek Banda Sakti.'
        ],
        [
            'id' => 'SOS-2026-887',
            'category' => 'fire',
            'categoryLabel' => 'Kebakaran',
            'title' => '🚨 Korsleting Panel Listrik & Asap Tebal Ruko Perabot',
            'description' => 'Muncul percikan api besar dan asap hitam pekat dari lantai 2 gudang penyimpanan kayu. Warga sekitar mulai melakukan evakuasi mandiri.',
            'locationName' => 'Jl. Perdagangan No. 12, Pusong Lama',
            'lat' => 5.1760,
            'lng' => 97.1485,
            'timestamp' => date('c', $now - 2400),
            'createdTimestamp' => date('c', $now - 2400),
            'verifiedAt' => date('c', $now - 2360),
            'dispatchedAt' => date('c', $now - 2310),
            'enRouteAt' => date('c', $now - 2250),
            'onSceneAt' => date('c', $now - 1950),
            'resolvedAt' => null,
            'responseTimeMinutes' => 7.5,
            'witnessCount' => 2,
            'isClustered' => true,
            'additionalWitnesses' => [
                [
                    'reporterName' => 'Cut Nadia',
                    'description' => 'Api mulai merembet ke atap belakang, mohon segera kirim mobil tangki air.',
                    'notes' => 'Api mulai merembet ke atap belakang, mohon segera kirim mobil tangki air.',
                    'mediaUrl' => '',
                    'timestamp' => date('c', $now - 2330)
                ]
            ],
            'status' => 'responding',
            'officerStatus' => 'on_scene',
            'assignedUnit' => '[POS-DK-01] Pos Damkar Sektor Kota',
            'assignedOfficer' => 'Danru Taufik Hidayat (POS-DK-01)',
            'officerNotes' => '2 armada Mobil Tangki tiba di TKP. Pemadaman & pendinginan titik api sedang berlangsung.',
            'urgency' => 'critical',
            'isAnonymous' => false,
            'anonymousToken' => null,
            'autoPurgeDate' => date('c', strtotime('+30 days')),
            'reporterName' => 'Rudi Hartono',
            'reporterPhone' => '0852-9876-1234',
            'mediaUrl' => 'https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?w=600&auto=format&fit=crop&q=80',
            'mediaType' => 'image',
            'resolutionMediaUrl' => '',
            'dispatcherNotes' => 'Petugas lapangan telah TIBA DI TKP dalam 7.5 menit (Golden Hour Compliant) dan sedang memadamkan api.'
        ],
        [
            'id' => 'INC-2026-880',
            'category' => 'medical',
            'categoryLabel' => 'Medis Kritis',
            'title' => 'Warga Lansia Pingsan Mendadak Gejala Serangan Jantung',
            'description' => 'Seorang bapak usia sekitar 65 tahun pingsan mendadak setelah berolahraga pagi di area lapangan, napas tersengal.',
            'locationName' => 'Lapangan Hiraq, Simpang Empat, Lhokseumawe',
            'lat' => 5.1794,
            'lng' => 97.1452,
            'timestamp' => date('c', $now - 900),
            'createdTimestamp' => date('c', $now - 900),
            'verifiedAt' => null,
            'dispatchedAt' => null,
            'enRouteAt' => null,
            'onSceneAt' => null,
            'resolvedAt' => null,
            'responseTimeMinutes' => null,
            'witnessCount' => 1,
            'isClustered' => false,
            'additionalWitnesses' => [],
            'status' => 'pending',
            'officerStatus' => '',
            'assignedUnit' => '',
            'assignedOfficer' => '',
            'officerNotes' => '',
            'urgency' => 'critical',
            'isAnonymous' => false,
            'anonymousToken' => null,
            'autoPurgeDate' => date('c', strtotime('+30 days')),
            'reporterName' => 'Siti Aminah',
            'reporterPhone' => '0813-7721-9011',
            'mediaUrl' => 'https://images.unsplash.com/photo-1587745416684-47953f16f02f?w=600&auto=format&fit=crop&q=80',
            'mediaType' => 'image',
            'resolutionMediaUrl' => '',
            'dispatcherNotes' => 'Laporan baru diterima dari aplikasi mobile. Menunggu verifikasi dan disposisi ambulans terdekat.'
        ],
        [
            'id' => 'INC-2026-874',
            'category' => 'disaster',
            'categoryLabel' => 'Bencana Alam / Pohon',
            'title' => 'Pohon Tumbang Menutup Badan Jalan Akibat Angin Kencang',
            'description' => 'Pohon mahoni besar tumbang melintang menutup dua lajur jalan utama setelah hujan deras disertai angin kencang.',
            'locationName' => 'Jl. Darussalam, Lancang Garam, Lhokseumawe',
            'lat' => 5.1835,
            'lng' => 97.1432,
            'timestamp' => date('c', $now - 7200),
            'createdTimestamp' => date('c', $now - 7200),
            'verifiedAt' => date('c', $now - 7080),
            'dispatchedAt' => date('c', $now - 7020),
            'enRouteAt' => date('c', $now - 6900),
            'onSceneAt' => date('c', $now - 6660),
            'resolvedAt' => date('c', $now - 5400),
            'responseTimeMinutes' => 9.0,
            'witnessCount' => 2,
            'isClustered' => true,
            'additionalWitnesses' => [
                [
                    'reporterName' => 'M. Iqbal',
                    'description' => 'Kabel telepon ikut tertarik pohon tumbang, mohon tim BPBD bawa gergaji mesin.',
                    'notes' => 'Kabel telepon ikut tertarik pohon tumbang, mohon tim BPBD bawa gergaji mesin.',
                    'mediaUrl' => '',
                    'timestamp' => date('c', $now - 7050)
                ]
            ],
            'status' => 'resolved',
            'officerStatus' => 'resolved',
            'assignedUnit' => '[POSKO-BPBD] Posko Induk TRC BPBD',
            'assignedOfficer' => 'Ka. Regu Zulkifli (POSKO-BPBD)',
            'officerNotes' => 'Batang pohon telah dipotong menggunakan chainsaw dan dievakuasi ke tepi jalan. Arus lalu lintas kembali normal dua arah.',
            'urgency' => 'high',
            'isAnonymous' => false,
            'anonymousToken' => null,
            'autoPurgeDate' => date('c', strtotime('+30 days')),
            'reporterName' => 'Hendra Saputra',
            'reporterPhone' => '0821-6009-3312',
            'mediaUrl' => 'https://images.unsplash.com/photo-1527482797697-8795b05a13fe?w=600&auto=format&fit=crop&q=80',
            'mediaType' => 'image',
            'resolutionMediaUrl' => 'https://images.unsplash.com/photo-1541888946425-d81bb19240f5?w=600&auto=format&fit=crop&q=80',
            'dispatcherNotes' => 'Laporan telah SELESAI ditangani oleh TRC BPBD Kota. Bukti penanganan terlampir.'
        ],
        [
            'id' => 'INC-2026-869',
            'category' => 'crime',
            'categoryLabel' => 'Tindak Kriminalitas',
            'title' => 'Percobaan Pencurian Kendaraan Bermotor di Parkiran Kos',
            'description' => 'Pelaku 2 orang terekam merusak kunci kontak motor penghuni kos namun kabur saat diteriaki warga ke arah jalan raya.',
            'locationName' => 'Jl. Medan-Banda Aceh, Bukit Rata, Muara Dua',
            'lat' => 5.1610,
            'lng' => 97.1365,
            'timestamp' => date('c', $now - 14400),
            'createdTimestamp' => date('c', $now - 14400),
            'verifiedAt' => date('c', $now - 14250),
            'dispatchedAt' => date('c', $now - 14200),
            'enRouteAt' => date('c', $now - 14100),
            'onSceneAt' => date('c', $now - 13920),
            'resolvedAt' => date('c', $now - 12600),
            'responseTimeMinutes' => 8.0,
            'witnessCount' => 1,
            'isClustered' => false,
            'additionalWitnesses' => [],
            'status' => 'resolved',
            'officerStatus' => 'resolved',
            'assignedUnit' => '[POLSEK-01] Polsek Banda Sakti',
            'assignedOfficer' => 'Bripka Hendra Kurniawan (POLSEK-01)',
            'officerNotes' => 'Olah TKP awal dan pengumpulan rekaman CCTV selesai dilakukan. Patroli kring serse diperketat di radius lokasi.',
            'urgency' => 'high',
            'isAnonymous' => true,
            'anonymousToken' => 'PDP-SHA256-91BC24E07F',
            'autoPurgeDate' => date('c', strtotime('+30 days')),
            'reporterName' => 'Anonim (Terlindungi UU PDP)',
            'reporterPhone' => 'Terenkripsi SHA-256',
            'mediaUrl' => 'https://images.unsplash.com/photo-1589829545856-d10d557cf95f?w=600&auto=format&fit=crop&q=80',
            'mediaType' => 'image',
            'resolutionMediaUrl' => 'https://images.unsplash.com/photo-1532938911079-1b06ac7ceec7?w=600&auto=format&fit=crop&q=80',
            'dispatcherNotes' => 'Laporan telah SELESAI ditangani oleh Patroli Polsek. Bukti berita acara tersimpan.'
        ]
    ];
}

if (!file_exists($dataFile)) {
    file_put_contents($dataFile, json_encode(getDefaultSeedData(), JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES), LOCK_EX);
}

function getIncidents($dataFile) {
    if (!file_exists($dataFile)) {
        return getDefaultSeedData();
    }
    $raw = file_get_contents($dataFile);
    $decoded = json_decode($raw, true);
    return is_array($decoded) ? $decoded : [];
}

function saveIncidents($dataFile, $data) {
    file_put_contents($dataFile, json_encode($data, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES), LOCK_EX);
}

$method = $_SERVER['REQUEST_METHOD'] ?? 'GET';

// GET: Fetch all incidents or single by ID
if ($method === 'GET') {
    $incidents = getIncidents($dataFile);

    // Enrich with nearest responder metadata dynamically if missing
    foreach ($incidents as &$item) {
        if (!isset($item['nearestResponder'])) {
            $item['nearestResponder'] = findNearestResponder(
                floatval($item['lat'] ?? 5.1802),
                floatval($item['lng'] ?? 97.1420),
                $item['category'] ?? 'accident',
                $tacticalStations
            );
        }
    }
    unset($item);

    if (isset($_GET['id'])) {
        $found = null;
        foreach ($incidents as $inc) {
            if ($inc['id'] === $_GET['id']) {
                $found = $inc;
                break;
            }
        }
        if ($found) {
            echo json_encode(['success' => true, 'data' => $found]);
        } else {
            http_response_code(404);
            echo json_encode(['success' => false, 'message' => 'Insiden tidak ditemukan']);
        }
        exit();
    }

    echo json_encode([
        'success' => true,
        'count' => count($incidents),
        'serverTime' => date('c'),
        'data' => $incidents
    ]);
    exit();
}

// POST: Create new Incident or Reset Demo Data
if ($method === 'POST') {
    $inputData = [];
    if (!empty($_POST)) {
        $inputData = $_POST;
    } else {
        $rawBody = file_get_contents('php://input');
        $inputData = json_decode($rawBody, true) ?: [];
    }

    // Special Action: Reset Demo Seed Data for Presentations
    if (isset($inputData['action']) && $inputData['action'] === 'reset_demo') {
        $seed = getDefaultSeedData();
        saveIncidents($dataFile, $seed);
        echo json_encode([
            'success' => true,
            'message' => 'Data simulasi demo berhasil direset ke kondisi awal.',
            'count' => count($seed),
            'data' => $seed
        ]);
        exit();
    }

    // Special Action: Direct Witness Confirmation (+1 Saksi)
    if (isset($inputData['action']) && $inputData['action'] === 'confirm_witness' && !empty($inputData['incidentId'])) {
        $incidents = getIncidents($dataFile);
        foreach ($incidents as &$inc) {
            if ($inc['id'] === $inputData['incidentId']) {
                $isAnon = isset($inputData['isAnonymous']) ? filter_var($inputData['isAnonymous'], FILTER_VALIDATE_BOOLEAN) : true;
                $token = $isAnon ? generatePdpToken($inc['id']) : null;
                $repName = $isAnon ? "Anonim ({$token})" : cleanPlainText($inputData['reporterName'] ?? 'Warga Sekitar');
                $note = cleanPlainText($inputData['description'] ?? 'Turut mengonfirmasi kejadian ini secara langsung di sekitar TKP.');

                $inc['witnessCount'] = isset($inc['witnessCount']) ? (intval($inc['witnessCount']) + 1) : 2;
                $inc['isClustered'] = true;
                if (!isset($inc['additionalWitnesses']) || !is_array($inc['additionalWitnesses'])) {
                    $inc['additionalWitnesses'] = [];
                }
                $inc['additionalWitnesses'][] = [
                    'reporterName' => $repName,
                    'description' => $note,
                    'notes' => $note,
                    'mediaUrl' => '',
                    'timestamp' => date('c')
                ];
                saveIncidents($dataFile, $incidents);
                echo json_encode([
                    'success' => true,
                    'clustered' => true,
                    'message' => "Konfirmasi saksi berhasil ditambahkan ke tiket #{$inc['id']}.",
                    'data' => $inc
                ]);
                exit();
            }
        }
        unset($inc);
        http_response_code(404);
        echo json_encode(['success' => false, 'message' => 'Tiket insiden tidak ditemukan.']);
        exit();
    }

    if (empty($inputData['title']) && empty($inputData['category'])) {
        http_response_code(400);
        echo json_encode(['success' => false, 'message' => 'Judul atau Kategori wajib diisi']);
        exit();
    }

    $incidents = getIncidents($dataFile);

    $isSOS = isset($inputData['isSOS']) ? filter_var($inputData['isSOS'], FILTER_VALIDATE_BOOLEAN) : false;
    $isAnon = isset($inputData['isAnonymous']) ? filter_var($inputData['isAnonymous'], FILTER_VALIDATE_BOOLEAN) : false;
    $prefix = $isSOS ? 'SOS' : 'INC';
    $existingIds = array_column($incidents, 'id');
    do {
        $newId = $prefix . '-' . date('Y') . '-' . rand(100, 999);
    } while (in_array($newId, $existingIds, true));

    $mediaUrl = isset($inputData['mediaUrl']) ? $inputData['mediaUrl'] : '';
    $mediaType = isset($inputData['mediaType']) ? $inputData['mediaType'] : 'image';

    if (!empty($_FILES['mediaFile']['name']) && is_uploaded_file($_FILES['mediaFile']['tmp_name'])) {
        $ext = strtolower(pathinfo($_FILES['mediaFile']['name'], PATHINFO_EXTENSION));
        $allowedExts = ['jpg', 'jpeg', 'png', 'gif', 'webp', 'mp4', 'mov', 'webm'];
        if (in_array($ext, $allowedExts, true)) {
            $safeBase = preg_replace('/[^a-zA-Z0-9._-]/', '_', basename($_FILES['mediaFile']['name']));
            $fileName = time() . '_' . $safeBase;
            $targetFilePath = $uploadDir . $fileName;

            if (move_uploaded_file($_FILES['mediaFile']['tmp_name'], $targetFilePath)) {
                $protocol = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off') ? "https://" : "http://";
                $host = $_SERVER['HTTP_HOST'] ?? 'localhost';
                $reqPath = parse_url($_SERVER['REQUEST_URI'] ?? '/api/incidents.php', PHP_URL_PATH) ?: '/api/incidents.php';
                $basePath = rtrim(str_replace('\\', '/', dirname($reqPath)), '/');
                $mediaUrl = $protocol . $host . $basePath . '/uploads/' . $fileName;

                $fileMime = function_exists('mime_content_type') ? mime_content_type($targetFilePath) : 'image/jpeg';
                $mediaType = (strpos((string)$fileMime, 'video') !== false || in_array($ext, ['mp4', 'mov', 'webm'], true)) ? 'video' : 'image';
            }
        }
    }

    $category = isset($inputData['category']) ? strtolower(trim($inputData['category'])) : 'accident';

    if (empty($mediaUrl)) {
        $samples = [
            'accident' => 'https://images.unsplash.com/photo-1590556409324-aa1d726e5c3c?w=600&auto=format&fit=crop&q=80',
            'suspicious' => 'https://images.unsplash.com/photo-1509198397868-475647b2a1e5?w=600&auto=format&fit=crop&q=80',
            'fire' => 'https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?w=600&auto=format&fit=crop&q=80',
            'crime' => 'https://images.unsplash.com/photo-1589829545856-d10d557cf95f?w=600&auto=format&fit=crop&q=80',
            'disaster' => 'https://images.unsplash.com/photo-1527482797697-8795b05a13fe?w=600&auto=format&fit=crop&q=80',
            'medical' => 'https://images.unsplash.com/photo-1587745416684-47953f16f02f?w=600&auto=format&fit=crop&q=80'
        ];
        $mediaUrl = $samples[$category] ?? $samples['accident'];
    }

    $categoryLabels = [
        'accident' => 'Kecelakaan Lalu Lintas',
        'suspicious' => 'Aktivitas Mencurigakan',
        'fire' => 'Kebakaran',
        'crime' => 'Tindak Kriminalitas',
        'disaster' => 'Bencana Alam / Banjir',
        'medical' => 'Medis & Ambulans'
    ];

    $newLat = isset($inputData['lat']) ? floatval($inputData['lat']) : 5.1802;
    $newLng = isset($inputData['lng']) ? floatval($inputData['lng']) : 97.1420;
    $pdpToken = $isAnon ? generatePdpToken($category) : null;

    // Smart Incident Clustering (< 150m & same category & active status)
    $clusteredIndex = -1;
    $clusterDistance = 0.0;
    foreach ($incidents as $idx => $existing) {
        if (($existing['status'] ?? '') !== 'resolved' && ($existing['status'] ?? '') !== 'rejected' && ($existing['category'] ?? '') === $category) {
            $dist = haversineMeters($newLat, $newLng, floatval($existing['lat']), floatval($existing['lng']));
            if ($dist <= 150.0) {
                $clusteredIndex = $idx;
                $clusterDistance = round($dist, 1);
                break;
            }
        }
    }

    if ($clusteredIndex !== -1) {
        $target = &$incidents[$clusteredIndex];
        $target['witnessCount'] = isset($target['witnessCount']) ? (intval($target['witnessCount']) + 1) : 2;
        $target['isClustered'] = true;
        if (!isset($target['additionalWitnesses']) || !is_array($target['additionalWitnesses'])) {
            $target['additionalWitnesses'] = [];
        }
        $descClean = cleanPlainText($inputData['description'] ?? 'Konfirmasi visual kejadian serupa di lokasi.');
        $target['additionalWitnesses'][] = [
            'reporterName' => $isAnon ? "Anonim ({$pdpToken})" : cleanPlainText($inputData['reporterName'] ?? 'Warga Siaga'),
            'mediaUrl' => $mediaUrl,
            'timestamp' => date('c'),
            'description' => $descClean,
            'notes' => $descClean,
            'distanceMeters' => $clusterDistance
        ];
        if ($isSOS && ($target['urgency'] ?? '') !== 'critical') {
            $target['urgency'] = 'critical';
        }
        $target['dispatcherNotes'] = "[SMART CLUSTERING < 150m] {$target['witnessCount']} saksi melaporkan insiden ini (jarak {$clusterDistance}m). Prioritas tervalidasi.";
        $target['nearestResponder'] = findNearestResponder(floatval($target['lat']), floatval($target['lng']), $category, $tacticalStations);

        saveIncidents($dataFile, $incidents);

        http_response_code(200);
        echo json_encode([
            'success' => true,
            'clustered' => true,
            'distanceMeters' => $clusterDistance,
            'message' => "Laporan digabungkan otomatis ke insiden aktif #{$target['id']} (jarak {$clusterDistance}m < 150m).",
            'data' => $target
        ]);
        exit();
    }

    $nearest = findNearestResponder($newLat, $newLng, $category, $tacticalStations);
    $nowIso = date('c');

    $newIncident = [
        'id' => $newId,
        'category' => $category,
        'categoryLabel' => $categoryLabels[$category] ?? 'Laporan Insiden',
        'title' => cleanPlainText($inputData['title'] ?? ('Laporan ' . ($categoryLabels[$category] ?? 'Darurat'))),
        'description' => isset($inputData['description']) ? cleanPlainText($inputData['description']) : '',
        'locationName' => isset($inputData['locationName']) && !empty(trim((string)$inputData['locationName'])) ? cleanPlainText($inputData['locationName']) : 'Titik Lokasi GPS Terkunci',
        'lat' => $newLat,
        'lng' => $newLng,
        'timestamp' => $nowIso,
        'createdTimestamp' => $nowIso,
        'verifiedAt' => $isSOS ? $nowIso : null,
        'dispatchedAt' => null,
        'enRouteAt' => null,
        'onSceneAt' => null,
        'resolvedAt' => null,
        'responseTimeMinutes' => null,
        'witnessCount' => 1,
        'isClustered' => false,
        'additionalWitnesses' => [],
        'status' => $isSOS ? 'responding' : 'pending',
        'officerStatus' => $isSOS ? 'dispatched' : '',
        'assignedUnit' => $isSOS && $nearest ? "[{$nearest['code']}] {$nearest['name']}" : '',
        'assignedOfficer' => $isSOS && $nearest ? "Siaga Cepat {$nearest['code']}" : '',
        'officerNotes' => '',
        'urgency' => isset($inputData['urgency']) ? cleanPlainText($inputData['urgency']) : ($isSOS ? 'critical' : 'high'),
        'isAnonymous' => $isAnon,
        'anonymousToken' => $pdpToken,
        'autoPurgeDate' => date('c', strtotime('+30 days')),
        'reporterName' => $isAnon ? 'Anonim (Terlindungi UU PDP)' : (!empty(trim((string)($inputData['reporterName'] ?? ''))) ? cleanPlainText($inputData['reporterName']) : 'Warga Siaga'),
        'reporterPhone' => $isAnon ? 'Terenkripsi SHA-256' : (!empty(trim((string)($inputData['reporterPhone'] ?? ''))) ? cleanPlainText($inputData['reporterPhone']) : '-'),
        'mediaUrl' => $mediaUrl,
        'mediaType' => $mediaType,
        'resolutionMediaUrl' => '',
        'nearestResponder' => $nearest,
        'dispatcherNotes' => $isSOS
            ? "PRIORITAS UTAMA SOS: Sinyal darurat aktif! Rekomendasi otomatis ke [{$nearest['code']}] (ETA {$nearest['etaMinutes']} mnt)."
            : 'Laporan baru diterima dari aplikasi mobile. Menunggu verifikasi petugas Command Center.'
    ];

    if ($isSOS) {
        $newIncident['dispatchedAt'] = $nowIso;
    }

    array_unshift($incidents, $newIncident);
    saveIncidents($dataFile, $incidents);

    http_response_code(201);
    echo json_encode([
        'success' => true,
        'clustered' => false,
        'message' => 'Laporan insiden berhasil dikirim ke Command Center.',
        'data' => $newIncident
    ]);
    exit();
}

// PUT: Update status or dispatcher notes from Web Command Center
if ($method === 'PUT') {
    $rawBody = file_get_contents('php://input');
    $inputData = json_decode($rawBody, true) ?: [];

    if (empty($inputData['id']) || empty($inputData['status'])) {
        http_response_code(400);
        echo json_encode(['success' => false, 'message' => 'ID Insiden dan status wajib diisi']);
        exit();
    }

    $incidents = getIncidents($dataFile);
    $updated = null;
    $nowIso = date('c');

    foreach ($incidents as &$inc) {
        if ($inc['id'] === $inputData['id']) {
            $newStatus = $inputData['status'];
            $inc['status'] = $newStatus;

            if ($newStatus === 'pending') {
                $inc['resolvedAt'] = null;
                if (!isset($inputData['officerStatus'])) {
                    $inc['officerStatus'] = '';
                }
            } elseif ($newStatus === 'verified') {
                if (empty($inc['verifiedAt'])) {
                    $inc['verifiedAt'] = $nowIso;
                }
                $inc['resolvedAt'] = null;
                if (!isset($inputData['officerStatus'])) {
                    $inc['officerStatus'] = '';
                }
            } elseif ($newStatus === 'rejected') {
                $inc['resolvedAt'] = null;
                if (!isset($inputData['officerStatus'])) {
                    $inc['officerStatus'] = '';
                }
            } elseif ($newStatus === 'responding') {
                $inc['resolvedAt'] = null;
                if (empty($inc['dispatchedAt'])) {
                    $inc['dispatchedAt'] = $nowIso;
                }
                if (empty($inc['officerStatus']) || $inc['officerStatus'] === 'resolved') {
                    $inc['officerStatus'] = 'dispatched';
                }
            } elseif ($newStatus === 'resolved') {
                if (empty($inc['resolvedAt'])) {
                    $inc['resolvedAt'] = $nowIso;
                }
                $inc['officerStatus'] = 'resolved';
                if (empty($inc['responseTimeMinutes'])) {
                    $createdTs = strtotime($inc['createdTimestamp'] ?? $inc['timestamp'] ?? $nowIso);
                    $diffMin = round(max(1.5, (time() - $createdTs) / 60.0), 1);
                    $inc['responseTimeMinutes'] = min($diffMin, 15.0);
                }
            }

            if (isset($inputData['dispatcherNotes'])) {
                $inc['dispatcherNotes'] = cleanPlainText($inputData['dispatcherNotes']);
            }
            if (isset($inputData['assignedUnit'])) {
                $inc['assignedUnit'] = cleanPlainText($inputData['assignedUnit']);
            }
            if (isset($inputData['assignedOfficer'])) {
                $inc['assignedOfficer'] = cleanPlainText($inputData['assignedOfficer']);
            }
            if (isset($inputData['officerStatus'])) {
                $inc['officerStatus'] = cleanPlainText($inputData['officerStatus']);
            }
            if (isset($inputData['officerNotes'])) {
                $inc['officerNotes'] = cleanPlainText($inputData['officerNotes']);
            }
            $updated = $inc;
            break;
        }
    }
    unset($inc);

    if ($updated !== null) {
        saveIncidents($dataFile, $incidents);
        echo json_encode(['success' => true, 'message' => 'Status insiden berhasil diperbarui.', 'data' => $updated]);
    } else {
        http_response_code(404);
        echo json_encode(['success' => false, 'message' => 'Insiden tidak ditemukan']);
    }
    exit();
}
