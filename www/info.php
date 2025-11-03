<?php
$host = '192.168.56.11'; //ip de la vm db
$db   = 'tallerdb';
$user = 'talleruser';
$pass = 'tallerpass';

//conexion
$conn = pg_connect("host=$host dbname=$db user=$user password=$pass");

if (!$conn) {
    echo "<h2>Error al conectar con la base de datos.</h2>";
    exit;
}

// Consulta
$result = pg_query($conn, "SELECT id, nombre, descripcion FROM ejemplo ORDER BY id");

if (!$result) {
    echo "<h2>Error al ejecutar la consulta.</h2>";
    exit;
}

echo "<h1>Datos obtenidos desde PostgreSQL</h1>";
echo "<table border='1' cellpadding='6' cellspacing='0'>";
echo "<tr><th>ID</th><th>Nombre</th><th>Descripción</th></tr>";

while ($row = pg_fetch_assoc($result)) {
    echo "<tr>";
    echo "<td>" . htmlspecialchars($row['id']) . "</td>";
    echo "<td>" . htmlspecialchars($row['nombre']) . "</td>";
    echo "<td>" . htmlspecialchars($row['descripcion']) . "</td>";
    echo "</tr>";
}

echo "</table>";

pg_close($conn);
?>
