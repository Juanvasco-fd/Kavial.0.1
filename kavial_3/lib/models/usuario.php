<?php
// models/Usuario.php

class Usuario {
    public static function obtenerTodos() {
        global $pdo;
        $stmt = $pdo->query("SELECT * FROM usuarios");
        return $stmt->fetchAll(PDO::FETCH_OBJ);
    }
}
?>