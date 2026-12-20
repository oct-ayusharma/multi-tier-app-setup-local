#!/bin/bash

# ==========================================================
# Date        : 20 Dec 2026
# Time        : 15:32
# Author      : Ayush Sharma
# Description : Memcache Server Configuration (mc01)
# ==========================================================

# ================= LOGGING CONFIGURATION =================

LOG_DIR="/var/log/vprofile"
LOG_FILE="$LOG_DIR/memcached-$(date +%Y-%m-%d_%H-%M-%S).log"

mkdir -p "$LOG_DIR"

# Capture standard output and error output
exec > >(tee -a "$LOG_FILE") 2>&1

# ============================================================

# Update Package
sudo yum install epel-release -y


# Install Memcache:
sudo yum install memcached -y

# Start & Enable Services:
sudo systemctl start memcached
sudo systemctl enable memcached

# Configure Memcached File:
sed -i 's/127.0.0.1,::1/0.0.0.0/g' /etc/sysconfig/memcached

# Restart The Service & Check Status:
sudo systemctl restart memcached
sudo systemctl status memcached


# Starting the firewall and allowing the port 11211 to access memcache
systemctl start firewalld
systemctl enable firewalld
firewall-cmd --add-port=11211/tcp
firewall-cmd --runtime-to-permanent
firewall-cmd --add-port=11111/udp
firewall-cmd --runtime-to-permanent
sudo memcached -p 11211 -U 11111 -u memcached -d
