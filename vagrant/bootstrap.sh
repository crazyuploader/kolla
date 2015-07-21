#!/usr/bin/env bash
#
# Bootstrap script to configure all nodes.
#

export DOCKERVERSION=1.7.1

# Shared tasks to run at post-stage.
function runpost() {
    systemctl disable firewalld
}

# Install common packages.
function installpackages() {
    yum install -y http://mirror.nl.leaseweb.net/epel/7/x86_64/e/epel-release-7-5.noarch.rpm
    yum install -y MySQL-python vim-enhanced python-pip python-devel gcc openssl-devel libffi-devel libxml2-devel libxslt-devel && yum clean all
    pip install --upgrade docker-py shade
}

# Install and configure a quick&dirty docker daemon.
function installdocker() {
    wget -q https://get.docker.com/builds/Linux/x86_64/docker-${DOCKERVERSION} -O /usr/bin/docker
    chmod +x /usr/bin/docker

    # We abuse the legacy /etc/rc.local to make sure docker is launched like we
    # want it.
    cat > /etc/rc.local <<EOF
#!/bin/bash
/usr/bin/docker --insecure-registry=https://operator:5000 --registry-mirror=http://operator:5000 -d &
sleep 1
chmod 666 /var/run/docker.sock
EOF
    chmod +x /etc/rc.d/rc.local
    /etc/rc.local
}

# Configure the operator node and install some additional packages.
function configureoperator() {
    yum install -y git mariadb && yum clean all
    pip install --upgrade -r ~vagrant/kolla/requirements.txt
    pip install --upgrade ansible python-openstackclient

    su - vagrant sh -c "git clone https://github.com/stackforge/kolla.git ~/kolla"
    ln -s ~vagrant/kolla/etc/kolla/ /etc/kolla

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
export OS_AUTH_URL="http://support01:35357/v2.0"
export OS_USERNAME=admin
export OS_PASSWORD=password
export OS_TENANT_NAME=admin
export OS_VOLUME_API_VERSION=2
EOF

    # Launch a local registry (and cache) to speed up pulling images.
    # 0.9.1 is actually the _latest_ tag.
    docker run -d \
      --name registry \
      --restart=always \
      -p 5000:5000 \
      -e STANDALONE=false \
      -e MIRROR_SOURCE=https://registry-1.docker.io \
      -e MIRROR_SOURCE_INDEX=https://index.docker.io \
      -e STORAGE_PATH=/var/lib/registry \
      -v /vagrant/registry-storage:/var/lib/registry \
      registry:0.9.1
}

case "$1" in
    operator)
        echo Processing operator node
        installdocker
        installpackages
        configureoperator
        runpost
        reboot
    ;;
    support)
        echo Processing support node
        installdocker
        installpackages
        runpost
        reboot
    ;;
    compute)
        echo Processing compute node
        installdocker
        installpackages
        runpost
        reboot
    ;;
    *)
        echo "Usage: $0 {operator|compute|support}"
        exit
esac

