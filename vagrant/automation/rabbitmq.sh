#!/bin/bash

# ==========================================================
# Date        : 21 Dec 2026
# Time        : 17:00
# Author      : Ayush Sharma
# Description : Rabbit MQ Server Configuration (rmq01)
# ==========================================================

# ================= LOGGING CONFIGURATION =================

LOG_DIR="/var/log/vprofile"
LOG_FILE="$LOG_DIR/rabbitmq-$(date +%Y-%m-%d_%H-%M-%S).log"

mkdir -p "$LOG_DIR"

# Capture standard output and error output
exec > >(tee -a "$LOG_FILE") 2>&1

# ============================================================

# Enable sudo user:
sudo -i

# Update Package
sudo dnf install epel-release -y
sudo dnf install wget -y

# Install Rabbit MQ:
sudo dnf -y install centos-release-rabbitmq-38
sudo dnf --enablerepo=centos-rabbitmq-38 -y install rabbitmq-server

# Start & Enable Services:
sudo systemctl enable --now rabbitmq-server
sudo systemctl start rabbitmq-server

# Configure RabbitMQ File:
sudo sh -c 'echo "[{rabbit, [{loopback_users, []}]}]." > /etc/rabbitmq/rabbitmq.config'
sudo rabbitmqctl add_user test test
sudo rabbitmqctl set_user_tags test administrator
rabbitmqctl set_permissions -p / test ".*" ".*" ".*"
sudo systemctl restart rabbitmq-server

# Restart The Service & Check Status:
sudo systemctl restart rabbitmq-server

# Starting the firewall and allowing the port 5672 to access rabbitmq
sudo systemctl start firewalld
sudo systemctl enable firewalld
firewall-cmd --add-port=5672/tcp
firewall-cmd --runtime-to-permanent
sudo systemctl start rabbitmq-server
sudo systemctl enable rabbitmq-server
sudo systemctl status rabbitmq-server
