#!/bin/bash

set -o xtrace
set -o errexit

sudo mkdir -p /var/lib/docker
sudo /usr/sbin/mkfs.ext4 /dev/xvde1
sudo mount /dev/xvde1 /var/lib/docker

cat | sudo tee /etc/yum.repos.d/docker.repo << EOF
[docker]
name=Docker Main Repository
baseurl=https://yum.dockerproject.org/repo/main/centos/7
enabled=1
gpgcheck=1
gpgkey=https://yum.dockerproject.org/gpg
EOF

sudo yum install -y libffi-devel openssl-devel docker-engine
sudo systemctl start docker
sleep 1

sudo docker info
exit 1

if [[ ! -f /etc/sudoers.d/jenkins ]]; then
    echo "jenkins ALL=(:docker) NOPASSWD: ALL" | sudo tee /etc/sudoers.d/jenkins
fi

# disable ipv6 until we're sure routes to fedora mirrors work properly
sudo sh -c 'echo "net.ipv6.conf.all.disable_ipv6 = 1" >> /etc/sysctl.conf'
sudo /usr/sbin/sysctl -p

echo "Completed $0."
