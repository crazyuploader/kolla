==========================================
Single-node deployment using Kolla-ansible
==========================================

This guide provides step by step instructions to deploy Openstack using
kolla-ansible for developers.

Host machine requirements
=========================

The host machine must satisfy the following minimum requirements:

- 2 network interfaces
- 8GB main memory
- 40GB disk space

.. note::

    You must have root access to the host machine.

Recommended environment
=======================

This guide recommends using a bare metal server or a Virtual Machine.

Prerequisites
=============

Verify the state of network interfaces. If you are using a VM spawned on
Openstack as the host machine, the state of the second interface will be DOWN
on booting the VM.

::

    ip a

Bring up the second network interface if it is down.

::

    ip link set ens4 up

Verify if the second interface has an IP address.

::

    ip addr show

Install dependencies
====================

Install pip and update pip.

::

    #CentOS
    yum install epel-release
    yum install python-pip
    pip install -U pip

    #Ubuntu
    apt-get update
    apt-get install -y python-pip
    pip install -U pip

Install dependencies needed to build the code with pip package manager.

::

    #CentOS
    yum install python-devel libffi-devel gcc openssl-devel

    #Ubuntu
    apt-get install -y python-dev libffi-dev gcc libssl-dev

Install ansible.

::

    pip install ansible

Clone required repositories
===========================

Clone the kolla and kolla-ansible repositories from git.

::

    git clone https://github.com/openstack/kolla
    git clone https://github.com/openstack/kolla-ansible

Kolla-ansible holds configuration files (globals.yml and passwords.yml) in
etc/kolla.  Copy the configuration files to /etc directory.

::

    cp -r ~/kolla-ansible/etc/kolla /etc/kolla/

Kolla-ansible holds the inventory files (all-in-one and multinode) in
ansible/inventory. Copy the configuration files to the home directory.

::

   cp ~/kolla-ansible/ansible/inventory/* ~/

Automatic host bootstrap
========================

To quickly prepare hosts for Kolla, playbook bootstrap-servers can be used.
This is an Ansible playbook which works on Ubuntu 14.04, 16.04 and CentOS 7
hosts to install and prepare cluster for Kolla installation.

Edit the ``/etc/kolla/globals.yml`` file to configure interfaces.

::

    network_interface: “ens3”
    neutron_external_interface: “ens4"

Prepare the host machine for building images
============================================

Generate the ``kolla-build.conf``. The build configuration is designed to hold
advanced customizations when building containers.

::

    cd ~/kolla
    pip install tox
    tox -e genconfig

The location of the generated configuration file is
``kolla/etc/kolla/kolla-build.conf``. It can be coped to ``/etc/kolla``.

::

    cp ~/kolla/etc/kolla/kolla-build.conf /etc/kolla/

Edit the file ``/etc/kolla/kolla-build.conf`` to reflect the following changes.
The base can be ubuntu/ centos/ oraclelinux.


::

    base = ubuntu
    install_type = source

Edit the file ``/etc/systemd/system/docker.service.d/kolla.conf`` to include
the MTU size to be used for docker containers.

::

    [Service]
    MountFlags=shared
    ExecStart=
    ExecStart=/usr/bin/docker daemon \
     -H fd:// \
     --mtu 1400

.. note::

    The MTU size should be lesser than or equal to the MTU size allowed on the
    network interfaces of the host machine. If the MTU size allowed on the
    network interfaces of the host machine is 1500 then this step can be
    skipped.

Restart Docker.

::

    systemctl daemon-reload
    systemctl restart docker

Build container images
======================

Build the docker images.

::

    cd ~/kolla
    pip install -e .
    tools/build.py -p default

View the images.

::

    docker images

Deploy kolla
============

Edit the ``/etc/kolla/globals.yml`` file to reflect the following changes. The
kolla_base_distro can be ubuntu/ centos/ oraclelinux.

::

    kolla_base_distro: “ubuntu"
    kolla_install_type: "source"
    kolla_internal_vip_address: “192.168.137.79”

.. note::

    The kolla_internal_vip_address must be unique and should belong to the same
    network to which the first network interface belongs to.

.. note::

    The kolla_base_distro and kolla_install_type should be same as base and
    install_type specified in the kolla-build.conf.

Generate passwords. This will populate all empty fields in the
``/etc/kolla/passwords.yml`` file using randomly generated values to secure the
deployment.

::

    cd kolla-ansible
    tools/generate_passwords.py

Deploy the containers using ansible playbook.

::

    cd ~/kolla-ansible
    tools/kolla-ansible deploy -i ~/all-in-one

View the containers deployed.

::

    docker ps -a

Generate the ``admin-openrc.sh`` file. The file will be created in
``/etc/kolla/`` directory.

::

    cd ~/kolla-ansible
    tools/kolla-ansible post-deploy

Install required python clients.

::

    pip install python-novaclient
    pip install python-neutronclient
    pip install python-openstackclient

To test your deployment, run the following commands to initialize the network
with a glance image and neutron networks.

::

    cd ~/kolla-ansible
    source /etc/kolla/admin-openrc.sh
    tools/init-runonce
