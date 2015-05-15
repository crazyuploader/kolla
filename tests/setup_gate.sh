#!/bin/bash

set -e

sudo usermod -a -G docker ${SUDO_USER:-$USER}
breaksudo yum install -y libffi-devel openssl-devel docker
sudo systemctl start docker
sleep 1
