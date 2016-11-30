==========================================
Single-node deployment using Kolla-ansible
==========================================

This guide provides step by step instructions to deploy Openstack using
kolla-ansible.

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

This guide recommends using an Ubuntu Virtual Machine.

.. note::

    Instructions for other operating systems will be added in the future.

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

If the second interface does not have an IP address, use dhclient to configure
an IP address on the second interface using DHCP.

::

    dhclient -r ens4
    dhclient ens4

Install dependencies
====================

Install pip and update pip.

::

    apt-get update
    apt-get install -y python-pip
    pip install -U pip

Install dependencies needed to build the code with pip package manager.

::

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

    The MTU size should be lesser than the MTU size allowed on the
    network interfaces of the host machine.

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

Edit the ``/etc/kolla/globals.yml`` file to reflect the following changes.

::

    kolla_base_distro: “ubuntu"
    kolla_install_type: "source"
    kolla_internal_vip_address: “192.168.137.79”
    network_interface: “ens3”
    neutron_external_interface: “ens4"


.. note::

    The kolla_internal_vip_address must be unique and should belong to the same
    network to which the first network interface (ens3) belongs to.

.. note::

    The kolla_base_distro and kolla_install_type should be same as base and install_type specified in the kolla-build.conf.

Use bootstrap-servers to quickly prepare host machine

::

    cd ~/kolla-ansible
    tools/kolla-ansible -i ~/all-in-one bootstrap-servers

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

To test your deployment, run the following commands to initialize the network
with a glance image and neutron networks.

::

    cd ~/kolla-ansible
    source /etc/kolla/admin-openrc.sh
    apt-install -y python-novaclient
    apt-install -y python-neutronclient
    apt-install -y python-openstackclient
    tools/init-runonce
