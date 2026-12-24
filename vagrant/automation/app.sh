#!/bin/bash

# ==========================================================
# Date        : 24 Dec 2026
# Time        : 20:30
# Author      : Ayush Sharma
# Description : Tomcat Server Configuration (app01)
# ==========================================================

# ================= LOGGING CONFIGURATION =================

LOG_DIR="/var/log/vprofile"
LOG_FILE="$LOG_DIR/tomcat_app-$(date +%Y-%m-%d_%H-%M-%S).log"

mkdir -p "$LOG_DIR"

# Capture standard output and error output
exec > >(tee -a "$LOG_FILE") 2>&1


# ===============================================================

sudo -i

# Update Packages:
dnf install epel-release -y
dnf -y install java-17-openjdk java-17-openjdk-devel
dnf install git wget -y


# Change Directory To tmp:
cd /tmp/

# Download Tomcat Package:
wget https://archive.apache.org/dist/tomcat/tomcat-10/v10.1.26/bin/apache-tomcat-10.1.26.tar.gz

tar xzvf apache-tomcat-10.1.26.tar.gz

# Add Tomcat User:
useradd --home-dir /usr/local/tomcat --shell /sbin/nologin tomcat

# Copy Data To Tomcat Dir:
cp -r /tmp/apache-tomcat-10.1.26/* /usr/local/tomcat/

# Make Tomcat User Owner of Tomcat Dir:
chown -R tomcat.tomcat /usr/local/tomcat

