#!/bin/bash

set -e

sudo yum install -y libffi-devel openssl-devel docker
sudo /usr/sbin/usermod -a -G dockerroot ${SUDO_USER:-$USER}
sudo systemctl start docker
sudo bash -c "echo 'jenkins ALL=(:dockerroot) NOPASSWD: ALL' >> /etc/sudoers"
sleep 1
ls -l /var/run/docker.sock

echo "Completed setup_gate.sh."
