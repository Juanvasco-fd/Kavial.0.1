<?php
class Reporte {
    private $conn;
    private $table_name = "reportes";

    public $id_reporte;
    public $id_usuario;
    public $tipo;
    public $titulo;
    public $descripcion;
    public $latitud;
    public $longitud;
    public $estado;
    public $fecha_reporte;

    public function __construct($db) {
        $this->conn = $db;
    }

    // Crear reporte
    public function crear() {
        $query = "INSERT INTO " . $this->table_name . "
                SET
                    id_usuario=:id_usuario,
                    tipo=:tipo,
                    titulo=:titulo,
                    descripcion=:descripcion,
                    latitud=:latitud,
                    longitud=:longitud,
                    estado=:estado";

        $stmt = $this->conn->prepare($query);

        // Limpiar datos
        $this->id_usuario = htmlspecialchars(strip_tags($this->id_usuario));
        $this->tipo = htmlspecialchars(strip_tags($this->tipo));
        $this->titulo = htmlspecialchars(strip_tags($this->titulo));
        $this->descripcion = htmlspecialchars(strip_tags($this->descripcion));
        $this->latitud = htmlspecialchars(strip_tags($this->latitud));
        $this->longitud = htmlspecialchars(strip_tags($this->longitud));
        $this->estado = htmlspecialchars(strip_tags($this->estado));

        // Vincular valores
        $stmt->bindParam(":id_usuario", $this->id_usuario);
        $stmt->bindParam(":tipo", $this->tipo);
        $stmt->bindParam(":titulo", $this->titulo);
        $stmt->bindParam(":descripcion", $this->descripcion);
        $stmt->bindParam(":latitud", $this->latitud);
        $stmt->bindParam(":longitud", $this->longitud);
        $stmt->bindParam(":estado", $this->estado);

        if($stmt->execute()) {
            return true;
        }
        return false;
    }

    // Leer reportes
    public function leer() {
        $query = "SELECT * FROM " . $this->table_name;
        $stmt = $this->conn->prepare($query);
        $stmt->execute();
        return $stmt;
    }

    // Leer un solo reporte
    public function leerUno() {
        $query = "SELECT * FROM " . $this->table_name . " WHERE id_reporte = ? LIMIT 0,1";
        $stmt = $this->conn->prepare($query);
        $stmt->bindParam(1, $this->id_reporte);
        $stmt->execute();

        if($stmt->rowCount() > 0) {
            $row = $stmt->fetch(PDO::FETCH_ASSOC);
            $this->id_usuario = $row['id_usuario'];
            $this->tipo = $row['tipo'];
            $this->titulo = $row['titulo'];
            $this->descripcion = $row['descripcion'];
            $this->latitud = $row['latitud'];
            $this->longitud = $row['longitud'];
            $this->estado = $row['estado'];
            $this->fecha_reporte = $row['fecha_reporte'];
            return true;
        }
        return false;
    }

    // Actualizar reporte
    public function actualizar() {
        $query = "UPDATE " . $this->table_name . "
                SET
                    id_usuario=:id_usuario,
                    tipo=:tipo,
                    titulo=:titulo,
                    descripcion=:descripcion,
                    latitud=:latitud,
                    longitud=:longitud,
                    estado=:estado
                WHERE
                    id_reporte=:id_reporte";

        $stmt = $this->conn->prepare($query);

        // Limpiar datos
        $this->id_usuario = htmlspecialchars(strip_tags($this->id_usuario));
        $this->tipo = htmlspecialchars(strip_tags($this->tipo));
        $this->titulo = htmlspecialchars(strip_tags($this->titulo));
        $this->descripcion = htmlspecialchars(strip_tags($this->descripcion));
        $this->latitud = htmlspecialchars(strip_tags($this->latitud));
        $this->longitud = htmlspecialchars(strip_tags($this->longitud));
        $this->estado = htmlspecialchars(strip_tags($this->estado));
        $this->id_reporte = htmlspecialchars(strip_tags($this->id_reporte));

        // Vincular valores
        $stmt->bindParam(":id_usuario", $this->id_usuario);
        $stmt->bindParam(":tipo", $this->tipo);
        $stmt->bindParam(":titulo", $this->titulo);
        $stmt->bindParam(":descripcion", $this->descripcion);
        $stmt->bindParam(":latitud", $this->latitud);
        $stmt->bindParam(":longitud", $this->longitud);
        $stmt->bindParam(":estado", $this->estado);
        $stmt->bindParam(":id_reporte", $this->id_reporte);

        if($stmt->execute()) {
            return true;
        }
        return false;
    }

    // Eliminar reporte
    public function eliminar() {
        $query = "DELETE FROM " . $this->table_name . " WHERE id_reporte = ?";
        $stmt = $this->conn->prepare($query);
        $this->id_reporte = htmlspecialchars(strip_tags($this->id_reporte));
        $stmt->bindParam(1, $this->id_reporte);

        if($stmt->execute()) {
            return true;
        }
        return false;
    }
}
?>