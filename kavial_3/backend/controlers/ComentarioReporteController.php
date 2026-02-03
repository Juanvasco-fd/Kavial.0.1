<?php
class ComentarioReporteController {
    private $db;
    private $comentario;

    public function __construct($db) {
        $this->db = $db;
        $this->comentario = new ComentarioReporte($db);
    }

    public function handleRequest($method, $id = null) {
        switch ($method) {
            case 'GET':
                if ($id) {
                    $this->getComentario($id);
                } else {
                    $this->sendError("ID requerido");
                }
                break;
            case 'POST':
                $this->createComentario();
                break;
            default:
                $this->sendError("Método no permitido", 405);
                break;
        }
    }

    public function getPorReporte($id_reporte) {
        $this->comentario->id_reporte = $id_reporte;
        $stmt = $this->comentario->leerPorReporte();
        $num = $stmt->rowCount();

        if ($num > 0) {
            $comentarios_arr = array();
            $comentarios_arr["data"] = array();

            while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
                extract($row);
                $comentario_item = array(
                    "id_comentario" => $id_comentario,
                    "id_reporte" => $id_reporte,
                    "id_usuario" => $id_usuario,
                    "usuario_nombre" => $usuario_nombre,
                    "texto" => $texto,
                    "fecha" => $fecha
                );
                array_push($comentarios_arr["data"], $comentario_item);
            }

            $this->sendResponse($comentarios_arr);
        } else {
            $this->sendResponse(array("data" => []));
        }
    }

    private function getComentario($id) {
        // Implementar si necesitas obtener un comentario específico
        $this->sendError("Endpoint no implementado");
    }

    private function createComentario() {
        $data = json_decode(file_get_contents("php://input"));

        if (!empty($data->id_reporte) && !empty($data->id_usuario) && !empty($data->texto)) {
            $this->comentario->id_reporte = $data->id_reporte;
            $this->comentario->id_usuario = $data->id_usuario;
            $this->comentario->texto = $data->texto;

            if ($this->comentario->crear()) {
                $this->sendResponse(array("mensaje" => "Comentario creado correctamente"), 201);
            } else {
                $this->sendError("No se pudo crear el comentario");
            }
        } else {
            $this->sendError("Datos incompletos: id_reporte, id_usuario y texto son requeridos");
        }
    }

    private function sendResponse($data, $statusCode = 200) {
        http_response_code($statusCode);
        echo json_encode($data);
    }

    private function sendError($message, $statusCode = 400) {
        http_response_code($statusCode);
        echo json_encode(array("error" => $message));
    }
}
?>