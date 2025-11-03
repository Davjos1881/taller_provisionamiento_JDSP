#!/usr/bin/env bash

# Actualizar paquetes
sudo apt-get update -y

# Instalar Apache y PHP
sudo apt-get install -y apache2 php libapache2-mod-php

# Instalar dependencias de PHP postgresql
sudo apt-get install -y php-pgsql postgresql-client

# Habilitar Apache al inicio
sudo systemctl enable apache2
sudo systemctl start apache2

# Copiar archivos del proyecto (carpeta compartida Vagrant)
sudo cp -r /vagrant/www/* /var/www/html/

# Dar permisos
sudo chown -R www-data:www-data /var/www/html
