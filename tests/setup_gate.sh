#!/bin/bash

set -e

sudo yum install -y libffi-devel openssl-devel docker
sudo /usr/sbin/usermod -a -G docker ${SUDO_USER:-$USER}
sudo systemctl start docker
sleep 1
