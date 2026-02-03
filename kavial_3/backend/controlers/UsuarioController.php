<?php
class UsuarioController {
    private $conn;
    private $table_name = "usuarios";

    public function __construct($db) {
        $this->conn = $db;
    }

    public function handleRequest($method, $id) {
        switch ($method) {
            case 'POST':
                $this->crear();
                break;
            default:
                http_response_code(405); 
                echo json_encode(array("error" => "Método no permitido."));
                break;
        }
    }

    public function login($data) {
        // Lógica de login existente
    }

    public function crear() {
        $data = json_decode(file_get_contents("php://input"));

        if (empty($data->nombre) || empty($data->correo) || empty($data->contrasena) || empty($data->vehiculo->placa)) {
            http_response_code(400);
            echo json_encode(['success' => false, 'error' => 'Faltan datos obligatorios.']);
            return;
        }

        // Aquí irá tu lógica de base de datos

        // ✅ CAMBIO: Mensaje de éxito modificado según tu petición.
        http_response_code(201); 
        echo json_encode(['success' => true, 'message' => '✅ API conectada. El registro funciona.']);
    }
}
?>