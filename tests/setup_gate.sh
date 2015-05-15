#!/bin/bash

set -e

sudo yum install -y libffi-devel openssl-devel docker
sudo /usr/sbin/usermod -a -G dockerroot ${SUDO_USER:-$USER}
sudo systemctl start docker
sleep 1
sudo bash -c "echo 'jenkins ALL=(:dockerroot) NOPASSWD: ALL' >> /etc/sudoers"
sudo chown root:dockerroot /var/run/docker.sock

echo "Completed setup_gate.sh."
