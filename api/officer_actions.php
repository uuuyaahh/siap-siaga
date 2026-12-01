<?php
header('Content-Type: application/json; charset=UTF-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With');

if (isset($_SERVER['REQUEST_METHOD']) && $_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

$dataFile = __DIR__ . '/data/incidents.json';
$uploadDir = __DIR__ . '/uploads/';

if (!file_exists($uploadDir)) {
    mkdir($uploadDir, 0777, true);
}

function getIncidentsData($dataFile) {
    if (!file_exists($dataFile)) return [];
    $raw = file_get_contents($dataFile);
    return json_decode($raw, true) ?: [];
}

function saveIncidentsData($dataFile, $data) {
    file_put_contents($dataFile, json_encode($data, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES));
}

$stations = [
    [
        'code' => 'POS-DK-01',
        'name' => 'Pos Damkar Sektor Kota (Banda Sakti)',
        'agency' => 'fire',
        'lat' => 5.1785,
        'lng' => 97.1440,
        'address' => 'Jl. Merdeka No. 10, Banda Sakti',
        'personnelCount' => 4,
        'availableVehicles' => ['Mobil Tangki 01', 'Rescue Van 01']
    ],
    [
        'code' => 'POS-DK-02',
        'name' => 'Pos Damkar Sektor Muara Satu',
        'agency' => 'fire',
        'lat' => 5.2350,
        'lng' => 97.0120,
        'address' => 'Jl. Medan-Banda Aceh Km. 260',
        'personnelCount' => 3,
        'availableVehicles' => ['Mobil Tangki 02']
    ],
    [
        'code' => 'POS-EMS-01',
        'name' => 'Markas Ambulans PMI Kota',
        'agency' => 'medical',
        'lat' => 5.1820,
        'lng' => 97.1405,
        'address' => 'Jl. Pase No. 4, Lhokseumawe',
        'personnelCount' => 3,
        'availableVehicles' => ['Ambulans Medis 01', 'Ambulans Jenazah 02']
    ],
    [
        'code' => 'POS-EMS-02',
        'name' => 'Posko IGD RSUD Cut Meutia',
        'agency' => 'medical',
        'lat' => 5.1550,
        'lng' => 97.1350,
        'address' => 'Jl. Banda Aceh-Medan Buket Rata',
        'personnelCount' => 5,
        'availableVehicles' => ['Ambulans Trauma Center 01']
    ],
    [
        'code' => 'POLSEK-01',
        'name' => 'Polsek Banda Sakti (Patroli Presisi)',
        'agency' => 'police',
        'lat' => 5.1810,
        'lng' => 97.1470,
        'address' => 'Jl. Samudera No. 12',
        'personnelCount' => 6,
        'availableVehicles' => ['Patroli Mobil Sabhara 01', 'Motor TRC 02']
    ],
    [
        'code' => 'POLSEK-02',
        'name' => 'Polsek Muara Satu (Patroli Presisi)',
        'agency' => 'police',
        'lat' => 5.2390,
        'lng' => 97.0150,
        'address' => 'Batuphat Barat, Muara Satu',
        'personnelCount' => 4,
        'availableVehicles' => ['Patroli Lantas 01']
    ],
    [
        'code' => 'POSKO-BPBD',
        'name' => 'Posko Induk TRC BPBD Kota',
        'agency' => 'disaster',
        'lat' => 5.1740,
        'lng' => 97.1490,
        'address' => 'Jl. T. Hamzah Bendahara',
        'personnelCount' => 5,
        'availableVehicles' => ['Truk Evakuasi 01', 'Perahu Karet SAR']
    ]
];

$method = $_SERVER['REQUEST_METHOD'] ?? 'GET';

// GET: Fetch stations or incidents for officers
if ($method === 'GET') {
    if (isset($_GET['action']) && $_GET['action'] === 'get_stations') {
        echo json_encode([
            'success' => true,
            'count' => count($stations),
            'data' => $stations
        ]);
        exit();
    }
    $incidents = getIncidentsData($dataFile);
    $unitType = isset($_GET['unitType']) ? strtolower(trim($_GET['unitType'])) : '';
    $officerId = isset($_GET['officerId']) ? trim($_GET['officerId']) : '';

    $results = [];
    foreach ($incidents as $inc) {
        // Match unit category or show all active/emergency tasks
        $incCategory = strtolower($inc['category'] ?? '');
        $assignedUnit = strtolower($inc['assignedUnit'] ?? '');

        $isMatch = true;
        if (!empty($unitType) && $unitType !== 'all') {
            // Mapping unit types:
            // 'medical' => category 'medical'
            // 'fire' => category 'fire'
            // 'police' => category 'crime', 'suspicious'
            // 'disaster' => category 'disaster', 'accident'
            $allowedCategories = [];
            if ($unitType === 'medical') $allowedCategories = ['medical', 'accident'];
            elseif ($unitType === 'fire') $allowedCategories = ['fire', 'disaster'];
            elseif ($unitType === 'police') $allowedCategories = ['crime', 'suspicious', 'accident'];
            elseif ($unitType === 'disaster') $allowedCategories = ['disaster', 'accident'];

            $isMatch = in_array($incCategory, $allowedCategories) || 
                       strpos($assignedUnit, $unitType) !== false ||
                       ($inc['urgency'] ?? '') === 'critical';
        }

        if ($isMatch) {
            $results[] = $inc;
        }
    }

    echo json_encode([
        'success' => true,
        'count' => count($results),
        'data' => $results
    ]);
    exit();
}

// POST: Actions by Dispatcher or Field Officer
if ($method === 'POST') {
    $inputData = !empty($_POST) ? $_POST : (json_decode(file_get_contents('php://input'), true) ?: []);
    $action = isset($inputData['action']) ? $inputData['action'] : 'update_status';

    // ACTION 0: OFFICER LOGIN AUTHENTICATION (Kode Pos, NIP/NRP, Password, Peran)
    if ($action === 'officer_login') {
        $unitCode = trim($inputData['unitCode'] ?? '');
        $officerId = trim($inputData['officerId'] ?? '');
        $password = trim($inputData['password'] ?? '');
        $tacticalRole = trim($inputData['tacticalRole'] ?? 'Komandan Regu');

        if (empty($unitCode) || empty($officerId) || empty($password)) {
            http_response_code(400);
            echo json_encode([
                'success' => false,
                'message' => 'Kode Pos Unit, NRP/NIP, dan Kata Sandi wajib diisi!'
            ]);
            exit();
        }

        // Find registered station
        $foundStation = null;
        foreach ($stations as $st) {
            if ($st['code'] === $unitCode) {
                $foundStation = $st;
                break;
            }
        }

        if (!$foundStation) {
            http_response_code(404);
            echo json_encode([
                'success' => false,
                'message' => "Kode Pos/Stasiun '{$unitCode}' tidak terdaftar di sistem komando!"
            ]);
            exit();
        }

        if (strlen($password) < 4) {
            http_response_code(401);
            echo json_encode([
                'success' => false,
                'message' => 'Kata sandi personel minimal 4 karakter.'
            ]);
            exit();
        }

        echo json_encode([
            'success' => true,
            'message' => "Autentikasi dinas berhasil. Selamat bertugas di {$foundStation['name']}!",
            'data' => [
                'officerId' => $officerId,
                'unitCode' => $foundStation['code'],
                'unitName' => $foundStation['name'],
                'agency' => $foundStation['agency'],
                'tacticalRole' => $tacticalRole,
                'lat' => $foundStation['lat'],
                'lng' => $foundStation['lng'],
                'loginTime' => date('c')
            ]
        ]);
        exit();
    }

    $incidentId = isset($inputData['incidentId']) ? $inputData['incidentId'] : (isset($inputData['id']) ? $inputData['id'] : '');

    if (empty($incidentId)) {
        http_response_code(400);
        echo json_encode(['success' => false, 'message' => 'Incident ID is required']);
        exit();
    }

    $incidents = getIncidentsData($dataFile);
    $targetIndex = -1;

    for ($i = 0; $i < count($incidents); $i++) {
        if ($incidents[$i]['id'] === $incidentId) {
            $targetIndex = $i;
            break;
        }
    }

    if ($targetIndex === -1) {
        http_response_code(404);
        echo json_encode(['success' => false, 'message' => "Incident with ID {$incidentId} not found"]);
        exit();
    }

    $inc = &$incidents[$targetIndex];

    // ACTION 1: DISPATCHER ASSIGNS UNIT
    if ($action === 'assign_unit') {
        $unitName = isset($inputData['unitName']) ? htmlspecialchars($inputData['unitName']) : 'Armada Reaksi Cepat';
        $officerName = isset($inputData['officerName']) ? htmlspecialchars($inputData['officerName']) : 'Petugas Siaga';
        
        $inc['status'] = 'responding';
        $inc['assignedUnit'] = $unitName;
        $inc['assignedOfficer'] = $officerName;
        $inc['officerStatus'] = 'dispatched';
        $inc['dispatchedAt'] = date('c');
        $inc['dispatcherNotes'] = "Unit {$unitName} ditugaskan oleh Dispatcher. Menunggu konfirmasi respon lapangan.";

        saveIncidentsData($dataFile, $incidents);
        echo json_encode([
            'success' => true,
            'message' => "Insiden berhasil ditugaskan ke {$unitName}.",
            'data' => $inc
        ]);
        exit();
    }

    // ACTION 2: OFFICER UPDATES STATUS (En Route / On Scene)
    if ($action === 'update_status') {
        $status = isset($inputData['status']) ? $inputData['status'] : 'responding';
        $officerStatus = isset($inputData['officerStatus']) ? $inputData['officerStatus'] : 'en_route';
        $officerNotes = isset($inputData['officerNotes']) ? htmlspecialchars($inputData['officerNotes']) : '';

        $inc['status'] = $status;
        $inc['officerStatus'] = $officerStatus;
        if (!empty($officerNotes)) {
            $inc['officerNotes'] = $officerNotes;
        }

        if ($officerStatus === 'en_route') {
            $inc['enRouteAt'] = date('c');
            $inc['dispatcherNotes'] = 'Petugas lapangan mengonfirmasi SEDANG MELUNCUR ke TKP.';
        } elseif ($officerStatus === 'on_scene') {
            $inc['onSceneAt'] = date('c');
            $inc['dispatcherNotes'] = 'Petugas lapangan telah TIBA DI TKP dan sedang melakukan tindakan mitigasi.';
        }

        saveIncidentsData($dataFile, $incidents);
        echo json_encode([
            'success' => true,
            'message' => "Status operasional berhasil diperbarui menjadi {$officerStatus}.",
            'data' => $inc
        ]);
        exit();
    }

    // ACTION 3: OFFICER RESOLVES INCIDENT WITH EVIDENCE
    if ($action === 'resolve_incident') {
        $officerNotes = isset($inputData['officerNotes']) ? htmlspecialchars($inputData['officerNotes']) : 'Penanganan darurat selesai tuntas di lokasi kejadian.';
        $resolutionMediaUrl = '';

        // Handle uploaded resolution photo
        if (!empty($_FILES['resolutionFile']['name'])) {
            $fileName = 'res_' . time() . '_' . basename($_FILES['resolutionFile']['name']);
            $targetFilePath = $uploadDir . $fileName;
            
            if (move_uploaded_file($_FILES['resolutionFile']['tmp_name'], $targetFilePath)) {
                $protocol = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off') ? "https://" : "http://";
                $host = $_SERVER['HTTP_HOST'];
                $basePath = dirname($_SERVER['REQUEST_URI']);
                $resolutionMediaUrl = $protocol . $host . $basePath . '/uploads/' . $fileName;
            }
        }

        $inc['status'] = 'resolved';
        $inc['officerStatus'] = 'resolved';
        $inc['officerNotes'] = $officerNotes;
        $inc['resolutionMediaUrl'] = $resolutionMediaUrl;
        $inc['resolvedAt'] = date('c');
        $inc['dispatcherNotes'] = 'Laporan telah SELESAI ditangani oleh Petugas Lapangan. Bukti penanganan tersimpan.';

        saveIncidentsData($dataFile, $incidents);
        echo json_encode([
            'success' => true,
            'message' => 'Laporan insiden berhasil diselesaikan. Bukti penanganan telah tersimpan di Command Center.',
            'data' => $inc
        ]);
        exit();
    }

    http_response_code(400);
    echo json_encode(['success' => false, 'message' => "Unknown action: {$action}"]);
    exit();
}
