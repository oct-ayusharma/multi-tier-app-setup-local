#!/bin/bash

# ==========================================================
# Date        : 19 Dec 2026
# Time        : 14:47
# Author      : Ayush Sharma
# Description : Database Server Configuration (db01)
# ==========================================================


# ================= LOGGING CONFIGURATION =================

LOG_DIR="/var/log/vprofile"
LOG_FILE="$LOG_DIR/database-$(date +%Y-%m-%d_%H-%M-%S).log"

mkdir -p "$LOG_DIR"

# Capture standard output and error output
exec > >(tee -a "$LOG_FILE") 2>&1

# ============================================================


DATABASE_PASS="admin123"

sudo yum install epel-release -y
sudo yum install git zip unzip -y
sudo yum install mariadb-server -y

# Start & Enable Mariadb-Server Service
sudo systemctl start mariadb
sudo systemctl enable mariadb

# Store Backup File For Database:
cd /tmp/
git clone -b main https://github.com/oct-ayusharma/multi-tier-app-setup-local

#Restore The Dump File For The Application:
sudo mysqladmin -u root password "$DATABASE_PASS"
sudo mysql -u root -p"$DATABASE_PASS" -e "DELETE FROM mysql.user WHERE User='root' AND Host NOT IN ('localhost', '127.0.0.1', '::1')"
sudo mysql -u root -p"$DATABASE_PASS" -e "DELETE FROM mysql.user WHERE User=''"
sudo mysql -u root -p"$DATABASE_PASS" -e "DELETE FROM mysql.db WHERE Db='test' OR Db='test\_%'"
sudo mysql -u root -p"$DATABASE_PASS" -e "FLUSH PRIVILEGES"
sudo mysql -u root -p"$DATABASE_PASS" -e "create database if not exists accounts"
sudo mysql -u root -p"$DATABASE_PASS" -e "grant all privileges on accounts.* TO 'admin'@'localhost' identified by 'admin123'"
sudo mysql -u root -p"$DATABASE_PASS" -e "grant all privileges on accounts.* TO 'admin'@'%' identified by 'admin123'"
sudo mysql -u root -p"$DATABASE_PASS" accounts < /tmp/multi-tier-app-setup-local/src/main/resources/db_backup.sql
sudo mysql -u root -p"$DATABASE_PASS" -e "FLUSH PRIVILEGES"

# Restart Mariadb-Server
sudo systemctl restart mariadb

#Starting The Firewall And Allowing The Mariadb To Access From Port No. 3306
sudo systemctl start firewalld
sudo systemctl enable firewalld
sudo firewall-cmd --get-active-zones
sudo firewall-cmd --zone=public --add-port=3306/tcp --permanent
sudo firewall-cmd --reload
sudo systemctl restart mariadb
