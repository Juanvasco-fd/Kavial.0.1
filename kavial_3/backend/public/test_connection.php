<?php
// public/index.php - PUNTO DE ENTRADA PRINCIPAL
require_once '../config/database.php';
require_once '../models/Usuario.php';
require_once '../models/Reporte.php';

echo "<h1>🚗 KAVIAL - Sistema de Tráfico</h1>";
echo "<h2>Backend funcionando correctamente</h2>";

// Mostrar usuarios
echo "<h3>👥 Usuarios registrados:</h3>";
$usuarios = Usuario::obtenerTodos();
foreach ($usuarios as $usuario) {
    echo "• $usuario->nombre ($usuario->correo)<br>";
}

// Mostrar reportes
echo "<h3>📢 Reportes activos:</h3>";
$reportes = Reporte::obtenerActivos();
foreach ($reportes as $reporte) {
    echo "• $reporte->titulo - $reporte->tipo<br>";
}

echo "<hr>";
echo "<a href='test_connection.php'>Probar conexión a BD</a>";
?>