<?php
class GrupoController {
    private $db;
    private $grupo;

    public function __construct($db) {
        $this->db = $db;
        $this->grupo = new Grupo($db);
    }

    public function handleRequest($method, $id = null) {
        switch ($method) {
            case 'GET':
                if ($id) {
                    $this->getGrupo($id);
                } else {
                    $this->getGrupos();
                }
                break;
            case 'POST':
                $this->createGrupo();
                break;
            default:
                $this->sendError("Método no permitido", 405);
                break;
        }
    }

    private function getGrupos() {
        $stmt = $this->grupo->leer();
        $num = $stmt->rowCount();

        if ($num > 0) {
            $grupos_arr = array();
            $grupos_arr["data"] = array();

            while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
                extract($row);
                $grupo_item = array(
                    "id_grupo" => $id_grupo,
                    "nombre" => $nombre,
                    "descripcion" => $descripcion,
                    "tipo" => $tipo,
                    "privado" => $privado,
                    "fecha_creacion" => $fecha_creacion
                );
                array_push($grupos_arr["data"], $grupo_item);
            }

            $this->sendResponse($grupos_arr);
        } else {
            $this->sendResponse(array("data" => []));
        }
    }

    private function getGrupo($id) {
        $this->grupo->id_grupo = $id;
        
        if ($this->grupo->leerUno()) {
            $grupo_arr = array(
                "id_grupo" => $this->grupo->id_grupo,
                "nombre" => $this->grupo->nombre,
                "descripcion" => $this->grupo->descripcion,
                "tipo" => $this->grupo->tipo,
                "privado" => $this->grupo->privado,
                "fecha_creacion" => $this->grupo->fecha_creacion
            );
            $this->sendResponse($grupo_arr);
        } else {
            $this->sendError("Grupo no encontrado", 404);
        }
    }

    private function createGrupo() {
        $data = json_decode(file_get_contents("php://input"));

        if (!empty($data->nombre)) {
            $this->grupo->nombre = $data->nombre;
            $this->grupo->descripcion = $data->descripcion ?? null;
            $this->grupo->tipo = $data->tipo ?? 'GENERAL';
            $this->grupo->privado = $data->privado ?? 0;

            if ($this->grupo->crear()) {
                $this->sendResponse(array("mensaje" => "Grupo creado correctamente"), 201);
            } else {
                $this->sendError("No se pudo crear el grupo");
            }
        } else {
            $this->sendError("Nombre del grupo es requerido");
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