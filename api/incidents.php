<?php
/**
 * Siap Siaga REST API
 * Handles CRUD operations for Flutter Mobile App & Web Command Center
 */

header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With');
header('Content-Type: application/json; charset=utf-8');

$requestMethod = $_SERVER['REQUEST_METHOD'] ?? 'GET';
if ($requestMethod === 'OPTIONS') {
    http_response_code(200);
    exit();
}

$dataFile = __DIR__ . '/data/incidents.json';
$uploadDir = __DIR__ . '/uploads/';

// Ensure directories exist
if (!file_exists(__DIR__ . '/data')) {
    mkdir(__DIR__ . '/data', 0777, true);
}
if (!file_exists($uploadDir)) {
    mkdir($uploadDir, 0777, true);
}

// Initial Seed Data if JSON doesn't exist
if (!file_exists($dataFile)) {
    $initialData = [
        [
            'id' => 'INC-2026-081',
            'category' => 'accident',
            'categoryLabel' => 'Kecelakaan Lalu Lintas',
            'title' => 'Tabrakan Sepeda Motor vs Minibus',
            'description' => 'Terjadi tabrakan antara motor Beat hitam dan minibus di perempatan. 1 korban luka di bagian kaki, membutuhkan ambulans segera.',
            'locationName' => 'Jl. Merdeka No. 45 (Dekat Simpang 4)',
            'lat' => 5.1802,
            'lng' => 97.1420,
            'timestamp' => date('c', strtotime('-15 minutes')),
            'status' => 'responding',
            'urgency' => 'high',
            'isAnonymous' => false,
            'reporterName' => 'Ahmad Fauzi',
            'reporterPhone' => '0812-3456-7890',
            'mediaUrl' => 'https://images.unsplash.com/photo-1590556409324-aa1d726e5c3c?w=600&auto=format&fit=crop&q=80',
            'mediaType' => 'image',
            'dispatcherNotes' => 'Tim Medis & Patroli Lantas Pos 1 sedang meluncur ke lokasi.'
        ],
        [
            'id' => 'INC-2026-082',
            'category' => 'suspicious',
            'categoryLabel' => 'Aktivitas Mencurigakan',
            'title' => 'Sekelompok Pemuda Membawa Senjata Tajam',
            'description' => 'Ada 4 orang mencurigakan berkumpul di lorong gelap samping ruko kosong sejak 1 jam lalu sambil membawa benda tajam.',
            'locationName' => 'Gg. Melati RT 03 / RW 02',
            'lat' => 5.1855,
            'lng' => 97.1380,
            'timestamp' => date('c', strtotime('-45 minutes')),
            'status' => 'verified',
            'urgency' => 'medium',
            'isAnonymous' => true,
            'reporterName' => 'Anonim (Warga Terlindungi)',
            'reporterPhone' => 'Dirahasiakan',
            'mediaUrl' => 'https://images.unsplash.com/photo-1509198397868-475647b2a1e5?w=600&auto=format&fit=crop&q=80',
            'mediaType' => 'image',
            'dispatcherNotes' => 'Laporan telah diverifikasi, patroli malam Polsek telah dihubungi.'
        ],
        [
            'id' => 'INC-2026-083',
            'category' => 'fire',
            'categoryLabel' => 'Kebakaran',
            'title' => 'Kebakaran Konsleting Listrik Gudang Kayu',
            'description' => 'Asap tebal dan kobaran api muncul dari gudang belakang toko perabot. Warga sedang berusaha memadamkan dengan air seadanya.',
            'locationName' => 'Jl. Perdagangan No. 12',
            'lat' => 5.1760,
            'lng' => 97.1485,
            'timestamp' => date('c', strtotime('-2 hours')),
            'status' => 'resolved',
            'urgency' => 'critical',
            'isAnonymous' => false,
            'reporterName' => 'Rudi Hartono',
            'reporterPhone' => '0852-9876-1234',
            'mediaUrl' => 'https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?w=600&auto=format&fit=crop&q=80',
            'mediaType' => 'image',
            'dispatcherNotes' => 'Damkar tiba pukul 14:15. Api berhasil dipadamkan tuntas, tidak ada korban jiwa.'
        ]
    ];
    file_put_contents($dataFile, json_encode($initialData, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES));
}

function getIncidents($dataFile) {
    $raw = file_get_contents($dataFile);
    return json_decode($raw, true) ?: [];
}

function saveIncidents($dataFile, $data) {
    file_put_contents($dataFile, json_encode($data, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES));
}

function haversineMeters($lat1, $lon1, $lat2, $lon2) {
    $earthRadius = 6371000;
    $dLat = deg2rad($lat2 - $lat1);
    $dLon = deg2rad($lon2 - $lon1);
    $a = sin($dLat / 2) * sin($dLat / 2) +
         cos(deg2rad($lat1)) * cos(deg2rad($lat2)) *
         sin($dLon / 2) * sin($dLon / 2);
    $c = 2 * atan2(sqrt($a), sqrt(1 - $a));
    return $earthRadius * $c;
}

$method = $_SERVER['REQUEST_METHOD'] ?? 'GET';

// GET: Fetch all incidents or single by ID
if ($method === 'GET') {
    $incidents = getIncidents($dataFile);
    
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
            echo json_encode(['success' => false, 'message' => 'Incident not found']);
        }
        exit();
    }
    
    echo json_encode([
        'success' => true,
        'count' => count($incidents),
        'data' => $incidents
    ]);
    exit();
}

// POST: Create new Incident (from Flutter Mobile App or Web)
if ($method === 'POST') {
    // Check if multipart form data (with file upload) or raw JSON
    $inputData = [];
    if (!empty($_POST)) {
        $inputData = $_POST;
    } else {
        $rawBody = file_get_contents('php://input');
        $inputData = json_decode($rawBody, true) ?: [];
    }

    if (empty($inputData['title']) && empty($inputData['category'])) {
        http_response_code(400);
        echo json_encode(['success' => false, 'message' => 'Title and Category are required']);
        exit();
    }

    $incidents = getIncidents($dataFile);

    // Generate ID
    $isSOS = isset($inputData['isSOS']) ? filter_var($inputData['isSOS'], FILTER_VALIDATE_BOOLEAN) : false;
    $prefix = $isSOS ? 'SOS' : 'INC';
    $newId = $prefix . '-' . date('Y') . '-' . rand(100, 999);

    // Handle File Upload if provided
    $mediaUrl = isset($inputData['mediaUrl']) ? $inputData['mediaUrl'] : '';
    $mediaType = isset($inputData['mediaType']) ? $inputData['mediaType'] : 'image';

    if (!empty($_FILES['mediaFile']['name'])) {
        $fileName = time() . '_' . basename($_FILES['mediaFile']['name']);
        $targetFilePath = $uploadDir . $fileName;
        
        if (move_uploaded_file($_FILES['mediaFile']['tmp_name'], $targetFilePath)) {
            // Build absolute URL for the uploaded file
            $protocol = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off') ? "https://" : "http://";
            $host = $_SERVER['HTTP_HOST'];
            $basePath = dirname($_SERVER['REQUEST_URI']);
            $mediaUrl = $protocol . $host . $basePath . '/uploads/' . $fileName;
            
            $fileMime = mime_content_type($targetFilePath);
            $mediaType = (strpos($fileMime, 'video') !== false) ? 'video' : 'image';
        }
    }

    // Default sample image if none provided
    if (empty($mediaUrl)) {
        $cat = isset($inputData['category']) ? $inputData['category'] : 'accident';
        $samples = [
            'accident' => 'https://images.unsplash.com/photo-1590556409324-aa1d726e5c3c?w=600&auto=format&fit=crop&q=80',
            'suspicious' => 'https://images.unsplash.com/photo-1509198397868-475647b2a1e5?w=600&auto=format&fit=crop&q=80',
            'fire' => 'https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?w=600&auto=format&fit=crop&q=80',
            'crime' => 'https://images.unsplash.com/photo-1589829545856-d10d557cf95f?w=600&auto=format&fit=crop&q=80',
            'disaster' => 'https://images.unsplash.com/photo-1527482797697-8795b05a13fe?w=600&auto=format&fit=crop&q=80',
            'medical' => 'https://images.unsplash.com/photo-1587745416684-47953f16f02f?w=600&auto=format&fit=crop&q=80'
        ];
        $mediaUrl = isset($samples[$cat]) ? $samples[$cat] : $samples['accident'];
    }

    $categoryLabels = [
        'accident' => 'Kecelakaan Lalu Lintas',
        'suspicious' => 'Aktivitas Mencurigakan',
        'fire' => 'Kebakaran',
        'crime' => 'Tindak Kriminalitas',
        'disaster' => 'Bencana Alam / Pohon',
        'medical' => 'Medis Kritis'
    ];

    $category = isset($inputData['category']) ? $inputData['category'] : 'accident';
    $newLat = isset($inputData['lat']) ? floatval($inputData['lat']) : 5.1802;
    $newLng = isset($inputData['lng']) ? floatval($inputData['lng']) : 97.1420;

    // Check for clustering with existing active incident within 150m and same category
    $clusteredIndex = -1;
    foreach ($incidents as $idx => $existing) {
        if ($existing['status'] !== 'resolved' && $existing['status'] !== 'rejected' && $existing['category'] === $category) {
            $dist = haversineMeters($newLat, $newLng, floatval($existing['lat']), floatval($existing['lng']));
            if ($dist <= 150) {
                $clusteredIndex = $idx;
                break;
            }
        }
    }

    if ($clusteredIndex !== -1) {
        // Merge into existing cluster!
        $target = &$incidents[$clusteredIndex];
        $target['witnessCount'] = isset($target['witnessCount']) ? ($target['witnessCount'] + 1) : 2;
        $target['isClustered'] = true;
        if (!isset($target['additionalWitnesses'])) {
            $target['additionalWitnesses'] = [];
        }
        $target['additionalWitnesses'][] = [
            'reporterName' => (isset($inputData['isAnonymous']) && filter_var($inputData['isAnonymous'], FILTER_VALIDATE_BOOLEAN)) ? 'Anonim (UU PDP)' : ($inputData['reporterName'] ?? 'Warga Siaga'),
            'mediaUrl' => $mediaUrl,
            'timestamp' => date('c'),
            'notes' => htmlspecialchars($inputData['description'] ?? '')
        ];
        $target['dispatcherNotes'] = "[DUPLIKASI TERDETEKSI] {$target['witnessCount']} saksi telah melaporkan kejadian ini di radius < 150m.";
        saveIncidents($dataFile, $incidents);

        http_response_code(200);
        echo json_encode([
            'success' => true,
            'clustered' => true,
            'message' => "Laporan berhasil digabungkan dengan insiden aktif #{$target['id']} di lokasi yang sama (< 150m).",
            'data' => $target
        ]);
        exit();
    }

    $newIncident = [
        'id' => $newId,
        'category' => $category,
        'categoryLabel' => isset($categoryLabels[$category]) ? $categoryLabels[$category] : 'Laporan Insiden',
        'title' => htmlspecialchars($inputData['title']),
        'description' => isset($inputData['description']) ? htmlspecialchars($inputData['description']) : '',
        'locationName' => isset($inputData['locationName']) ? htmlspecialchars($inputData['locationName']) : 'Titik Lokasi GPS',
        'lat' => $newLat,
        'lng' => $newLng,
        'timestamp' => date('c'),
        'createdTimestamp' => date('c'),
        'dispatchedAt' => null,
        'enRouteAt' => null,
        'onSceneAt' => null,
        'resolvedAt' => null,
        'witnessCount' => 1,
        'isClustered' => false,
        'additionalWitnesses' => [],
        'status' => $isSOS ? 'responding' : 'pending',
        'urgency' => isset($inputData['urgency']) ? $inputData['urgency'] : ($isSOS ? 'critical' : 'medium'),
        'isAnonymous' => isset($inputData['isAnonymous']) ? filter_var($inputData['isAnonymous'], FILTER_VALIDATE_BOOLEAN) : false,
        'reporterName' => (isset($inputData['isAnonymous']) && filter_var($inputData['isAnonymous'], FILTER_VALIDATE_BOOLEAN)) ? 'Anonim (Dirahasiakan)' : (isset($inputData['reporterName']) && !empty($inputData['reporterName']) ? htmlspecialchars($inputData['reporterName']) : 'Warga Siaga'),
        'reporterPhone' => (isset($inputData['isAnonymous']) && filter_var($inputData['isAnonymous'], FILTER_VALIDATE_BOOLEAN)) ? 'Dirahasiakan' : (isset($inputData['reporterPhone']) && !empty($inputData['reporterPhone']) ? htmlspecialchars($inputData['reporterPhone']) : '-'),
        'mediaUrl' => $mediaUrl,
        'mediaType' => $mediaType,
        'dispatcherNotes' => $isSOS ? 'PRIORITAS UTAMA: Sirene darurat aktif via Mobile App. Petugas menuju lokasi.' : 'Laporan baru diterima dari aplikasi mobile. Menunggu verifikasi petugas.'
    ];

    array_unshift($incidents, $newIncident);
    saveIncidents($dataFile, $incidents);

    http_response_code(201);
    echo json_encode([
        'success' => true,
        'message' => 'Laporan insiden berhasil dikirim ke Command Center.',
        'data' => $newIncident
    ]);
    exit();
}

// PUT: Update status or dispatcher notes
if ($method === 'PUT') {
    $rawBody = file_get_contents('php://input');
    $inputData = json_decode($rawBody, true) ?: [];

    if (empty($inputData['id']) || empty($inputData['status'])) {
        http_response_code(400);
        echo json_encode(['success' => false, 'message' => 'Incident ID and status are required']);
        exit();
    }

    $incidents = getIncidents($dataFile);
    $updated = false;

    foreach ($incidents as &$inc) {
        if ($inc['id'] === $inputData['id']) {
            $inc['status'] = $inputData['status'];
            if (isset($inputData['dispatcherNotes'])) {
                $inc['dispatcherNotes'] = htmlspecialchars($inputData['dispatcherNotes']);
            }
            if (isset($inputData['assignedUnit'])) {
                $inc['assignedUnit'] = htmlspecialchars($inputData['assignedUnit']);
            }
            if (isset($inputData['assignedOfficer'])) {
                $inc['assignedOfficer'] = htmlspecialchars($inputData['assignedOfficer']);
            }
            if (isset($inputData['officerStatus'])) {
                $inc['officerStatus'] = htmlspecialchars($inputData['officerStatus']);
            }
            if (isset($inputData['officerNotes'])) {
                $inc['officerNotes'] = htmlspecialchars($inputData['officerNotes']);
            }
            $updated = true;
            break;
        }
    }

    if ($updated) {
        saveIncidents($dataFile, $incidents);
        echo json_encode(['success' => true, 'message' => 'Status insiden berhasil diperbarui.']);
    } else {
        http_response_code(404);
        echo json_encode(['success' => false, 'message' => 'Incident not found']);
    }
    exit();
}
