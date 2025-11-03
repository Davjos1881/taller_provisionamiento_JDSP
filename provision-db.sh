#!/usr/bin/env bash
set -e
export DEBIAN_FRONTEND=noninteractive

#instalacion de PostgreSQL
apt-get update -y
apt-get install -y postgresql postgresql-contrib

#arrancamos el servicio
systemctl enable postgresql
systemctl start postgresql

#conf escucha para la red privada
PG_VERSION=$(ls /etc/postgresql | head -n1)
PG_CONF="/etc/postgresql/${PG_VERSION}/main/postgresql.conf"
PG_HBA="/etc/postgresql/${PG_VERSION}/main/pg_hba.conf"

# activar listen_addresses = '*'
if grep -q "^#listen_addresses" "$PG_CONF" 2>/dev/null; then
  sed -i "s/^#listen_addresses.*/listen_addresses = '*'/" "$PG_CONF"
elif ! grep -q "^listen_addresses" "$PG_CONF" 2>/dev/null; then
  echo "listen_addresses = '*'" >> "$PG_CONF"
else
  sed -i "s/^listen_addresses.*/listen_addresses = '*'/" "$PG_CONF"
fi

# añadir regla pg_hba para la red host-only
HBA_LINE="host    all             all             192.168.56.0/24          md5"
if ! grep -Fxq "$HBA_LINE" "$PG_HBA"; then
  echo "$HBA_LINE" >> "$PG_HBA"
fi

# reiniciar para aplicar
systemctl restart postgresql

#base de datos y usuario
DB_NAME="tallerdb"
DB_USER="talleruser"
DB_PASS="tallerpass"

# Crear rol si no existe
sudo -u postgres psql -v ON_ERROR_STOP=1 <<'EOSQL'
DO $$
BEGIN
  IF NOT EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = 'talleruser') THEN
    CREATE ROLE talleruser LOGIN PASSWORD 'tallerpass';
  END IF;
END
$$;
EOSQL

# Crear DB si no existe y asignar propietario
sudo -u postgres bash -c "psql -tc \"SELECT 1 FROM pg_database WHERE datname='${DB_NAME}'\" | grep -q 1 || psql -c \"CREATE DATABASE ${DB_NAME} OWNER ${DB_USER};\""

#tabla y filas de ejemplo
sudo -u postgres psql -d "${DB_NAME}" -v ON_ERROR_STOP=1 <<'EOSQL'
CREATE TABLE IF NOT EXISTS ejemplo (
  id SERIAL PRIMARY KEY,
  nombre VARCHAR(50),
  descripcion TEXT
);

INSERT INTO ejemplo (nombre, descripcion)
SELECT 'dato1', 'primer registro'
WHERE NOT EXISTS (SELECT 1 FROM ejemplo WHERE nombre='dato1');

INSERT INTO ejemplo (nombre, descripcion)
SELECT 'dato2', 'segundo registro'
WHERE NOT EXISTS (SELECT 1 FROM ejemplo WHERE nombre='dato2');
EOSQL

#Otorgar permisos (por si hace falta)
sudo -u postgres psql -c "GRANT ALL PRIVILEGES ON DATABASE ${DB_NAME} TO ${DB_USER};"

echo "Provision-db: OK — DB=${DB_NAME}, USER=${DB_USER}"