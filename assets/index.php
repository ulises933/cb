<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

// Manejar preflight OPTIONS request
if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    http_response_code(200);
    exit();
}

class Conexion {
    static public function conectar() {
        try {
            $link = new PDO("mysql:host=localhost;dbname=tostada1_pericos", "tostada1_tostada1", "UqT(W9.K0qlw89");
            $link->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
            $link->exec("set names utf8");
            return $link;
        } catch (PDOException $e) {
            return false;
        }
    }
}

function respond($data, $code = 200) {
    http_response_code($code);
    echo json_encode($data);
    exit();
}

// Asegurar que exista la tabla historial_rutas (creaci車n idempotente)
function ensureHistorialRutasTable($pdo) {
    $sql = "CREATE TABLE IF NOT EXISTS historial_rutas (
        id INT AUTO_INCREMENT PRIMARY KEY,
        vendedor_id INT NOT NULL,
        tipo_ruta ENUM('VENDEDOR','APERTURADOR') DEFAULT 'VENDEDOR',
        zona_id INT NULL,
        cliente_id INT NULL,
        accion VARCHAR(50) NOT NULL,
        descripcion TEXT NULL,
        venta_id INT NULL,
        imagen_path TEXT NULL,
        latitud DECIMAL(10,8) NULL,
        longitud DECIMAL(11,8) NULL,
        fecha_evento TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci";

    $pdo->exec($sql);
}

// Obtener vehiculo asignado a un vendedor (usuario_id)
function getVehiculoIdByVendedor($pdo, $vendedorId) {
    try {
        error_log("🚗 [getVehiculoIdByVendedor] Buscando vehículo para vendedor_id: " . $vendedorId);
        $stmt = $pdo->prepare("SELECT id FROM vehiculos WHERE usuario_id = :uid AND estado = 'ACTIVO' ORDER BY id DESC LIMIT 1");
        $stmt->execute([':uid' => $vendedorId]);
        $row = $stmt->fetch(PDO::FETCH_ASSOC);
        $vehiculoId = $row ? (int)$row['id'] : null;
        error_log("🚗 [getVehiculoIdByVendedor] Resultado: " . ($vehiculoId ?? 'NULL'));
        return $vehiculoId;
    } catch (Throwable $e) {
        error_log("🚗 [getVehiculoIdByVendedor] ERROR: " . $e->getMessage());
        return null;
    }
}

// Guardar imagen base64 en disco (simple). Retorna ruta o null
function saveBase64Image($base64) {
    if (!$base64) return null;
    if (!preg_match('/^data:image\/(png|jpe?g);base64,/', $base64, $matches)) {
        return null;
    }
    $ext = $matches[1] === 'jpeg' ? 'jpg' : $matches[1];
    $data = substr($base64, strpos($base64, ',') + 1);
    $data = base64_decode($data);
    if ($data === false) return null;

    $filename = (uniqid('img_', true)) . '.' . $ext;
    $path = __DIR__ . '/' . $filename;
    file_put_contents($path, $data);
    return $filename; // ruta relativa en assets/
}

function saveMultipartImage($fileKey = 'imagen') {
    if (!isset($_FILES[$fileKey]) || $_FILES[$fileKey]['error'] !== UPLOAD_ERR_OK) {
        return null;
    }
    $tmp = $_FILES[$fileKey]['tmp_name'];
    $mime = mime_content_type($tmp);
    if (!in_array($mime, ['image/png', 'image/jpeg'])) {
        return null;
    }
    $ext = $mime === 'image/png' ? 'png' : 'jpg';
    $filename = uniqid('img_', true) . '.' . $ext;
    $dest = __DIR__ . '/' . $filename;
    if (!move_uploaded_file($tmp, $dest)) return null;
    return $filename;
}

// Leer JSON body si viene por POST
function getRequestData() {
    // Prioridad: JSON > form-data > x-www-form-urlencoded
    $contentType = $_SERVER['CONTENT_TYPE'] ?? '';
    if (stripos($contentType, 'application/json') !== false) {
        $raw = file_get_contents('php://input');
        if ($raw) {
            $data = json_decode($raw, true);
            if (is_array($data)) return $data;
        }
    }
    if (!empty($_POST)) return $_POST;
    // x-www-form-urlencoded
    parse_str(file_get_contents('php://input'), $parsed);
    return is_array($parsed) ? $parsed : [];
}

$pdo = Conexion::conectar();
if (!$pdo) {
    respond([
        'status' => 'error',
        'message' => 'Error al conectar con la base de datos',
        'timestamp' => date('Y-m-d H:i:s')
    ], 500);
}

// Crear tabla historial si hace falta
ensureHistorialRutasTable($pdo);

// Router por acci車n
$method = $_SERVER['REQUEST_METHOD'];
$action = $_GET['action'] ?? $_POST['action'] ?? null;

if ($method === 'GET' && !$action) {
    // ping por defecto
    respond([
        'status' => 'success',
        'message' => 'Conexi車n exitosa a la base de datos',
        'timestamp' => date('Y-m-d H:i:s')
    ]);
}

switch ($action) {
    case 'auth.login':
        try {
            if ($method !== 'POST') {
                respond(['status' => 'error', 'message' => 'M谷todo no permitido'], 405);
            }
            $body = getRequestData();
            $usuario = isset($body['usuario']) ? trim((string)$body['usuario']) : null;
            $email = isset($body['email']) ? trim((string)$body['email']) : null;
            $password = isset($body['password']) ? (string)$body['password'] : '';
            if (!$usuario && !$email) {
                respond(['status' => 'error', 'message' => 'usuario o email requerido'], 400);
            }

            // Usuario dummy para aperturador (solo para pruebas)
            if ($usuario === 'alanpruebas2' && $password === 'admindev') {
                respond([
                    'status' => 'success',
                    'data' => [
                        'id' => 'aperturador_test',
                        'nombre' => 'Alan Pruebas - Aperturador',
                        'usuario' => 'alanpruebas2',
                        'email' => 'alanpruebas2@test.com',
                        'rol_id' => 9,
                        'role' => 'aperturador',
                    ],
                ]);
            }

            // Si llegan ambos, priorizar usuario expl赤citamente
            if ($usuario) { $email = null; }
            $where = $email ? 'email = :val' : 'usuario = :val';
            $stmt = $pdo->prepare("SELECT id, nombre, usuario, email, rol_id, password, estado FROM usuarios WHERE $where LIMIT 1");
            $stmt->execute([':val' => $email ?: $usuario]);
            $user = $stmt->fetch(PDO::FETCH_ASSOC);
            if (!$user) {
                respond(['status' => 'error', 'message' => 'Usuario no encontrado'], 404);
            }
            if (isset($user['estado']) && (int)$user['estado'] === 0) {
                respond(['status' => 'error', 'message' => 'Usuario inactivo'], 403);
            }

            $hash = (string)($user['password'] ?? '');
            $valid = false;
            if ($hash !== '') {
                if (function_exists('password_verify')) {
                    $valid = @password_verify($password, $hash);
                }
                if (!$valid && function_exists('crypt')) {
                    $valid = @crypt($password, $hash) === $hash;
                }
                if (!$valid && preg_match('/^[a-f0-9]{32}$/i', $hash)) {
                    // md5 legado
                    $valid = md5($password) === strtolower($hash);
                }
                if (!$valid) {
                    // texto plano legado
                    $valid = hash_equals($hash, $password);
                }
            }
            if (!$valid) {
                respond(['status' => 'error', 'message' => 'Credenciales inv芍lidas'], 401);
            }

            $rolId = (int)($user['rol_id'] ?? 0);
            $role = ($rolId === 9) ? 'aperturador' : 'vendedor';

            respond([
                'status' => 'success',
                'data' => [
                    'id' => (string)$user['id'],
                    'nombre' => $user['nombre'],
                    'usuario' => $user['usuario'],
                    'email' => $user['email'],
                    'rol_id' => $rolId,
                    'role' => $role,
                ],
            ]);
        } catch (Throwable $e) {
            respond(['status' => 'error', 'message' => 'Error interno: '.$e->getMessage()], 500);
        }

    case 'ping':
        respond([
            'status' => 'success',
            'message' => 'pong',
            'timestamp' => date('Y-m-d H:i:s')
        ]);

    case 'zonas_asignadas':
        // Requiere vendedor_id
        $vendedorId = $_GET['vendedor_id'] ?? null;
        if (!$vendedorId) {
            respond(['status' => 'error', 'message' => 'vendedor_id requerido'], 400);
        }
        $stmt = $pdo->prepare("SELECT z.id, z.nombre, z.descripcion, z.color
                               FROM asignaciones_vendedores av
                               JOIN zonas z ON z.id = av.zona_id
                               WHERE av.vendedor_id = :vendedor AND (av.estado IS NULL OR av.estado IN ('ACTIVA','Activo'))");
        $stmt->execute([':vendedor' => $vendedorId]);
        $zonas = $stmt->fetchAll(PDO::FETCH_ASSOC);
        respond(['status' => 'success', 'data' => $zonas]);
        break;

    case 'route.clientes':
        // Clientes en zonas asignadas al vendedor. Si clientes.zona_id es NULL, enlazar por nombre de zona (c.zona) o por coincidencia de nombre de cliente con nombre de zona (legacy)
        $vendedorId = $_GET['vendedor_id'] ?? $_POST['vendedor_id'] ?? null;
        if (!$vendedorId) {
            respond(['status' => 'error', 'message' => 'vendedor_id requerido'], 400);
        }
        $sql = "SELECT DISTINCT
                  c.id,
                  c.nombre,
                  c.telefono,
                  c.direccion,
                  c.latitud,
                  c.longitud,
                  c.id AS zona_id,
                  (
                    SELECT av.municipio_id FROM asignaciones_vendedores av
                    JOIN municipios m ON m.id = av.municipio_id
                    WHERE av.vendedor_id = :vendedor
                      AND (av.estado IS NULL OR av.estado IN ('ACTIVA','Activo'))
                      AND (
                        c.municipio IS NOT NULL AND LOWER(TRIM(m.nombre)) = LOWER(TRIM(c.municipio))
                      )
                    LIMIT 1
                  ) AS municipio_id,
                  (
                    SELECT m.nombre FROM asignaciones_vendedores av
                    JOIN municipios m ON m.id = av.municipio_id
                    WHERE av.vendedor_id = :vendedor
                      AND (av.estado IS NULL OR av.estado IN ('ACTIVA','Activo'))
                      AND (
                        c.municipio IS NOT NULL AND LOWER(TRIM(m.nombre)) = LOWER(TRIM(c.municipio))
                      )
                    LIMIT 1
                  ) AS municipio
                FROM clientes c
                WHERE (c.estado IN ('ACTIVO','Activo','ACTIVA') OR c.estado = 1 OR c.estado IS NULL)
                  AND (
                    c.id IN (
                      SELECT av.zona_id FROM asignaciones_vendedores av
                      WHERE av.vendedor_id = :vendedor AND (av.estado IS NULL OR av.estado IN ('ACTIVA','Activo'))
                    )
                    OR EXISTS (
                      SELECT 1 FROM asignaciones_vendedores av
                      JOIN zonas z ON z.id = av.zona_id
                      WHERE av.vendedor_id = :vendedor AND (av.estado IS NULL OR av.estado IN ('ACTIVA','Activo'))
                        AND (
                          LOWER(TRIM(z.nombre)) = LOWER(TRIM(c.nombre))
                          OR (c.zona IS NOT NULL AND LOWER(TRIM(z.nombre)) = LOWER(TRIM(c.zona)))
                        )
                    )
                    OR c.id IN (
                      SELECT av.zona_id FROM asignaciones_vendedores av
                      WHERE av.vendedor_id = :vendedor AND (av.estado IS NULL OR av.estado IN ('ACTIVA','Activo'))
                    )
                    OR EXISTS (
                      SELECT 1 FROM asignaciones_vendedores av
                      JOIN municipios m ON m.id = av.municipio_id
                      WHERE av.vendedor_id = :vendedor AND (av.estado IS NULL OR av.estado IN ('ACTIVA','Activo'))
                        AND (c.municipio IS NOT NULL AND LOWER(TRIM(m.nombre)) = LOWER(TRIM(c.municipio)))
                    )
                  )
                ORDER BY c.nombre ASC";
        $stmt = $pdo->prepare($sql);
        $stmt->execute([':vendedor' => $vendedorId]);
        $clientes = $stmt->fetchAll(PDO::FETCH_ASSOC);
        if (isset($_GET['debug']) && $_GET['debug'] == '1') {
            // Traer zonas asignadas para depurar
            $zs = $pdo->prepare("SELECT z.id, z.nombre FROM asignaciones_vendedores av JOIN zonas z ON z.id = av.zona_id WHERE av.vendedor_id = :v AND (av.estado IS NULL OR av.estado = 'ACTIVA')");
            $zs->execute([':v' => $vendedorId]);
            $zonasAsignadas = $zs->fetchAll(PDO::FETCH_ASSOC);
            respond([
                'status' => 'success',
                'data' => $clientes,
                'debug' => [
                    'vendedor_id' => $vendedorId,
                    'zonas_asignadas' => $zonasAsignadas,
                    'sql' => $sql,
                    'total_clientes' => count($clientes),
                ],
            ]);
        }
        respond(['status' => 'success', 'data' => $clientes]);
        break;

    case 'route.hoy':
        // Ruta del día usando nueva estructura: rutas -> rutas_cliente -> rutas_vendedor
        $vendedorId = $_GET['vendedor_id'] ?? $_POST['vendedor_id'] ?? null;
        if (!$vendedorId) {
            respond(['status' => 'error', 'message' => 'vendedor_id requerido'], 400);
        }
        // Determinar día actual en español
        $dias = ['Domingo','Lunes','Martes','Miércoles','Jueves','Viernes','Sábado'];
        $diaIdx = (int)date('w');
        $diaHoy = $dias[$diaIdx];

        // Nueva consulta usando rutas -> rutas_cliente -> rutas_vendedor
        $sql = "SELECT c.id, c.nombre, c.telefono, c.direccion, c.latitud, c.longitud,
                       c.id AS zona_id,
                       rc.orden_visita,
                       rc.hora_estimada,
                       rc.observaciones,
                       rc.estatus_ruta,
                       r.id AS ruta_id
                FROM rutas r
                JOIN rutas_vendedor rv ON rv.id_ruta = r.id
                JOIN rutas_cliente rc ON rc.id_ruta = r.id
                JOIN clientes c ON c.id = rc.id_cliente
                WHERE rv.id_vendedor = :vendedor 
                  AND LOWER(TRIM(r.dia)) = LOWER(:dia)
                  AND r.estatus = 'Activo'
                  AND rc.estatus = 'Activo'
                ORDER BY rc.orden_visita ASC";
        $stmt = $pdo->prepare($sql);
        $stmt->execute([':vendedor' => $vendedorId, ':dia' => $diaHoy]);
        $hoy = $stmt->fetchAll(PDO::FETCH_ASSOC);

        if (isset($_GET['debug']) && $_GET['debug'] == '1') {
            respond(['status' => 'success', 'data' => $hoy, 'dia' => $diaHoy, 'debug' => [
                'sql' => $sql,
                'vendedor_id' => $vendedorId,
                'dia_calculado' => $diaHoy,
                'total_clientes' => count($hoy)
            ]]);
        }
        respond(['status' => 'success', 'data' => $hoy, 'dia' => $diaHoy]);
        break;

    case 'route.estado.guardar':
        // Persistir estado de visita para no perder progreso
        if ($method !== 'POST') {
            respond(['status' => 'error', 'message' => 'Método no permitido'], 405);
        }
        $body = getRequestData();
        $vendedorId = $body['vendedor_id'] ?? null;
        $clienteId = $body['cliente_id'] ?? null;
        $estado = strtoupper($body['estado'] ?? 'PENDIENTE');
        $nota = $body['observaciones'] ?? null;
        if (!$vendedorId || !$clienteId) {
            respond(['status' => 'error', 'message' => 'vendedor_id y cliente_id requeridos'], 400);
        }
        
        // 1) Actualizar estado en rutas_cliente (persistencia real)
        $estadoRuta = 'Activo'; // Por defecto
        switch ($estado) {
            case 'EN_CURSO':
                $estadoRuta = 'En Progreso';
                break;
            case 'COMPLETADA':
                $estadoRuta = 'Completado';
                break;
            case 'CANCELADA':
                $estadoRuta = 'Cancelado';
                break;
            case 'CERRADA':
                $estadoRuta = 'Cerrado';
                break;
        }
        
        $updateStmt = $pdo->prepare("UPDATE rutas_cliente rc
                                     JOIN rutas_vendedor rv ON rv.id_ruta = rc.id_ruta
                                     SET rc.estatus_ruta = :estado, rc.observaciones = :obs 
                                     WHERE rc.id_cliente = :cliente 
                                       AND rv.id_vendedor = :vendedor");
        $updateStmt->execute([
            ':estado' => $estadoRuta,
            ':obs' => $nota,
            ':cliente' => $clienteId,
            ':vendedor' => $vendedorId,
        ]);
        
        // 2) Guardar en historial_rutas como evento de estado
        $stmt = $pdo->prepare("INSERT INTO historial_rutas (vendedor_id, tipo_ruta, cliente_id, accion, descripcion)
                               VALUES (:v, 'VENDEDOR', :c, :accion, :desc)");
        $stmt->execute([
            ':v' => $vendedorId,
            ':c' => $clienteId,
            ':accion' => 'ESTADO_' . $estado,
            ':desc' => $nota,
        ]);
        $rowsUpdated = $updateStmt->rowCount();
        
        // Debug: verificar qué rutas tiene el vendedor
        $debugStmt = $pdo->prepare("SELECT rc.id, rc.id_ruta, rc.id_cliente, rc.estatus_ruta, r.dia 
                                    FROM rutas_cliente rc 
                                    JOIN rutas_vendedor rv ON rv.id_ruta = rc.id_ruta 
                                    JOIN rutas r ON r.id = rc.id_ruta
                                    WHERE rv.id_vendedor = :vendedor AND rc.id_cliente = :cliente");
        $debugStmt->execute([':vendedor' => $vendedorId, ':cliente' => $clienteId]);
        $debugInfo = $debugStmt->fetchAll(PDO::FETCH_ASSOC);
        
        respond(['status' => 'success', 'updated_rows' => $rowsUpdated, 'debug' => [
            'vendedor_id' => $vendedorId,
            'cliente_id' => $clienteId,
            'estado_original' => $estado,
            'estado_mapeado' => $estadoRuta,
            'nota' => $nota,
            'rutas_encontradas' => $debugInfo
        ]]);
        break;

    case 'productos.listar':
        // Productos disponibles segun carga del vehiculo del vendedor para el dia actual
        $vendedorId = $_GET['vendedor_id'] ?? $_POST['vendedor_id'] ?? null;
        error_log("🔍 [PRODUCTOS.LISTAR] vendedor_id recibido: " . $vendedorId);
        
        if (!$vendedorId) {
            respond(['status' => 'error', 'message' => 'vendedor_id requerido'], 400);
        }

        $vehiculoId = getVehiculoIdByVendedor($pdo, (int)$vendedorId);
        error_log("🔍 [PRODUCTOS.LISTAR] vehiculo_id obtenido: " . ($vehiculoId ?? 'NULL'));
        
        if (!$vehiculoId) {
            respond(['status' => 'success', 'data' => [], 'debug' => 'No se encontró vehículo para vendedor '.$vendedorId]);
        }

        // Primero verificar qué hay en cargas_vehiculos para este vehículo
        $debugSql = "SELECT cv.id, cv.id_vehiculo, cv.cantidad_disponible, 
                            DATE(cv.fecha_carga) as fecha_carga, CURDATE() as hoy,
                            l.id_producto, p.descripcion
                     FROM cargas_vehiculos cv
                     JOIN lotes l ON l.id = cv.id_lote
                     JOIN productos p ON p.id = l.id_producto
                     WHERE cv.id_vehiculo = :vehiculo";
        $debugStmt = $pdo->prepare($debugSql);
        $debugStmt->execute([':vehiculo' => $vehiculoId]);
        $debugRows = $debugStmt->fetchAll(PDO::FETCH_ASSOC);
        error_log("🔍 [PRODUCTOS.LISTAR] DEBUG - Todas las cargas del vehículo $vehiculoId: " . json_encode($debugRows));
        
        // Filtrar solo la carga de HOY
        $sql = "SELECT 
                    p.id AS id,
                    p.descripcion AS nombre,
                    p.precio_venta,
                    SUM(cv.cantidad_disponible) AS disponible
                FROM cargas_vehiculos cv
                JOIN lotes l ON l.id = cv.id_lote
                JOIN productos p ON p.id = l.id_producto
                WHERE cv.id_vehiculo = :vehiculo
                  AND DATE(cv.fecha_carga) = CURDATE()
                  AND cv.cantidad_disponible > 0
                GROUP BY p.id, p.descripcion, p.precio_venta
                ORDER BY p.descripcion ASC";
        $stmt = $pdo->prepare($sql);
        $stmt->execute([':vehiculo' => $vehiculoId]);
        $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
        error_log("🔍 [PRODUCTOS.LISTAR] Productos encontrados: " . count($rows));
        error_log("🔍 [PRODUCTOS.LISTAR] Resultados: " . json_encode($rows));
        
        respond(['status' => 'success', 'data' => $rows, 'vehiculo_id' => $vehiculoId, 'vendedor_id' => $vendedorId, 'total_productos' => count($rows)]);
        break;

    case 'productos.todos':
        // Lista completa de productos sin filtrar por carga de vehículo
        $rows = $pdo->query("SELECT id, descripcion AS nombre, precio_venta FROM productos ORDER BY descripcion ASC")
                    ->fetchAll(PDO::FETCH_ASSOC);
        respond(['status' => 'success', 'data' => $rows]);
        break;

    case 'lotes.disponibles':
        // Obtener lotes activos
        // Si se pasa vendedor_id, filtrar solo lotes en carga del vehículo del día
        $vendedorId = $_GET['vendedor_id'] ?? null;
        
        if ($vendedorId) {
            // Filtrar por carga de vehículo del vendedor en el día actual
            $vehiculoId = getVehiculoIdByVendedor($pdo, (int)$vendedorId);
            if (!$vehiculoId) {
                respond(['status' => 'success', 'data' => []]);
            }
            
            $sql = "SELECT DISTINCT l.id, l.id_producto, l.numero_lote, l.fecha_caducidad,
                           p.descripcion AS producto_nombre
                    FROM cargas_vehiculos cv
                    JOIN lotes l ON l.id = cv.id_lote
                    JOIN productos p ON p.id = l.id_producto
                    WHERE cv.id_vehiculo = :vehiculo
                      AND DATE(cv.fecha_carga) = CURDATE()
                      AND cv.cantidad_disponible > 0
                      AND l.estado = 'ACTIVO'
                    ORDER BY l.fecha_caducidad ASC, p.descripcion ASC";
            $stmt = $pdo->prepare($sql);
            $stmt->execute([':vehiculo' => $vehiculoId]);
            $lotes = $stmt->fetchAll(PDO::FETCH_ASSOC);
        } else {
            // Sin filtro, devolver todos los lotes activos (para registro de stock)
            $sql = "SELECT l.id, l.id_producto, l.numero_lote, l.fecha_caducidad,
                           p.descripcion AS producto_nombre
                    FROM lotes l
                    JOIN productos p ON p.id = l.id_producto
                    WHERE l.estado = 'ACTIVO' 
                    ORDER BY l.fecha_caducidad ASC, p.descripcion ASC";
            $lotes = $pdo->query($sql)->fetchAll(PDO::FETCH_ASSOC);
        }
        
        respond(['status' => 'success', 'data' => $lotes]);

    case 'ventas.crear':
        if ($method !== 'POST') {
            respond(['status' => 'error', 'message' => 'M谷todo no permitido'], 405);
        }
        $body = getRequestData();
        $vendedorId = $body['vendedor_id'] ?? null;
        $clienteId = $body['cliente_id'] ?? null;
        $metodo = $body['metodo_pago'] ?? 'Efectivo';
        $items = $body['items'] ?? [];
        if (!$vendedorId || !$clienteId || !is_array($items) || count($items) === 0) {
            respond(['status' => 'error', 'message' => 'Par芍metros inv芍lidos (vendedor_id, cliente_id, items)'], 400);
        }

        // Validar contra cargas de HOY y descontar del disponible
        $vehiculoId = getVehiculoIdByVendedor($pdo, (int)$vendedorId);
        if (!$vehiculoId) {
            respond(['status' => 'error', 'message' => 'Vendedor sin vehiculo asignado'], 400);
        }

        try {
            $pdo->beginTransaction();
            // Para cada item, verificar disponible sumando por producto
            foreach ($items as $it) {
                $pid = (int)($it['product_id'] ?? 0);
                $qty = (int)($it['quantity'] ?? 0);
                if ($pid <= 0 || $qty <= 0) { continue; }

                // Obtener disponible total por producto en cargas de HOY
                $q = $pdo->prepare("SELECT 
                                        SUM(cv.cantidad_disponible) AS disponible
                                     FROM cargas_vehiculos cv
                                     JOIN lotes l ON l.id = cv.id_lote
                                     WHERE cv.id_vehiculo = :vehiculo
                                       AND l.id_producto = :prod
                                       AND DATE(cv.fecha_carga) = CURDATE()
                                       AND cv.cantidad_disponible > 0
                                     FOR UPDATE");
                $q->execute([':vehiculo' => $vehiculoId, ':prod' => $pid]);
                $row = $q->fetch(PDO::FETCH_ASSOC);
                $disp = (int)($row['disponible'] ?? 0);
                if ($disp < $qty) {
                    $pdo->rollBack();
                    respond(['status' => 'error', 'message' => 'Sin stock en vehiculo para producto '.$pid.' (disp: '.$disp.', req: '.$qty.')'], 409);
                }

                // Descontar del disponible siguiendo orden por fecha_carga/id
                $rem = $qty;
                $sel = $pdo->prepare("SELECT cv.id, cv.cantidad_disponible
                                      FROM cargas_vehiculos cv
                                      JOIN lotes l ON l.id = cv.id_lote
                                      WHERE cv.id_vehiculo = :vehiculo
                                        AND l.id_producto = :prod
                                        AND DATE(cv.fecha_carga) = CURDATE()
                                        AND cv.cantidad_disponible > 0
                                      ORDER BY cv.fecha_carga ASC, cv.id ASC
                                      FOR UPDATE");
                $sel->execute([':vehiculo' => $vehiculoId, ':prod' => $pid]);
                while ($rem > 0 && ($r = $sel->fetch(PDO::FETCH_ASSOC))) {
                    $cvId = (int)$r['id'];
                    $have = (int)$r['cantidad_disponible'];
                    $use = min($have, $rem);
                    if ($use > 0) {
                        $upd = $pdo->prepare("UPDATE cargas_vehiculos 
                                              SET cantidad_vendida = cantidad_vendida + :use,
                                                  cantidad_disponible = cantidad_disponible - :use
                                              WHERE id = :id");
                        $upd->execute([':use' => $use, ':id' => $cvId]);
                        $rem -= $use;
                    }
                }
                if ($rem > 0) {
                    $pdo->rollBack();
                    respond(['status' => 'error', 'message' => 'No se pudo descontar toda la cantidad del producto '.$pid], 409);
                }
            }

        // Calcular totales y armar JSON de productos (formato legacy)
        $total = 0.0;
        $productosLegacy = [];
        foreach ($items as $it) {
            $pid = (int)($it['product_id'] ?? 0);
            $qty = (int)($it['quantity'] ?? 0);
            $price = (float)($it['price'] ?? 0);
            if ($pid <= 0 || $qty <= 0 || $price < 0) continue;
            $desc = null;
            try {
                $p = $pdo->prepare('SELECT descripcion FROM productos WHERE id = :id LIMIT 1');
                $p->execute([':id' => $pid]);
                $row = $p->fetch(PDO::FETCH_ASSOC);
                $desc = $row ? $row['descripcion'] : ('Producto '.$pid);
            } catch (Throwable $e) {}
            $lineTotal = $qty * $price;
            $total += $lineTotal;
            $productosLegacy[] = [
                'id' => (string)$pid,
                'descripcion' => $desc,
                'cantidad' => (string)$qty,
                'precio' => (string)$price,
                'total' => (string)$lineTotal,
            ];
        }
        if ($total <= 0 || count($productosLegacy) === 0) {
            respond(['status' => 'error', 'message' => 'Items de venta inv芍lidos'], 400);
        }

        // Generar c車digo secuencial
        $maxStmt = $pdo->query('SELECT MAX(codigo) AS max_codigo FROM ventas');
        $maxRow = $maxStmt ? $maxStmt->fetch(PDO::FETCH_ASSOC) : null;
        $nextCode = (int)($maxRow['max_codigo'] ?? 10000) + 1;

        $jsonProductos = json_encode($productosLegacy, JSON_UNESCAPED_UNICODE);

        $stmt = $pdo->prepare("INSERT INTO ventas (codigo, id_cliente, id_vendedor, productos, impuesto, neto, total, metodo_pago, tipo)
                               VALUES (:codigo, :id_cliente, :id_vendedor, :productos, :impuesto, :neto, :total, :metodo, :tipo)");
        $stmt->execute([
            ':codigo' => $nextCode,
            ':id_cliente' => $clienteId,
            ':id_vendedor' => $vendedorId,
            ':productos' => $jsonProductos,
            ':impuesto' => 0,
            ':neto' => $total,
            ':total' => $total,
            ':metodo' => $metodo,
            ':tipo' => 'app',
        ]);
        $pdo->commit();
        respond(['status' => 'success', 'venta_id' => $pdo->lastInsertId(), 'codigo' => $nextCode, 'total' => $total]);
        } catch (Throwable $e) {
            if ($pdo->inTransaction()) { $pdo->rollBack(); }
            respond(['status' => 'error', 'message' => 'Error al crear la venta', 'detail' => $e->getMessage()], 500);
        }

    case 'pedidos.crear':
        if ($method !== 'POST') {
            respond(['status' => 'error', 'message' => 'Método no permitido'], 405);
        }
        $body = getRequestData();
        $vendedorId = $body['vendedor_id'] ?? null;
        $zonaId = $body['zona_id'] ?? null;
        $clienteId = $body['cliente_id'] ?? null;
        $fechaPedido = $body['fecha_pedido'] ?? date('Y-m-d');
        $fechaEntrega = $body['fecha_entrega'] ?? date('Y-m-d');
        $descuento = (float)($body['descuento'] ?? 0);
        $descuentoPct = (float)($body['descuento_porcentaje'] ?? 0);
        $comentarios = $body['notas'] ?? ($body['comentarios'] ?? null);
        $items = $body['items'] ?? [];
        if (!$vendedorId || !$zonaId || !$clienteId || !is_array($items) || count($items) === 0) {
            respond(['status' => 'error', 'message' => 'Parámetros inválidos (vendedor_id, zona_id, cliente_id, items)'], 400);
        }

        try {
            $pdo->beginTransaction();
            $cantidadTotal = 0;
            $pedidoIds = [];
            $stmt = $pdo->prepare("INSERT INTO pedidos (vendedor_id, zona_id, producto_id, lote_id, cantidad, fecha_pedido, fecha_entrega, descuento, descuento_porcentaje, observaciones, estado, admin_id, comentarios_admin, fecha_creacion)
                                   VALUES (:vendedor_id, :zona_id, :producto_id, NULL, :cantidad, :fecha_pedido, :fecha_entrega, :descuento, :descuento_pct, :observaciones, 'PENDIENTE', NULL, :comentarios_admin, NOW())");
            foreach ($items as $it) {
                $pid = (int)($it['product_id'] ?? 0);
                $qty = (int)($it['quantity'] ?? 0);
                if ($pid <= 0 || $qty <= 0) continue;
                $stmt->execute([
                    ':vendedor_id' => $vendedorId,
                    ':zona_id' => $zonaId,
                    ':producto_id' => $pid,
                    ':cantidad' => $qty,
                    ':fecha_pedido' => $fechaPedido,
                    ':fecha_entrega' => $fechaEntrega,
                    ':descuento' => $descuento,
                    ':descuento_pct' => $descuentoPct,
                    ':observaciones' => $comentarios,
                    ':comentarios_admin' => $comentarios,
                ]);
                $pedidoIds[] = $pdo->lastInsertId();
                $cantidadTotal += $qty;
            }
            $pdo->commit();
            if (count($pedidoIds) === 0) {
                respond(['status' => 'error', 'message' => 'Items de pedido inválidos'], 400);
            }
            respond(['status' => 'success', 'pedido_id' => $pedidoIds[0], 'pedido_ids' => $pedidoIds, 'cantidad' => $cantidadTotal, 'fecha_entrega' => $fechaEntrega, 'notas' => $comentarios]);
        } catch (Throwable $e) {
            if ($pdo->inTransaction()) { $pdo->rollBack(); }
            respond(['status' => 'error', 'message' => 'No se pudo crear el pedido: '.$e->getMessage()], 500);
        }

    case 'historial.guardar':
        $body = getRequestData();
        $vendedorId = $body['vendedor_id'] ?? null;
        if (!$vendedorId) {
            respond(['status' => 'error', 'message' => 'vendedor_id requerido'], 400);
        }
        $tipoRuta = strtoupper($body['tipo_ruta'] ?? 'VENDEDOR');
        if (!in_array($tipoRuta, ['VENDEDOR','APERTURADOR'])) $tipoRuta = 'VENDEDOR';
        $zonaId = $body['zona_id'] ?? null;
        $clienteId = $body['cliente_id'] ?? null;
        $accion = $body['accion'] ?? 'EVENTO';
        $descripcion = $body['descripcion'] ?? null;
        $ventaId = $body['venta_id'] ?? null;
        $lat = $body['latitud'] ?? null;
        $lng = $body['longitud'] ?? null;
        
        // Primero verificar si ya viene una URL de imagen
        $imgPath = $body['imagen_path'] ?? null;
        
        // Si no hay URL, intentar procesar imagen base64
        if (!$imgPath) {
            $img64 = $body['imagen_base64'] ?? null;
            $imgPath = saveBase64Image($img64);
            if (!$imgPath) {
                // Intentar multipart
                $imgPath = saveMultipartImage('imagen');
            }
        }

        $stmt = $pdo->prepare("INSERT INTO historial_rutas (vendedor_id, ruta_id, tipo_ruta, vehiculo_id, cliente_id, accion, descripcion, venta_id, imagen_path, latitud, longitud, observaciones, auxiliar)
                               VALUES (:vendedor_id, :ruta_id, :tipo_ruta, :vehiculo_id, :cliente_id, :accion, :descripcion, :venta_id, :imagen_path, :latitud, :longitud, :observaciones, :auxiliar)");
        $rutaId = $body['ruta_id'] ?? null;
        $vehiculoId = $body['vehiculo_id'] ?? null;
        $observaciones = $body['observaciones'] ?? null;
        $auxiliar = $body['auxiliar'] ?? null;
        
        $stmt->execute([
            ':vendedor_id' => $vendedorId,
            ':ruta_id' => $rutaId,
            ':tipo_ruta' => $tipoRuta,
            ':vehiculo_id' => $vehiculoId,
            ':cliente_id' => $clienteId,
            ':accion' => $accion,
            ':descripcion' => $descripcion,
            ':venta_id' => $ventaId,
            ':imagen_path' => $imgPath,
            ':latitud' => $lat,
            ':longitud' => $lng,
            ':observaciones' => $observaciones,
            ':auxiliar' => $auxiliar,
        ]);
        respond(['status' => 'success', 'id' => $pdo->lastInsertId(), 'imagen' => $imgPath]);
        break;

    case 'historial.listar':
        $vendedorId = $_GET['vendedor_id'] ?? null;
        if (!$vendedorId) {
            respond(['status' => 'error', 'message' => 'vendedor_id requerido'], 400);
        }
        $stmt = $pdo->prepare("SELECT * FROM historial_rutas WHERE vendedor_id = :v ORDER BY fecha_evento DESC LIMIT 200");
        $stmt->execute([':v' => $vendedorId]);
        $items = $stmt->fetchAll(PDO::FETCH_ASSOC);
        respond(['status' => 'success', 'data' => $items]);
        break;

    case 'devoluciones.crear':
        // Crear devolución formal en tabla devoluciones
        if ($method !== 'POST') {
            respond(['status' => 'error', 'message' => 'Método no permitido'], 405);
        }
        $body = getRequestData();
        $vendedorId = $body['vendedor_id'] ?? null;
        $loteId = $body['lote_id'] ?? null;
        $cantidad = (int)($body['cantidad'] ?? 0);
        $motivo = $body['motivo'] ?? 'Devolución desde app móvil';
        if (!$vendedorId || !$loteId || $cantidad <= 0) {
            respond(['status' => 'error', 'message' => 'vendedor_id, lote_id y cantidad requeridos'], 400);
        }

        $stmt = $pdo->prepare("INSERT INTO devoluciones (id_lote, id_vendedor, cantidad_devuelta, motivo_devolucion, estado)
                               VALUES (:lote, :vendedor, :cantidad, :motivo, 'PENDIENTE')");
        $stmt->execute([
            ':lote' => $loteId,
            ':vendedor' => $vendedorId,
            ':cantidad' => $cantidad,
            ':motivo' => $motivo,
        ]);
        respond(['status' => 'success', 'devolucion_id' => $pdo->lastInsertId()]);

    case 'cambios.crear':
        // Registrar CAMBIO: descuenta de la carga del vehículo (disponible) y genera folio en tabla devoluciones
        if ($method !== 'POST') {
            respond(['status' => 'error', 'message' => 'Método no permitido'], 405);
        }
        $body = getRequestData();
        $vendedorId = $body['vendedor_id'] ?? null;
        $loteId = $body['lote_id'] ?? null;
        $cantidad = (int)($body['cantidad'] ?? 0);
        $motivo = $body['motivo'] ?? 'Cambio desde app móvil';
        if (!$vendedorId || !$loteId || $cantidad <= 0) {
            respond(['status' => 'error', 'message' => 'vendedor_id, lote_id y cantidad requeridos'], 400);
        }

        $vehiculoId = getVehiculoIdByVendedor($pdo, (int)$vendedorId);
        if (!$vehiculoId) {
            respond(['status' => 'error', 'message' => 'Vendedor sin vehículo asignado'], 400);
        }

        try {
            $pdo->beginTransaction();

            // Verificar disponible por lote para HOY
            $q = $pdo->prepare("SELECT SUM(cv.cantidad_disponible) AS disp
                                FROM cargas_vehiculos cv
                                WHERE cv.id_vehiculo = :vehiculo
                                  AND cv.id_lote = :lote
                                  AND DATE(cv.fecha_carga) = CURDATE()");
            $q->execute([':vehiculo' => $vehiculoId, ':lote' => $loteId]);
            $row = $q->fetch(PDO::FETCH_ASSOC);
            $disp = (int)($row['disp'] ?? 0);
            if ($disp < $cantidad) {
                $pdo->rollBack();
                respond(['status' => 'error', 'message' => 'No hay disponible en la carga para realizar el cambio', 'disponible' => $disp], 409);
            }

            // Descontar del disponible del(los) registro(s) de carga de este lote
            $rem = $cantidad;
            $sel = $pdo->prepare("SELECT id, cantidad_disponible
                                  FROM cargas_vehiculos
                                  WHERE id_vehiculo = :vehiculo
                                    AND id_lote = :lote
                                    AND DATE(fecha_carga) = CURDATE()
                                    AND cantidad_disponible > 0
                                  ORDER BY fecha_carga ASC, id ASC
                                  FOR UPDATE");
            $sel->execute([':vehiculo' => $vehiculoId, ':lote' => $loteId]);
            while ($rem > 0 && ($r = $sel->fetch(PDO::FETCH_ASSOC))) {
                $cvId = (int)$r['id'];
                $have = (int)$r['cantidad_disponible'];
                $use = min($have, $rem);
                if ($use > 0) {
                    $upd = $pdo->prepare("UPDATE cargas_vehiculos
                                           SET cantidad_disponible = cantidad_disponible - :use
                                           WHERE id = :id");
                    $upd->execute([':use' => $use, ':id' => $cvId]);
                    $rem -= $use;
                }
            }
            if ($rem > 0) {
                $pdo->rollBack();
                respond(['status' => 'error', 'message' => 'No se pudo descontar el total para el cambio'], 409);
            }

            // Generar folio aprovechando tabla devoluciones (marca motivo con prefijo CAMBIO)
            $stmt = $pdo->prepare("INSERT INTO devoluciones (id_lote, id_vendedor, cantidad_devuelta, motivo_devolucion, estado)
                                   VALUES (:lote, :vendedor, :cantidad, :motivo, 'PENDIENTE')");
            $stmt->execute([
                ':lote' => $loteId,
                ':vendedor' => $vendedorId,
                ':cantidad' => $cantidad,
                ':motivo' => 'CAMBIO: ' . $motivo,
            ]);
            $idCambio = $pdo->lastInsertId();

            $pdo->commit();
            respond(['status' => 'success', 'cambio_id' => $idCambio]);
        } catch (Throwable $e) {
            if ($pdo->inTransaction()) { $pdo->rollBack(); }
            respond(['status' => 'error', 'message' => 'No se pudo registrar el cambio', 'detail' => $e->getMessage()], 500);
        }

    case 'stock.guardar':
        // Registrar stock del cliente en tabla stock_cliente
        if ($method !== 'POST') {
            respond(['status' => 'error', 'message' => 'Método no permitido'], 405);
        }
        $body = getRequestData();
        $vendedorId = $body['vendedor_id'] ?? null;
        $clienteId = $body['cliente_id'] ?? null;
        $numeroLote = $body['numero_lote'] ?? null;
        $cantidad = (int)($body['cantidad'] ?? 0);
        $observaciones = $body['observaciones'] ?? '';
        $aux = $body['aux'] ?? '';
        $aux2 = $body['aux2'] ?? '';
        if (!$vendedorId || !$clienteId || !$numeroLote || $cantidad <= 0) {
            respond(['status' => 'error', 'message' => 'vendedor_id, cliente_id, numero_lote y cantidad requeridos'], 400);
        }

        // Buscar el lote_id desde el numero_lote
        $loteStmt = $pdo->prepare("SELECT id FROM lotes WHERE numero_lote = :numero AND estado = 'ACTIVO' LIMIT 1");
        $loteStmt->execute([':numero' => $numeroLote]);
        $loteRow = $loteStmt->fetch(PDO::FETCH_ASSOC);
        $loteId = $loteRow ? $loteRow['id'] : null;

        if (!$loteId) {
            respond(['status' => 'error', 'message' => 'Lote no encontrado: ' . $numeroLote], 404);
        }

        $stmt = $pdo->prepare("INSERT INTO stock_cliente (fecha, id_vendedor, id_lote, cantidad, id_cliente, observaciones, aux, axu2)
                               VALUES (CURDATE(), :vendedor, :lote, :cantidad, :cliente, :obs, :aux, :aux2)");
        $stmt->execute([
            ':vendedor' => $vendedorId,
            ':lote' => $loteId,
            ':cantidad' => $cantidad,
            ':cliente' => $clienteId,
            ':obs' => $observaciones,
            ':aux' => $aux,
            ':aux2' => $aux2,
        ]);
        respond(['status' => 'success', 'stock_id' => $pdo->lastInsertId(), 'lote_id' => $loteId, 'numero_lote' => $numeroLote]);

    case 'ventas.cancelar':
        // Guarda evento de cancelaci車n en historial con imagen opcional
        $body = getRequestData();
        $vendedorId = $body['vendedor_id'] ?? null;
        $ventaId = $body['venta_id'] ?? null;
        if (!$vendedorId || !$ventaId) {
            respond(['status' => 'error', 'message' => 'vendedor_id y venta_id requeridos'], 400);
        }
        $motivo = $body['motivo'] ?? 'cancelacion';
        $img64 = $body['imagen_base64'] ?? null;
        $imgPath = saveBase64Image($img64);
        if (!$imgPath) {
            $imgPath = saveMultipartImage('imagen');
        }
        $lat = $body['latitud'] ?? null;
        $lng = $body['longitud'] ?? null;

        // Registrar en historial
        $stmt = $pdo->prepare("INSERT INTO historial_rutas (vendedor_id, ruta_id, tipo_ruta, vehiculo_id, cliente_id, accion, descripcion, venta_id, imagen_path, latitud, longitud, observaciones, auxiliar)
                               VALUES (:vendedor_id, :ruta_id, 'VENDEDOR', :vehiculo_id, :cliente_id, 'VENTA_CANCELADA', :descripcion, :venta_id, :imagen_path, :latitud, :longitud, :observaciones, :auxiliar)");
        $stmt->execute([
            ':vendedor_id' => $vendedorId,
            ':ruta_id' => null,
            ':vehiculo_id' => null,
            ':cliente_id' => null,
            ':descripcion' => $motivo,
            ':venta_id' => $ventaId,
            ':imagen_path' => $imgPath,
            ':latitud' => $lat,
            ':longitud' => $lng,
            ':observaciones' => null,
            ':auxiliar' => null,
        ]);
        respond(['status' => 'success', 'message' => 'Cancelaci車n registrada', 'historial_id' => $pdo->lastInsertId(), 'imagen' => $imgPath]);

    case 'imagen.subir':
        // Endpoint específico para subir imágenes
        if ($method !== 'POST') {
            respond(['status' => 'error', 'message' => 'Método no permitido'], 405);
        }
        $body = getRequestData();
        $img64 = $body['imagen'] ?? null;
        
        if (!$img64) {
            respond(['status' => 'error', 'message' => 'imagen requerida'], 400);
        }
        
        $imgPath = saveBase64Image($img64);
        if (!$imgPath) {
            $imgPath = saveMultipartImage('imagen');
        }
        
        if (!$imgPath) {
            respond(['status' => 'error', 'message' => 'Error guardando imagen'], 500);
        }
        
        $fullUrl = 'https://tostadaslospericos.com.mx/api/' . $imgPath;
        respond(['status' => 'success', 'url' => $fullUrl, 'filename' => $imgPath]);
        break;

    default:
        respond(['status' => 'error', 'message' => 'Acci車n no reconocida'], 404);
}
// Cache buster: v2.0 - 2025-10-11 18:30
?>
