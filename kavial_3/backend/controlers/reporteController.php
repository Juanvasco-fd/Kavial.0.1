<?php
class ReporteController {
    private $db;
    private $reporte;

    public function __construct($db) {
        $this->db = $db;
        $this->reporte = new Reporte($db);
    }

    public function handleRequest($method, $id = null) {
        switch ($method) {
            case 'GET':
                if ($id) {
                    $this->getReporte($id);
                } else {
                    $this->getReportes();
                }
                break;
            case 'POST':
                $this->createReporte();
                break;
            case 'PUT':
                if ($id) {
                    $this->updateReporte($id);
                }
                break;
            default:
                $this->sendError("Método no permitido", 405);
                break;
        }
    }

    private function getReportes() {
        $stmt = $this->reporte->leer();
        $num = $stmt->rowCount();

        if ($num > 0) {
            $reportes_arr = array();
            $reportes_arr["data"] = array();

            while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
                extract($row);
                $reporte_item = array(
                    "id_reporte" => $id_reporte,
                    "id_usuario" => $id_usuario,
                    "usuario_nombre" => $usuario_nombre,
                    "tipo" => $tipo,
                    "titulo" => $titulo,
                    "descripcion" => $descripcion,
                    "latitud" => $latitud,
                    "longitud" => $longitud,
                    "estado" => $estado,
                    "fecha_reporte" => $fecha_reporte
                );
                array_push($reportes_arr["data"], $reporte_item);
            }

            $this->sendResponse($reportes_arr);
        } else {
            $this->sendResponse(array("data" => []));
        }
    }

    private function getReporte($id) {
        $this->reporte->id_reporte = $id;
        
        if ($this->reporte->leerUno()) {
            $reporte_arr = array(
                "id_reporte" => $this->reporte->id_reporte,
                "id_usuario" => $this->reporte->id_usuario,
                "tipo" => $this->reporte->tipo,
                "titulo" => $this->reporte->titulo,
                "descripcion" => $this->reporte->descripcion,
                "latitud" => $this->reporte->latitud,
                "longitud" => $this->reporte->longitud,
                "estado" => $this->reporte->estado,
                "fecha_reporte" => $this->reporte->fecha_reporte
            );
            $this->sendResponse($reporte_arr);
        } else {
            $this->sendError("Reporte no encontrado", 404);
        }
    }

    private function createReporte() {
        $data = json_decode(file_get_contents("php://input"));

        if (!empty($data->id_usuario) && !empty($data->tipo) && !empty($data->titulo)) {
            $this->reporte->id_usuario = $data->id_usuario;
            $this->reporte->tipo = $data->tipo;
            $this->reporte->titulo = $data->titulo;
            $this->reporte->descripcion = $data->descripcion ?? null;
            $this->reporte->latitud = $data->latitud ?? 0;
            $this->reporte->longitud = $data->longitud ?? 0;
            $this->reporte->estado = $data->estado ?? 'ACTIVO';

            if ($this->reporte->crear()) {
                $this->sendResponse(array("mensaje" => "Reporte creado correctamente"), 201);
            } else {
                $this->sendError("No se pudo crear el reporte");
            }
        } else {
            $this->sendError("Datos incompletos: id_usuario, tipo y titulo son requeridos");
        }
    }

    private function updateReporte($id) {
        $data = json_decode(file_get_contents("php://input"));
        $this->reporte->id_reporte = $id;

        if ($this->reporte->leerUno()) {
            $this->reporte->estado = $data->estado ?? $this->reporte->estado;
            $this->reporte->descripcion = $data->descripcion ?? $this->reporte->descripcion;

            if ($this->reporte->actualizar()) {
                $this->sendResponse(array("mensaje" => "Reporte actualizado correctamente"));
            } else {
                $this->sendError("No se pudo actualizar el reporte");
            }
        } else {
            $this->sendError("Reporte no encontrado", 404);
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