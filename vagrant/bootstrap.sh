#!/usr/bin/env bash
#
# Bootstrap script to configure all nodes.
#

export DOCKERVERSION=1.7.1

export http_proxy=
export https_proxy=

# Install common packages and do some prepwork.
function prepwork() {
    systemctl stop firewalld
    systemctl disable firewalld

    # This removes the fqdn from /etc/hosts's 127.0.0.1. This name.local will
    # resolve to the public IP instead of localhost.
    sed -i -r "s/^(127\.0\.0\.1\s+)(.*) `hostname` (.+)/\1 \3/" /etc/hosts

    yum install -y http://mirror.nl.leaseweb.net/epel/7/x86_64/e/epel-release-7-5.noarch.rpm
    yum install -y MySQL-python vim-enhanced python-pip python-devel gcc openssl-devel libffi-devel libxml2-devel libxslt-devel && yum clean all
    pip install --upgrade docker-py shade
}

# Install and configure a quick&dirty docker daemon.
function installdocker() {
    # Allow for an externally supplied docker binary.
    if [ -f "/data/docker" ]; then
        cp /vagrant/docker /usr/bin/docker
    else
        wget -q https://get.docker.com/builds/Linux/x86_64/docker-${DOCKERVERSION} -O /usr/bin/docker
    fi
    chmod +x /usr/bin/docker

    # We abuse the legacy /etc/rc.local to make sure docker is launched like we
    # want it.
    cat > /etc/rc.local <<EOF
#!/bin/bash
/usr/bin/docker --insecure-registry operator.local:5000 --registry-mirror=http://operator.local:5000 -d &
sleep 1
chmod 666 /var/run/docker.sock
EOF
    chmod +x /etc/rc.d/rc.local
    /etc/rc.local
}

# Configure the operator node and install some additional packages.
function configureoperator() {
    yum install -y git mariadb && yum clean all
    pip install -r ~vagrant/kolla/requirements.txt
    pip install --upgrade ansible python-openstackclient

    su - vagrant sh -c "https_proxy=$https_proxy git clone https://github.com/stackforge/kolla.git ~/kolla"
    if [ "$http_proxy" = "" ]; then
        su - vagrant sh -c "echo BUILDFLAGS=\\\"--build-env=http_proxy=$http_proxy --build-env=https_proxy=$https_proxy\\\" > ~/kolla/.buildconf"
    fi

    ln -s ~vagrant/kolla/etc/kolla/ /etc/kolla
    ln -s ~vagrant/kolla/etc/kolla/ /usr/share/kolla

    # Make sure Ansible uses scp.
    cat > ~vagrant/.ansible.cfg <<EOF
[defaults]
forks=100

[ssh_connection]
scp_if_ssh=True
EOF
    chown vagrant: ~vagrant/.ansible.cfg

    # The openrc file.
    cat > ./openrc <<EOF
export OS_AUTH_URL="http://support01.local:35357/v2.0"
export OS_USERNAME=admin
export OS_PASSWORD=password
export OS_TENANT_NAME=admin
export OS_VOLUME_API_VERSION=2
EOF

    # Quick&dirty helper script to push images to the local registry's lokolla
    # namespace.
    cat > ~vagrant/tag-and-push.sh <<EOF
for image in \$(docker images|awk '/^kollaglue/ {print \$1}'); do
    docker tag \$image operator.local:5000/lokolla/\${image#kollaglue/}:latest
    docker push operator.local:5000/lokolla/\${image#kollaglue/}:latest
done
EOF
    chmod +x ~/tag-and-push.sh

    chown vagrant: ~/openrc ~/tag-and-push.sh

    # Launch a local registry (and mirror) to speed up pulling images.
    # 0.9.1 is actually the _latest_ tag.
    docker run -d \
        --name registry \
        --restart=always \
        -p 5000:5000 \
        -e STANDALONE=True \
        -e MIRROR_SOURCE=https://registry-1.docker.io \
        -e MIRROR_SOURCE_INDEX=https://index.docker.io \
        -e STORAGE_PATH=/var/lib/registry \
        -v /data/host/registry-storage:/var/lib/registry \
        registry:0.9.1
}

prepwork
installdocker

if [ "$1" = "operator" ]; then
    configureoperator
fi
