#!/bin/bash

# provision.sh
# This script sets up an EC2 instance so it can run WordPress using Docker.
# It installs Docker and Docker Compose, prepares folders, and mounts the EBS volume.

echo "Starting provisioning..."

# Update system packages
# Update package lists and upgrade installed packages
sudo apt update -y
sudo apt upgrade -y

# Install Docker
# Install Docker to run containers
sudo apt install -y docker.io

# Start Docker service and enable it at boot
sudo systemctl start docker
sudo systemctl enable docker

# Allow current user to run docker without sudo
sudo usermod -aG docker $USER

# Install Docker Compose
# Download the latest Docker Compose binary
sudo curl -L https://github.com/docker/compose/releases/latest/download/docker-compose-linux-x86_64 \
-o /usr/local/bin/docker-compose

# Make it executable
sudo chmod +x /usr/local/bin/docker-compose

# Verify installation
docker-compose --version


# Create directories needed for WordPress

sudo mkdir -p /opt/wordpress
sudo mkdir -p /mnt/mysql-data

# Mount the EBS volume
# The EBS device attached to the instance
DEVICE="/dev/nvme1n1"

# Check if the device already has a filesystem
if ! sudo blkid $DEVICE; then
    echo "Formatting the EBS volume..."
    sudo mkfs.ext4 $DEVICE
fi

# Mount the volume if it is not already mounted
if ! mount | grep "/mnt/mysql-data"; then
    echo "Mounting EBS volume to /mnt/mysql-data..."
    sudo mount $DEVICE /mnt/mysql-data
fi

# Add it to /etc/fstab so it mounts automatically after reboot
if ! grep -q "/mnt/mysql-data" /etc/fstab; then
    echo "$DEVICE /mnt/mysql-data ext4 defaults,nofail 0 2" | sudo tee -a /etc/fstab
fi

# Set permissions
# Allow Docker containers (like MySQL) to write to the mounted directory
sudo chown -R ubuntu:ubuntu /mnt/mysql-data
sudo chmod -R 755 /mnt/mysql-data

echo "Provisioning complete. The server should now be ready for WordPress."

