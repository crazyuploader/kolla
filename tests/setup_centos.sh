#!/bin/bash

set -o xtrace
set -o errexit

cat | sudo tee /etc/yum.repos.d/docker.repo << EOF
[docker]
name=Docker Main Repository
baseurl=https://yum.dockerproject.org/repo/main/centos/7
enabled=1
gpgcheck=1
gpgkey=https://yum.dockerproject.org/gpg
EOF

sudo yum install -y libffi-devel openssl-devel docker-engine

# Setup Docker
sudo /usr/sbin/parted /dev/xvde -s -- mklabel msdos mkpart pri 1 8GB mkpart pri 8GB -1
sudo sed -i -r 's,(ExecStart)=(.+),\1=/usr/bin/docker -d --storage-driver devicemapper --storage-opt dm.fs=xfs --storage-opt dm.metadatadev=/dev/xvde1 --storage-opt dm.datadev=/dev/xvde2,' /usr/lib/systemd/system/docker.service
sudo systemctl daemon-reload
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
