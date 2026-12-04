#!/usr/bin/env bash
# Run with 'bash ./vm-setup.sh'

SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )

# Install dependencies
sudo apt update
sudo apt install ca-certificates curl stress -y

# Install pyenv
sudo apt install -y make build-essential libssl-dev zlib1g-dev \
libbz2-dev libreadline-dev libsqlite3-dev curl git \
libncursesw5-dev xz-utils tk-dev libxml2-dev libxmlsec1-dev libffi-dev liblzma-dev
curl -fsSL https://pyenv.run | bash
echo 'export PYENV_ROOT="$HOME/.pyenv"' >> ~/.bashrc
echo '[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"' >> ~/.bashrc
echo 'eval "$(pyenv init - bash)"' >> ~/.bashrc
export PYENV_ROOT="$HOME/.pyenv"
export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init - bash)"

# Install python
pyenv install -s 3.14
pyenv global 3.14

# Copy the required application files
sudo mkdir -pv /etc/cloud-agent /etc/telemetry-server
sudo cp -r ${SCRIPT_DIR}/cloud-agent /etc/.
sudo cp -r ${SCRIPT_DIR}/telemetry-server /etc/.
sudo cp -v ${SCRIPT_DIR}/cloud-agent-ctl /usr/local/bin/cloud-agent-ctl
sudo chmod +x /usr/local/bin/cloud-agent-ctl

# Copy the service file and start them
sudo cp -v ${SCRIPT_DIR}/cloud-agent.service /etc/systemd/system/cloud-agent.service
sudo cp -v ${SCRIPT_DIR}/telemetry-server.service /etc/systemd/system/telemetry-server.service
sudo systemctl daemon-reload
sudo systemctl enable cloud-agent
sudo systemctl enable telemetry-server
sudo systemctl start cloud-agent
sudo systemctl start telemetry-server

# Refresh the user login
exec sudo -iu $USER
