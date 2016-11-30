==========================================
Single-node deployment using Kolla-ansible
==========================================

This guide provides step by step instructions to deploy Openstack using
kolla-ansible for operators.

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

Install kolla using pip.

::

    pip install kolla

Copy the configuration files globals.yml and passwords.yml to /etc directory.

::

    #CentOS
    cp -r /usr/share/kolla/etc_examples/kolla /etc/kolla/

    #Ubuntu
    cp -r /usr/local/share/kolla/etc_examples/kolla /etc/kolla/

The inventory files (all-in-one and multinode) are loacted in
/usr/local/share/kolla/ansible/inventory. Copy the configuration files to the
home directory.

::

   #CentOS
   cp /usr/share/kolla/ansible/inventory/* ~/

   #Ubuntu
   cp /usr/local/share/kolla/ansible/inventory/* ~/

Edit the ``~/all-in-one`` inventory file to add the following lines after the
configuration of initial groups.

::

    [baremetal:children]
    control

Automatic host bootstrap
========================

To quickly prepare hosts for Kolla, playbook bootstrap-servers can be used.
This is an Ansible playbook which works on Ubuntu 14.04, 16.04 and CentOS 7
hosts to install and prepare cluster for Kolla installation.

Edit the ``/etc/kolla/globals.yml`` file to configure interfaces.

::

    network_interface: “ens3”
    neutron_external_interface: “ens4"

Generate passwords. This will populate all empty fields in the
``/etc/kolla/passwords.yml`` file using randomly generated values to secure the
deployment.

::

    kolla-genpwd

Use bootstrap-servers to quickly prepare hosts for kolla.

::

    kolla-ansible -i ~/all-in-one bootstrap-servers

Prepare the host machine for building images
============================================

Generate the ``kolla-build.conf``. The build configuration is designed to hold
advanced customizations when building containers.

::

    mkdir ~/etc
    mkdir ~/etc/kolla

    #centOS
    CONFIG=/usr/share/kolla/etc_examples/oslo-config-generator/kolla-build.conf
    oslo-config-generator --config-file $CONFIG

    #ubuntu
    CONFIG=/usr/local/share/kolla/etc_examples/oslo-config-generator/kolla-build.conf
    oslo-config-generator --config-file $CONFIG

The location of the generated configuration file is
``~/etc/kolla/kolla-build.conf``. It can be coped to ``/etc/kolla``.

::

    cp ~/etc/kolla/kolla-build.conf /etc/kolla/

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

.. note::

   In order to avoid the neutron-dhcp-agent container from failing,
   'MountFlags' should be 'shared'.

Restart Docker.

::

    systemctl daemon-reload
    systemctl restart docker

Build container images
======================

Build the docker images.

::

    kolla-build -p default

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

Deploy the containers using ansible playbook.

::

    kolla-ansible deploy -i ~/all-in-one

View the containers deployed.

::

    docker ps -a

Generate the ``admin-openrc.sh`` file. The file will be created in
``/etc/kolla/`` directory.

::

    kolla-ansible post-deploy

Install required python clients.

::

    pip install python-novaclient
    pip install python-neutronclient
    pip install python-openstackclient

To test your deployment, run the following commands to initialize the network
with a glance image and neutron networks.

::

    source /etc/kolla/admin-openrc.sh

    #centOS
    cd /usr/share/kolla
    ./init-runonce

    #ubuntu
    cd /usr/local/share/kolla
    ./init-runonce
