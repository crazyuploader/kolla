#!/usr/bin/env bash
function runpost() {
    systemctl stop firewalld
}

#
# Install and configure docker so it just works. Nothing fancy here.
#

function bootstrapdocker() {
    yum install -y http://mirror.nl.leaseweb.net/epel/7/x86_64/e/epel-release-7-5.noarch.rpm
    yum install -y MySQL-python vim-enhanced python-pip && yum clean all
    pip install docker-py

    wget -q https://get.docker.com/builds/Linux/x86_64/docker-1.7.1 -O /usr/bin/docker
    chmod +x /usr/bin/docker

    # We abuse the legacy /etc/rc.local to make sure docker is launched like we
    # want it.
    cat > /etc/rc.local <<EOF
#!/bin/bash
#mount -t tmpfs -o uid=0,gid=0,mode=0755 cgroup /sys/fs/cgroup
/usr/bin/docker --registry-mirror=http://operator:5000 -d &
sleep 1
chmod 666 /var/run/docker.sock
EOF
    chmod +x /etc/rc.d/rc.local
    /etc/rc.local

    runpost
}

#
# The operator gets some extra packages/tools since we use that as our primary
# base of operations.
#

function bootstrapoperator() {
    yum install -y http://mirror.nl.leaseweb.net/epel/7/x86_64/e/epel-release-7-5.noarch.rpm
    yum install -y vim-enhanced git mariadb python-pip python-devel gcc && yum clean all

    su - vagrant sh -c "git clone https://github.com/stackforge/kolla.git ~/kolla"

    pip install --upgrade -r ~vagrant/kolla/requirements.txt
    pip install --upgrade ansible

    # Make sure Ansible uses scp.
    cat > ~vagrant/.ansible.cfg <<EOF
[ssh_connection]
scp_if_ssh=True
EOF
    chown vagrant: ~vagrant/.ansible.cfg

    bootstrapdocker

    # Launch a local registry-mirror (cache) to speed up pulling images.
    docker run -d \
      --name registrymirror \
      --restart=always \
      -p 5000:5000 \
      -e STANDALONE=false \
      -e MIRROR_SOURCE=https://registry-1.docker.io \
      -e MIRROR_SOURCE_INDEX=https://index.docker.io \
      registry:2
}

case "$1" in
    operator)
        echo Running operator bootstrap
        bootstrapoperator
        reboot
    ;;
    support)
        echo Running support bootstrap
	bootstrapdocker
        reboot
    ;;
    compute)
        echo Running compute bootstrap
	bootstrapdocker
        reboot
    ;;
    *)
        echo "Usage: $0 {operator|compute|support}"
        exit
esac

