#!/usr/bin/env bash
# Run with 'bash ./vm-setup.sh'

APP_DIR=/opt/m7u4
SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )
VM_FILES=${SCRIPT_DIR}/vm-files

# Install dependencies
sudo apt update
sudo apt install ca-certificates curl jq -y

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

# Pull required images
sudo docker pull nginx:1.31.7-alpine
sudo docker pull postgres:18.6-alpine
sudo docker pull python:3.15.0-slim

# Build the mock app image
sudo docker build -f ${SCRIPT_DIR}/vm-files/app/Dockerfile -t m7u4-app:latest ${SCRIPT_DIR}/vm-files/app

# Add the workshop files
sudo mkdir -pv ${APP_DIR}/{app,backups,bin,nginx}
sudo cp -v ${VM_FILES}/docker-compose.yaml ${APP_DIR}/docker-compose.yaml
sudo cp -v ${VM_FILES}/db-snapshot-latest.sql ${APP_DIR}/backups/db-snapshot-latest.sql
sudo cp -v ${VM_FILES}/db-snapshot-manifest.json ${APP_DIR}/backups/db-snapshot-manifest.json
sudo cp -v ${VM_FILES}/nginx.conf ${APP_DIR}/nginx/default.conf
sudo cp -v ${VM_FILES}/delete-env.sh ${APP_DIR}/bin/delete-env
sudo cp -v ${VM_FILES}/restart-env.sh ${APP_DIR}/bin/restart-env
sudo cp -v ${VM_FILES}/restore-db.sh ${APP_DIR}/bin/restore-db
sudo cp -v ${VM_FILES}/smoke-test.sh ${APP_DIR}/bin/smoke-test
sudo cp -v ${VM_FILES}/start-env.sh ${APP_DIR}/bin/start-env
sudo chmod -R 755 ${APP_DIR}
sudo chmod a+x ${APP_DIR}/bin/*

# Pre-create the smoke test log file and allow all users to write
sudo touch /var/log/m7u4-incident-timeline.log
sudo chmod a+w /var/log/m7u4-incident-timeline.log

# Add scripts to PATH
echo "export PATH=\"${APP_DIR}/bin:\$PATH\"" >> ~/.bashrc

# Refresh the user login
exec sudo -iu $USER