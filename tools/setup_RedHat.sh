#!/bin/bash

set -o xtrace
set -o errexit

sudo tee /etc/yum.repos.d/docker-ce-stable.repo << EOF
[docker-ce-stable]
baseurl=$DOCKER_REPOS_MIRROR_URL/centos/7/\$basearch/stable
enabled=1
gpgcheck=1
gpgkey=$DOCKER_REPOS_MIRROR_URL/centos/gpg
EOF

# There are no CentOS 8 packages so we need to work around a bit
# taken from https://linuxconfig.org/how-to-install-docker-in-rhel-8
sudo dnf install https://download.docker.com/linux/centos/7/x86_64/stable/Packages/containerd.io-1.2.6-3.3.el7.x86_64.rpm
sudo dnf -y install docker-ce

sudo systemctl start docker
sudo docker info

echo "Completed $0."
