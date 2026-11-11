#!/usr/bin/env bash
# Run with 'bash ./vm-setup.sh'

SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )

# Install dependencies
sudo apt update
sudo apt install ca-certificates curl -y

# Install docker
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF
sudo apt update
VERSION_STRING=5:29.6.1-1~ubuntu.24.04~noble
sudo apt install docker-ce=$VERSION_STRING docker-ce-cli=$VERSION_STRING containerd.io docker-buildx-plugin docker-compose-plugin -y
sudo groupadd docker
sudo usermod -aG docker $USER

# Verify versions
docker --version

# Configure the Native Web Service (Mutable Infrastructure)
sudo systemctl stop native-web 2> /dev/null
sudo mkdir -pv /opt/native-web/data
sudo cp -v ${SCRIPT_DIR}/userdata.html /opt/native-web/data/userdata.html
sudo chmod -R a+w /opt/native-web/data
sudo cp -v ${SCRIPT_DIR}/server.py /opt/native-web/server.py
sudo cp -v ${SCRIPT_DIR}/native-web.service /etc/systemd/system/native-web.service
sudo systemctl daemon-reload
sudo systemctl start native-web
sudo systemctl enable native-web

# Pull the required nginx image
sudo docker pull nginx:1.30.4

# Refresh the user login
exec sudo -iu $USER
