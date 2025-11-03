Parte web del taller:

-Se creó la máquina virtual web con Vagrant usando la IP 192.168.56.10
-Se utilizó el script provision-web.sh para instalar automáticamente Apache y **PHP dentro de la máquina

En la carpeta www/ del proyecto se encuentran los archivos del sitio:
- **index.html**
que modifiqué con sudo nano /var/www/html/index.html cambiar el contenido original por una pagina con mi nombre y la palabra "sopas"
- **info.php** 
Con un script en PHP que muestra un mensaje y la información del servidor
Ahora, modificandolo con **sudo nano /var/www/html/info.php** cambié el mensaje inicial para que mostrara mi nombre y la palabra "si" juntos con la informacion del servidor

Luego se ejecutó el comando `vagrant provision web`, lo que copió los archivos al directorio `/var/www/html/` de la máquina web

- Al acceder desde el navegador a **http://192.168.56.10/**, se mostró correctamente la página HTML con el mensaje de bienvenida
- Al acceder a **http://192.168.56.10/info.php**, se visualizó la página de PHP con el mensaje dinámico y la información del entorno PHP

//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

**Parte web + db:**

-Se creó la máquina virtual db destinada al servicio de base de datos.
-Durante el provisionamiento se instaló PostgreSQL y se configuró una base de datos de ejemplo.
-Luego, se modificó el sitio web (máquina web) para conectarse a esta base de datos y mostrar los datos en la página PHP

El script realiza las siguientes acciones:
  1) Actualiza los paquetes del sistema
  2)Instala PostgreSQL y postgresql-contrib
  3)Crea una base de datos llamada tallerdb
  4)Crea un usuario talleruser con contraseña tallerpass
  5)Crea una tabla de ejemplo llamada ejemplo y agrega dos registros
  6)Otorga permisos al usuario para acceder a la base de datos

Desde la VM db se probó el acceso con **psql -h localhost -U talleruser -d tallerdb -W**
  Al ingresar con la contraseña **tallerpass** ejecutamos el comando **select * from ejemplo;** para verificar la existencia de los datos.
  En caso de error por permisos, ejecutamos **sudo -u postgres psql - d tallerdb -c "ALTER TABLE ejemplo OWNER TO talleruser;"**

También se modificó provision-web.sh:
  Agregando **php-pgsql postgresql-client** para que PHP pueda conectarse con PostgreSQL

Integracion web + base de datos:
  En la página info.php se programó una conexión a la base de datos usando pg_connect()
  y una consulta para mostrar los registros de la tabla ejemplo

Resultado final:
Al acceder a http://192.168.56.10/info.php desde el navegador,se muestra una tabla con los datos provenientes de PostgreSQL
