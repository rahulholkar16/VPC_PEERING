#!/bin/bash

echo "Primary VPC Setup"

sudo apt-get update -y
sudo apt-get install -y apache2
sudo systemctl start apache2
sudo systemctl enable apache2

echo "<h1>Hello from Primary VPC - ${var.primary_region}</h1>" > /var/www/html/index.html
echo "<p>Private IP: ${hostname -I}<p>" >> /var/www/html/index.html