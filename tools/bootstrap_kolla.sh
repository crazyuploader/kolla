#!/bin/bash

# Builder for kolla (on rhel based systems) that can just be dropped into
# a cloud-init script to trigger a full source build of kolla and its
# images.

set -e
set -x

# Install needed prerequisites.

yum -y install epel-release
yum -y install python-pip
yum -y install git
yum -y install curl
yum -y install python-virtualenv
yum -y install python-devel
yum -y install gcc
yum -y install libffi-devel
yum -y install openssl-devel
yum -y install btrfs-progs

# Get docker installed.

cat | sudo tee /etc/yum.repos.d/docker.repo << EOF
[docker]
name=Docker Main Repository
baseurl=https://yum.dockerproject.org/repo/main/centos/7
enabled=1
gpgcheck=1
gpgkey=https://yum.dockerproject.org/gpg
EOF

yum -y install docker-engine

if [ ! -f "/etc/systemd/system/docker.service.d/kolla.conf" ]; then

mkdir -p /etc/systemd/system/docker.service.d

tee /etc/systemd/system/docker.service.d/kolla.conf <<-'EOF'
[Service]
MountFlags=shared
EOF

fi

systemctl daemon-reload
systemctl restart docker

# Enable ntp.

yum -y install ntp

systemctl enable ntpd.service
systemctl start ntpd.service

# Ensure libvirtd is not running.
virsh=`which virsh || true`
if [ -n "$virsh" ]; then
    systemctl stop libvirtd.service
    systemctl disable libvirtd.service
fi

# Get kolla.

cd /tmp
git clone https://git.openstack.org/openstack/kolla
cd kolla

# Make a virtualenv for kolla to run in.

virtualenv .venv
source .venv/bin/activate
pip install pip --upgrade

# Install needed kolla prerequisites/dependencies.

pip install 'ansible==1.9.6'
pip install -r requirements.txt -r test-requirements.txt

# Install kolla itself.

pip install .

# Now build.

kolla-build --type source
