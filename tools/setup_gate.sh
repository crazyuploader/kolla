#!/bin/bash

set -o xtrace
set -o errexit

# Enable unbuffered output for Ansible in Jenkins.
export PYTHONUNBUFFERED=1

source /etc/nodepool/provider

NODEPOOL_MIRROR_HOST=${NODEPOOL_MIRROR_HOST:-mirror.$NODEPOOL_REGION.$NODEPOOL_CLOUD.openstack.org}
NODEPOOL_MIRROR_HOST=$(echo $NODEPOOL_MIRROR_HOST|tr '[:upper:]' '[:lower:]')
NODEPOOL_PYPI_MIRROR=${NODEPOOL_PYPI_MIRROR:-http://$NODEPOOL_MIRROR_HOST/pypi/simple}

# Just for mandre :)
if [[ ! -f /etc/sudoers.d/jenkins ]]; then
    echo "jenkins ALL=(:docker) NOPASSWD: ALL" | sudo tee /etc/sudoers.d/jenkins
fi

function setup_config {
    # generate the config
    tox -e genconfig
    # Copy configs
    sudo cp -a etc/kolla /etc/
    # Generate passwords
    sudo tools/generate_passwords.py

    # Use Infra provided pypi.
    # Wheel package mirror may be not compatible. So do not enable it.
    PIP_CONF=$(mktemp)
    cat > "${PIP_CONF}" <<EOF
[global]
timeout = 60
index-url = $NODEPOOL_PYPI_MIRROR
trusted-host = $NODEPOOL_MIRROR_HOST
EOF
    CENTOS_CEPH_REPO=$(mktemp)
    cat > "${CENTOS_CEPH_REPO}" <<EOF
[centos-ceph-hammer]
name=CentOS-\$releasever - Ceph Hammer
baseurl=http://$NODEPOOL_MIRROR_HOST/centos/\$releasever/storage/\$basearch/ceph-hammer/
gpgcheck=1
enabled=1
gpgkey=file:///etc/pki/rpm-gpg/RPM-GPG-KEY-CentOS-SIG-Storage
EOF

    ORACLELINUX_EXTRAS_REPO=$(mktemp)
    cat > "${ORACLELINUX_EXTRAS_REPO}" <<EOF
[extras]
name=CentOS-\$releasever - Extras
baseurl=http://$NODEPOOL_MIRROR_HOST/centos/7/extras/\$basearch/
gpgcheck=1
gpgkey=http://mirror.centos.org/centos/RPM-GPG-KEY-CentOS-7
EOF

    UBUNTU_SOURCES_LIST=$(mktemp)
    cat > "${UBUNTU_SOURCES_LIST}" <<EOF
deb http://nyc2.mirrors.digitalocean.com/mariadb/repo/10.0/ubuntu xenial main
deb http://repo.percona.com/apt xenial main
deb http://packages.elastic.co/elasticsearch/2.x/debian stable main
deb http://packages.elastic.co/kibana/4.4/debian stable main
deb http://apt.dockerproject.org/repo ubuntu-xenial main
deb https://repos.influxdata.com/ubuntu xenial stable
EOF
    [[ ! -f /etc/apt/sources.list ]] || (cat /etc/apt/sources.list >> "${UBUNTU_SOURCES_LIST}")
    [[ ! -f /etc/apt/sources.list.available.d/ceph-deb-hammer.list ]] || (cat /etc/apt/sources.list.available.d/ceph-deb-hammer.list >> "${UBUNTU_SOURCES_LIST}")
    [[ ! -f /etc/apt/sources.list.available.d/ubuntu-cloud-archive.list ]] || (cat /etc/apt/sources.list.available.d/ubuntu-cloud-archive.list >> "${UBUNTU_SOURCES_LIST}")

    TEMPLATE_OVERRIDES="/etc/kolla/template-overrides.j2"
    # NOTE(Jeffrey4l): use different a docker namespace name in case it pull image from hub.docker.io when deplying
    sed -i -e "s|^#namespace.*|namespace = lokolla|" \
        -e "s|^#template_override.*|template_override = $TEMPLATE_OVERRIDES|" \
        /etc/kolla/kolla-build.conf

    cat > "${TEMPLATE_OVERRIDES}" <<EOF
{% extends parent_template %}

{% block base_header %}
RUN echo $(base64 -w0 "${PIP_CONF}") | base64 -d > /etc/pip.conf
{% endblock %}

{% block base_footer %}
{% if base_distro == 'centos' %}
RUN echo $(base64 -w0 "/etc/yum.repos.d/CentOS-Base.repo") | base64 -d > /etc/yum.repos.d/CentOS-Base.repo \
    && echo $(base64 -w0 "/etc/yum.repos.d/epel.repo") | base64 -d > /etc/yum.repos.d/epel.repo \
    && echo $(base64 -w0 "${CENTOS_CEPH_REPO}") | base64 -d > /etc/yum.repos.d/CentOS-Ceph-Hammer.repo
{% elif base_distro == 'oraclelinux' %}
RUN echo $(base64 -w0 "${ORACLELINUX_EXTRAS_REPO}") | base64 -d > /etc/yum.repos.d/oraclelinux-extra.repo
    && echo $(base64 -w0 "/etc/yum.repos.d/epel.repo") | base64 -d > /etc/yum.repos.d/epel.repo
    && echo $(base64 -w0 "${CENTOS_CEPH_REPO}") | base64 -d > /etc/yum.repos.d/CentOS-Ceph-Hammer.repo
{% elif base_distro == 'ubuntu' %}
RUN echo $(base64 -w0 "${UBUNTU_SOURCES_LIST}") | base64 -d > /etc/apt/sources.list
{% endif %}
{% endblock %}
EOF

    rm "${PIP_CONF}"
}

function detect_distro {
    DISTRO=$(ansible all -i "localhost," -msetup -clocal | awk -F\" '/ansible_os_family/ {print $4}')
}

# NOTE(sdake): This works around broken nodepool on systems with only one
#              private interface
#              The big regex checks for IP addresses in the file
function setup_workaround_broken_nodepool {
    if [[ `grep -E -o "(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)" /etc/nodepool/node_private | wc -l` -eq 0 ]]; then
        cp /etc/nodepool/node /etc/nodepool/node_private
        cp /etc/nodepool/sub_nodes /etc/nodepool/sub_nodes_private
    fi
}

function setup_ssh {
    # Generate a new keypair that Ansible will use
    ssh-keygen -f /home/jenkins/.ssh/kolla -N ''
    cat /home/jenkins/.ssh/kolla.pub >> /home/jenkins/.ssh/authorized_keys

    # Push the public key around to all of the nodes
    for ip in $(cat /etc/nodepool/sub_nodes_private); do
        scp /home/jenkins/.ssh/kolla.pub ${ip}:/home/jenkins/.ssh/authorized_keys
        # TODO(SamYaple): Remove this root key pushing once Kolla doesn't
        # require root anymore.
        ssh ${ip} -i /home/jenkins/.ssh/kolla 'sudo mkdir -p /root/.ssh; sudo cp /home/jenkins/.ssh/* /root/.ssh/'
    done

    # From now on use the new IdentityFile for connecting to other hosts
    echo "IdentityFile /home/jenkins/.ssh/kolla" >> /home/jenkins/.ssh/config
}

function setup_inventory {
    local counter=0

    echo -e "127.0.0.1\tlocalhost" > /tmp/hosts
    for ip in $(cat /etc/nodepool/{node_private,sub_nodes_private}); do
        : $((counter++))
        # FIXME(jeffrey4l): do not set two hostnames in oneline. this is a
        # wordround fix for the rabbitmq failed when deploy on CentOS in the CI
        # gate. the ideal fix should set the hostname in setup_gate.sh script.
        # But it do not work as expect with unknown reason
        echo -e "${ip}\tnode${counter}" >> /tmp/hosts
        echo -e "${ip}\t$(ssh ${ip} hostname)" >> /tmp/hosts
        echo "node${counter}" >> ${RAW_INVENTORY}
    done

    sudo chown root: /tmp/hosts
    sudo chmod 644 /tmp/hosts
    sudo mv /tmp/hosts /etc/hosts
}

function setup_ansible {
    RAW_INVENTORY=/tmp/kolla/raw_inventory
    mkdir /tmp/kolla

    # TODO(SamYaple): Move to virtualenv
    sudo -H pip install -U "ansible>=2" "docker-py>=1.6.0" "python-openstackclient" "python-neutronclient"
    detect_distro

    setup_inventory

    # Record the running state of the environment as seen by the setup module
    ansible all -i ${RAW_INVENTORY} -m setup > /tmp/logs/ansible/initial-setup
}

function setup_node {
    ansible-playbook -i ${RAW_INVENTORY} tools/setup_nodes.yml
}

function setup_logging {
    # This directory is the directory that is copied with the devstack-logs
    # publisher. It must exist at /home/jenkins/workspace/<job-name>/logs
    mkdir logs

    # For ease of access we symlink that logs directory to a known path
    ln -s $(pwd)/logs /tmp/logs
    mkdir -p /tmp/logs/{ansible,build,kolla,kolla_configs,system_logs}
}

setup_logging
tools/dump_info.sh
setup_workaround_broken_nodepool
setup_ssh
setup_ansible
setup_node
setup_config
