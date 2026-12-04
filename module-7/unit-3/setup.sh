#!/usr/bin/env bash
# Run with 'bash ./vm-setup.sh'

SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )

# Install dependencies
sudo apt update
sudo apt install ca-certificates curl jq logrotate -y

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

# Install fluent bit
sudo sh -c 'curl https://packages.fluentbit.io/fluentbit.key | gpg --dearmor > /usr/share/keyrings/fluentbit-keyring.gpg'
codename=$(grep -oP '(?<=VERSION_CODENAME=).*' /etc/os-release 2>/dev/null || lsb_release -cs 2>/dev/null)
echo "deb [signed-by=/usr/share/keyrings/fluentbit-keyring.gpg] https://packages.fluentbit.io/ubuntu/$codename $codename main" | sudo tee /etc/apt/sources.list.d/fluent-bit.list
sudo apt-get update
sudo apt-get install fluent-bit -y

# Configure dedicated application system user and group
sudo groupadd -f applogs
if ! id -u appuser &>/dev/null; then
	sudo useradd -r -g applogs -s /bin/false appuser
fi

# Ensure fluentbit user exists
if ! id -u fluentbit &>/dev/null; then
    sudo useradd -r -s /bin/false fluentbit
fi

# Create required directories
sudo mkdir -p /etc/fluent-bit /var/log/app /var/log/fluentbit/buffer
sudo chown -R fluentbit:fluentbit /var/log/fluentbit

# Pre-create consolidated log file so fluentbit can write to it
sudo touch /var/log/app-consolidated.log
sudo chown fluentbit:fluentbit /var/log/app-consolidated.log
sudo chmod 0664 /var/log/app-consolidated.log

# Copy the required application files
sudo cp -v ${SCRIPT_DIR}/fluent-bit.conf /etc/fluent-bit/fluent-bit.conf
sudo cp -v ${SCRIPT_DIR}/app.py /opt/app.py
sudo chmod +x /opt/app.py

# Initialise the log file with restrictive permissions (Fault Injection: EACCES error)
sudo touch /var/log/app/output.log
sudo chown appuser:applogs /var/log/app/output.log
sudo chmod 0600 /var/log/app/output.log

# Override fluent bit to run as non-root
sudo mkdir -p /etc/systemd/system/fluent-bit.service.d
sudo cp -v ${SCRIPT_DIR}/fluent-bit-override.conf /etc/systemd/system/fluent-bit.service.d/override.conf

# Copy the service file(s) and start
sudo cp -v ${SCRIPT_DIR}/python-app.service /etc/systemd/system/python-app.service
sudo systemctl daemon-reload
sudo systemctl enable --now python-app
sudo systemctl enable --now fluent-bit || true

# Refresh the user login
exec sudo -iu $USER
