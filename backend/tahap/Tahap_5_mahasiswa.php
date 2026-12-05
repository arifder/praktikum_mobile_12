<?php
declare(strict_types=1);
require_once __DIR__ . '/config.php';

// Khusus pengembangan lokal Flutter Web (port 3000 atau port localhost lainnya).
$origin = $_SERVER['HTTP_ORIGIN'] ?? '';
if (preg_match('#^https?://(localhost|127\.0\.0\.1)(:\d+)?$#', $origin)) {
    header('Access-Control-Allow-Origin: ' . $origin);
    header('Vary: Origin');
}
header('Access-Control-Allow-Methods: GET, POST, PUT, PATCH, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');
header('Content-Type: application/json; charset=utf-8');
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

function jawab(int $status, mixed $data = null): never {
    http_response_code($status);
    if ($status !== 204) {
        echo json_encode($data, JSON_UNESCAPED_UNICODE);
    }
    exit;
}

function bodyJson(): array {
    $raw = file_get_contents('php://input');
    try {
        $data = json_decode($raw, true, 512, JSON_THROW_ON_ERROR);
    } catch (JsonException $e) {
        jawab(400, ['error' => 'JSON tidak valid']);
    }
    if (!is_array($data) || ($data !== [] && array_is_list($data))) {
        jawab(400, ['error' => 'Body harus berupa objek JSON']);
    }
    return $data;
}

function validasi(array $data, bool $lengkap): array {
    $izin = ['nim', 'nama', 'prodi', 'fakultas', 'angkatan', 'foto_url'];
    $wajib = ['nim', 'nama', 'prodi', 'fakultas', 'angkatan'];

    foreach (array_keys($data) as $key) {
        if (!in_array($key, $izin, true)) {
            jawab(422, ['error' => 'Atribut tidak dikenal: ' . $key]);
        }
    }
    if ($lengkap) {
        foreach ($wajib as $key) {
            if (!array_key_exists($key, $data)) {
                jawab(422, ['error' => "Atribut {$key} wajib diisi"]);
            }
        }
        if (!array_key_exists('foto_url', $data)) {
            $data['foto_url'] = null;
        }
    }
    if (!$lengkap && !$data) {
        jawab(422, ['error' => 'Isi setidaknya satu atribut']);
    }

    if (array_key_exists('nim', $data)) {
        if (!is_string($data['nim'])) {
            jawab(422, ['error' => 'nim harus berupa teks']);
        }
        $nim = strtoupper(trim($data['nim']));
        if (!preg_match('/^[A-Z0-9.\-]{4,20}$/', $nim)) {
            jawab(422, ['error' => 'nim harus 4-20 karakter (huruf/angka/titik/strip)']);
        }
        $data['nim'] = $nim;
    }

    foreach (['nama' => 120, 'prodi' => 100, 'fakultas' => 100] as $key => $maks) {
        if (array_key_exists($key, $data)) {
            if (!is_string($data[$key]) || trim($data[$key]) === '') {
                jawab(422, ['error' => "{$key} harus berupa teks yang tidak kosong"]);
            }
            $data[$key] = trim($data[$key]);
            if (mb_strlen($data[$key]) > $maks) {
                jawab(422, ['error' => "{$key} terlalu panjang"]);
            }
        }
    }

    if (array_key_exists('angkatan', $data) && (!is_int($data['angkatan']) || $data['angkatan'] < 1990 || $data['angkatan'] > 2100)) {
        jawab(422, ['error' => 'angkatan harus bilangan bulat antara 1990 dan 2100']);
    }

    if (array_key_exists('foto_url', $data)) {
        $u = $data['foto_url'];
        if ($u === null || (is_string($u) && trim($u) === '')) {
            $data['foto_url'] = null;
        } else {
            if (!is_string($u)) {
                jawab(422, ['error' => 'foto_url harus berupa teks URL']);
            }
            $u = trim($u);
            $skema = strtolower((string) parse_url($u, PHP_URL_SCHEME));
            if (!filter_var($u, FILTER_VALIDATE_URL) || !in_array($skema, ['http', 'https'], true)) {
                jawab(422, ['error' => 'foto_url harus berupa URL http/https yang valid']);
            }
            if (mb_strlen($u) > 500) {
                jawab(422, ['error' => 'foto_url terlalu panjang']);
            }
            $data['foto_url'] = $u;
        }
    }

    return $data;
}

$method = $_SERVER['REQUEST_METHOD'];
$idRaw = $_GET['id'] ?? null;
if ($idRaw !== null && (!ctype_digit((string) $idRaw) || (int) $idRaw < 1)) {
    jawab(400, ['error' => 'id harus bilangan bulat positif']);
}
$id = $idRaw === null ? null : (int) $idRaw;
$kolom = 'id, nim, nama, prodi, fakultas, angkatan, foto_url';

try {
    $pdo = database();
    if ($method === 'GET') {
        if ($id === null) {
            $rows = $pdo->query("SELECT {$kolom} FROM mahasiswa ORDER BY id DESC")->fetchAll();
            jawab(200, $rows);
        }
        $stmt = $pdo->prepare("SELECT {$kolom} FROM mahasiswa WHERE id = ?");
        $stmt->execute([$id]);
        $row = $stmt->fetch();
        if (!$row) {
            jawab(404, ['error' => 'Mahasiswa tidak ditemukan']);
        }
        jawab(200, $row);
    }
    if ($method === 'POST') {
        if ($id !== null) {
            jawab(400, ['error' => 'POST tidak menggunakan id']);
        }
        $d = validasi(bodyJson(), true);
        $stmt = $pdo->prepare('INSERT INTO mahasiswa (nim, nama, prodi, fakultas, angkatan, foto_url) VALUES (?, ?, ?, ?, ?, ?)');
        $stmt->execute([$d['nim'], $d['nama'], $d['prodi'], $d['fakultas'], $d['angkatan'], $d['foto_url']]);
        jawab(201, ['id' => (int) $pdo->lastInsertId(), ...$d]);
    }
    if ($method === 'PUT') {
        if ($id === null) {
            jawab(400, ['error' => 'PUT membutuhkan id']);
        }
        $d = validasi(bodyJson(), true);
        $stmt = $pdo->prepare('UPDATE mahasiswa SET nim=?, nama=?, prodi=?, fakultas=?, angkatan=?, foto_url=? WHERE id=?');
        $stmt->execute([$d['nim'], $d['nama'], $d['prodi'], $d['fakultas'], $d['angkatan'], $d['foto_url'], $id]);
        $check = $pdo->prepare("SELECT {$kolom} FROM mahasiswa WHERE id=?");
        $check->execute([$id]);
        $row = $check->fetch();
        if (!$row) {
            jawab(404, ['error' => 'Mahasiswa tidak ditemukan']);
        }
        jawab(200, $row);
    }
    if ($method === 'PATCH') {
        if ($id === null) {
            jawab(400, ['error' => 'PATCH membutuhkan id']);
        }
        $d = validasi(bodyJson(), false);
        // Nama kolom hanya berasal dari daftar izin validasi.
        $set = implode(', ', array_map(fn($k) => "{$k} = ?", array_keys($d)));
        $stmt = $pdo->prepare("UPDATE mahasiswa SET {$set} WHERE id = ?");
        $stmt->execute([...array_values($d), $id]);
        $check = $pdo->prepare("SELECT {$kolom} FROM mahasiswa WHERE id=?");
        $check->execute([$id]);
        $row = $check->fetch();
        if (!$row) {
            jawab(404, ['error' => 'Mahasiswa tidak ditemukan']);
        }
        jawab(200, $row);
    }
    if ($method === 'DELETE') {
        if ($id === null) {
            jawab(400, ['error' => 'DELETE membutuhkan id']);
        }
        $stmt = $pdo->prepare('DELETE FROM mahasiswa WHERE id=?');
        $stmt->execute([$id]);
        if ($stmt->rowCount() === 0) {
            jawab(404, ['error' => 'Mahasiswa tidak ditemukan']);
        }
        jawab(204);
    }
    jawab(405, ['error' => 'Method tidak didukung']);
} catch (PDOException $e) {
    if (($e->errorInfo[1] ?? null) === 1062) {
        jawab(409, ['error' => 'NIM sudah digunakan']);
    }
    error_log($e->getMessage());
    jawab(500, ['error' => 'Gangguan database pada server']);
}
