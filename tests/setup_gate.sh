#!/bin/bash

set -e

sudo yum install -y libffi-devel openssl-devel docker
sudo cat /etc/group
sudo /usr/sbin/usermod -a -G docker ${SUDO_USER:-$USER}
sudo systemctl start docker
sleep 1
