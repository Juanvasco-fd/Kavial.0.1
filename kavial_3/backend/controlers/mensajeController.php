<?php
class MensajeController {
    private $db;
    private $mensaje;

    public function __construct($db) {
        $this->db = $db;
        $this->mensaje = new Mensaje($db);
    }

    public function handleRequest($method, $id = null) {
        switch ($method) {
            case 'GET':
                if ($id) {
                    $this->getMensaje($id);
                } else {
                    $this->getMensajes();
                }
                break;
            case 'POST':
                $this->createMensaje();
                break;
            default:
                $this->sendError("Método no permitido", 405);
                break;
        }
    }

    public function getPorGrupo($id_grupo) {
        $this->mensaje->id_grupo = $id_grupo;
        $stmt = $this->mensaje->leerPorGrupo();
        $num = $stmt->rowCount();

        if ($num > 0) {
            $mensajes_arr = array();
            $mensajes_arr["data"] = array();

            while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
                extract($row);
                $mensaje_item = array(
                    "id_mensaje" => $id_mensaje,
                    "id_grupo" => $id_grupo,
                    "id_usuario" => $id_usuario,
                    "usuario_nombre" => $usuario_nombre,
                    "texto" => $texto,
                    "tipo" => $tipo,
                    "fecha_creacion" => $fecha_creacion
                );
                array_push($mensajes_arr["data"], $mensaje_item);
            }

            $this->sendResponse($mensajes_arr);
        } else {
            $this->sendResponse(array("data" => []));
        }
    }

    private function getMensajes() {
        $stmt = $this->mensaje->leer();
        $num = $stmt->rowCount();

        if ($num > 0) {
            $mensajes_arr = array();
            $mensajes_arr["data"] = array();

            while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
                extract($row);
                array_push($mensajes_arr["data"], $row);
            }

            $this->sendResponse($mensajes_arr);
        } else {
            $this->sendResponse(array("data" => []));
        }
    }

    private function getMensaje($id) {
        $this->mensaje->id_mensaje = $id;
        
        if ($this->mensaje->leerUno()) {
            $mensaje_arr = array(
                "id_mensaje" => $this->mensaje->id_mensaje,
                "id_grupo" => $this->mensaje->id_grupo,
                "id_usuario" => $this->mensaje->id_usuario,
                "texto" => $this->mensaje->texto,
                "tipo" => $this->mensaje->tipo,
                "fecha_creacion" => $this->mensaje->fecha_creacion
            );
            $this->sendResponse($mensaje_arr);
        } else {
            $this->sendError("Mensaje no encontrado", 404);
        }
    }

    private function createMensaje() {
        $data = json_decode(file_get_contents("php://input"));

        if (!empty($data->id_grupo) && !empty($data->id_usuario) && !empty($data->texto)) {
            $this->mensaje->id_grupo = $data->id_grupo;
            $this->mensaje->id_usuario = $data->id_usuario;
            $this->mensaje->texto = $data->texto;
            $this->mensaje->tipo = $data->tipo ?? 'TEXTO';
            $this->mensaje->id_mensaje_responde = $data->id_mensaje_responde ?? null;

            if ($this->mensaje->crear()) {
                $this->sendResponse(array("mensaje" => "Mensaje creado correctamente"), 201);
            } else {
                $this->sendError("No se pudo crear el mensaje");
            }
        } else {
            $this->sendError("Datos incompletos: id_grupo, id_usuario y texto son requeridos");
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