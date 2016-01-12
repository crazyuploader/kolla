#!/bin/bash

set -o xtrace
set -o errexit

function setup_disk {
    sudo dd if=/dev/zero of=/swapfile bs=1M count=4096
    sudo chmod 0600 /swapfile
    sudo mkswap /swapfile
    sudo /sbin/swapon /swapfile

    if [[ $(hostname | grep rax) ]]; then
        export DEV="xvde"
    else
        export DEV="vdb"
    fi

    sudo umount /dev/${DEV} || true
    sudo fallocate -l 10G /docker
    losetup -f /docker
    DEV=$(losetup -a | awk -F: '/\/docker/ {print $1}')

    # Setup backing disk for use with Docker. This is to ensure we use the ephemeral
    # disk provided to the build instance. It ensures the correct disk and storage
    # driver are used for Docker. It is recommend to use the thin provisioning
    # driver. https://github.com/docker/docker/blob/master/man/docker.1.md
    sudo parted ${DEV} -s -- mklabel msdos mkpart pri 1 -1
    # Figure out the path to the partitioned device
    PARTDEV=$(ls "${DEV}"* | egrep "${DEV}p?1")
    sudo pvcreate ${PARTDEV}
    sudo vgcreate kolla01 ${PARTDEV}
    sudo lvcreate -n thin01 --extents 96%FREE kolla01
    sudo lvcreate -n thin01meta --extents 100%FREE kolla01
    yes | sudo lvconvert --type thin-pool --poolmetadata kolla01/thin01meta kolla01/thin01
}

# (SamYaple)TODO: Remove the path overriding
export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

cat | sudo tee /etc/yum.repos.d/docker.repo << EOF
[docker]
name=Docker Main Repository
baseurl=https://yum.dockerproject.org/repo/main/centos/7
enabled=1
gpgcheck=1
gpgkey=https://yum.dockerproject.org/gpg
EOF

sudo yum install -y libffi-devel openssl-devel docker-engine xfsprogs

setup_disk

# Setup Docker
sudo sed -i -r 's,(ExecStart)=(.+),\1=/usr/bin/docker daemon --storage-driver devicemapper --storage-opt dm.fs=xfs --storage-opt dm.thinpooldev=kolla01-thin01 --storage-opt dm.use_deferred_removal=true,' /usr/lib/systemd/system/docker.service
sudo systemctl daemon-reload

sudo systemctl start docker
sudo docker info

# disable ipv6 until we're sure routes to fedora mirrors work properly
sudo sh -c 'echo "net.ipv6.conf.all.disable_ipv6 = 1" >> /etc/sysctl.conf'
sudo /usr/sbin/sysctl -p

echo "Completed $0."
