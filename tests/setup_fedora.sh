#!/bin/bash

set -o xtrace
#set -o errexit

cat | sudo tee /etc/yum.repos.d/docker.repo << EOF
[docker]
name=Docker Main Repository
baseurl=https://yum.dockerproject.org/repo/main/fedora/21
enabled=1
gpgcheck=1
gpgkey=https://yum.dockerproject.org/gpg
EOF

sudo yum install -y libffi-devel openssl-devel docker-engine

# Setup Docker
sudo /usr/sbin/parted /dev/${DEV} -s -- mklabel msdos mkpart pri 1 8GB mkpart pri 8GB -1

cat /usr/lib/systemd/system/docker.service

sudo sed -i -r "s,(ExecStart)=(.+),\\1=/usr/bin/docker daemon --storage-driver devicemapper --storage-opt dm.fs=xfs --storage-opt dm.metadatadev=/dev/${DEV}1 --storage-opt dm.datadev=/dev/${DEV}2," /usr/lib/systemd/system/docker.service

cat /usr/lib/systemd/system/docker.service

sudo systemctl daemon-reload
sudo systemctl start docker
sleep 1

sudo docker info

sudo journalctl -xe
exit 1

echo "jenkins ALL=(:docker) NOPASSWD: ALL" | sudo tee /etc/sudoers.d/jenkins

# disable ipv6 until we're sure routes to fedora mirrors work properly
sudo sh -c 'echo "net.ipv6.conf.all.disable_ipv6 = 1" >> /etc/sysctl.conf'
sudo /usr/sbin/sysctl -p

echo "Completed $0."
