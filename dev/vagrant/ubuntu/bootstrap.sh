#!/bin/bash

registry=operator.local
registry_port=4000

install_ansible() {
  echo "Installating Ansible"
  apt-get install -y software-properties-common
  apt-add-repository -y ppa:ansible/ansible
  apt-get update
  apt-get install -y ansible=1.9.4*
  cat >/root/.ansible.cfg <<-EOF
[defaults]
forks=100

[ssh_connection]
scp_if_ssh=True
EOF
}

install_docker() {
  echo "Installing Docker"
  apt-key adv --keyserver hkp://pgp.mit.edu:80 --recv-keys 58118E89F3A912897C070ADBF76221572C52609D
  echo "deb https://apt.dockerproject.org/repo ubuntu-trusty main" > /etc/apt/sources.list.d/docker.list
  apt-get update
  apt-get install -y  docker-engine=1.8.2*
  sed -i -r "s,^[# ]*DOCKER_OPTS=.+$,DOCKER_OPTS=\"--insecure-registry $registry:$registry_port\"," /etc/default/docker
}

install_python_deps() {
  echo "Installing Python"
  # Python
  apt-get install -y python-dev python-pip libffi-dev libssl-dev
  pip install docker-py==1.2.3
}

install_ntp() {
  echo "Installing NTP"
  # NTP
  apt-get install -y ntp
}

create_registry() {
  echo "Creating Docker Registry"
  docker run -d \
            --name registry \
            --restart=always \
            -p 4000:5000 \
            -e STANDALONE=True \
            -e MIRROR_SOURCE=https://registry-1.docker.io \
            -e MIRROR_SOURCE_INDEX=https://index.docker.io \
            -e STORAGE_PATH=/var/lib/registry \
            -v /data/host/registry-storage:/var/lib/registry \
            registry:2
}

configure_kolla() {
  echo "Configuring Kolla"
  pip install -r /usr/local/kolla/requirements.txt
}

echo "Kernel version $(uname -r)"
if [[ $(uname -r) != *"3.19"* ]]
then
  echo "Going to update kernel image"
  apt-get update
  apt-get install -y linux-image-generic-lts-vivid
  # VM needs to be rebooted for docker to pickup the changes
  echo "Rebooting for kernel changes"
  echo "After reboot re-run vagrant reload --provision to finish provising the box"
  reboot
  sleep 3
fi

if ! type "ansible" ; then
  install_ansible
fi

if ! type "docker" ; then
  install_docker
fi

if ! type "ntpd" ; then
  install_ntp
fi

if ! type "pip" ; then
  install_python_deps
fi

create_registry
configure_kolla

