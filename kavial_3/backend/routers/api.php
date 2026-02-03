<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS");
header("Access-Control-Max-Age: 3600");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

// Incluir configuración
include_once '../config/Database.php';

// Incluir solo modelos esenciales
include_once '../models/Usuario.php';
include_once '../models/Rol.php';
include_once '../models/Grupo.php';
include_once '../models/Mensaje.php';
include_once '../models/Reporte.php';
include_once '../models/ComentarioReporte.php';

// ✅ CORRECCIÓN DEFINITIVA: Apuntamos a la carpeta correcta 'controlers'
include_once '../controlers/UsuarioController.php';
include_once '../controlers/GrupoController.php';
include_once '../controlers/MensajeController.php';
include_once '../controlers/ReporteController.php';
include_once '../controlers/ComentarioReporteController.php';

// Obtener método y URL
$method = $_SERVER['REQUEST_METHOD'];
$request_uri = $_SERVER['REQUEST_URI'];

// Extraer path de la URL
$path = parse_url($request_uri, PHP_URL_PATH);
$path_segments = explode('/', $path);
$path_segments = array_values(array_filter($path_segments));

// Determinar recurso e ID
$resource = isset($path_segments[1]) ? $path_segments[1] : '';
$id = isset($path_segments[2]) ? $path_segments[2] : null;
$param3 = isset($path_segments[3]) ? $path_segments[3] : null;

// Conectar a la base de datos
$database = new Database();
$db = $database->getConnection();

if (!$db) {
    http_response_code(503);
    echo json_encode(array("mensaje" => "Error de conexión a la base de datos."));
    exit;
}

// Instanciar controladores
$usuarioController = new UsuarioController($db);
$grupoController = new GrupoController($db);
$mensajeController = new MensajeController($db);
$reporteController = new ReporteController($db);
$comentarioController = new ComentarioReporteController($db);

// Enrutamiento principal
switch ($resource) {
    case 'usuarios':
        $usuarioController->handleRequest($method, $id);
        break;
        
    case 'grupos':
        $grupoController->handleRequest($method, $id);
        break;
        
    case 'mensajes':
        if ($param3 === 'grupo' && $id) {
            $mensajeController->getPorGrupo($id);
        } else {
            $mensajeController->handleRequest($method, $id);
        }
        break;
        
    case 'reportes':
        if ($param3 === 'comentarios' && $id) {
            $comentarioController->getPorReporte($id);
        } else {
            $reporteController->handleRequest($method, $id);
        }
        break;
        
    case 'comentarios':
        $comentarioController->handleRequest($method, $id);
        break;
        
    case 'auth':
        if ($method == 'POST') {
            $data = json_decode(file_get_contents("php://input"));
            $usuarioController->login($data);
        }
        break;
        
    case 'test':
        if ($method == 'GET') {
            testConexion($db);
        }
        break;
        
    default:
        http_response_code(404);
        echo json_encode(array("mensaje" => "Endpoint no encontrado."));
        break;
}

// Función de prueba de conexión
function testConexion($db) {
    try {
        $usuario = new Usuario($db);
        $stmt = $usuario->leer();
        $num_usuarios = $stmt->rowCount();
        
        $grupo = new Grupo($db);
        $stmt_grupos = $grupo->leer();
        $num_grupos = $stmt_grupos->rowCount();
        
        $reporte = new Reporte($db);
        $stmt_reportes = $reporte->leer();
        $num_reportes = $stmt_reportes->rowCount();
        
        echo json_encode(array(
            "mensaje" => "✅ API KAVIAL funcionando correctamente",
            "estadisticas" => array(
                "usuarios" => $num_usuarios,
                "grupos" => $num_grupos,
                "reportes" => $num_reportes
            ),
            "endpoints_activos" => array(
                "GET /api/test" => "Prueba de conexión",
                "GET /api/usuarios" => "Listar usuarios",
                "POST /api/auth" => "Iniciar sesión",
                "GET /api/grupos" => "Listar grupos",
                "GET /api/mensajes/{id_grupo}/grupo" => "Mensajes por grupo",
                "GET /api/reportes" => "Listar reportes",
                "GET /api/reportes/{id}/comentarios" => "Comentarios de reporte"
            )
        ));
    } catch (Exception $e) {
        echo json_encode(array(
            "error" => "Error en prueba: " . $e->getMessage()
        ));
    }
}
?>