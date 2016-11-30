.. singlenode-deployment-operator:

==========================================
Single-node deployment guide for operators
==========================================

This guide provides step by step instructions to deploy OpenStack using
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

This guide recommends using a bare metal server or a virtual machine. Follow
the instructions in this document to get started with deploying OpenStack on
bare metal or a virtual machine with Kolla.

If developing Kolla on a system that provides VirtualBox or Libvirt in addition
to Vagrant, use the Vagrant virtual environment documented in
:doc:`vagrant-dev-env`.

Prerequisites
=============

Verify the state of network interfaces. If you are using a VM spawned on
OpenStack as the host machine, the state of the second interface will be DOWN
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

Kolla builds images which are used by Kolla-Ansible to deploy OpenStack. The
deployment is tested on CentOS, Oracle Linux and Ubuntu as both container OS
platforms and bare metal deployment targets.

Fedora: The deployment will not run on Fedora 22 and later as a bare metal
deployment target. These distributions compress kernel modules with the .xz
compressed format. The guestfs system in the CentOS family of containers cannot
read these images because a dependent package supermin in CentOS needs to be
updated to add .xz compressed format support.

Ubuntu: For Ubuntu based systems where Docker is used it is recommended to use
the latest available LTS kernel. The latest LTS kernel available is the wily
kernel (version 4.2). While all kernels should work for Docker, some older
kernels may have issues with some of the different Docker back ends such as
AUFS and OverlayFS. In order to update kernel in Ubuntu 14.04 LTS to 4.2, run:

::

    apt-get install linux-image-generic-lts-wily

.. note:: Install is *very* sensitive about version of components. Please
   review carefully because default Operating System repos are likely out of
   date.

Dependencies for the stable branch are:

=====================   ===========  ===========  =========================
Component               Min Version  Max Version  Comment
=====================   ===========  ===========  =========================
Ansible                 1.9.4        < 2.0.0      On deployment host
Docker                  1.10.0       none         On target nodes
Docker Python           1.6.0        none         On target nodes
Python Jinja2           2.6.0        none         On deployment host
=====================   ===========  ===========  =========================

Make sure the ``pip`` package manager is installed and upgraded to the latest
before proceeding:

::

    #CentOS
    yum install epel-release
    yum install python-pip
    pip install -U pip

    #Ubuntu
    apt-get update
    apt-get install -y python-pip
    pip install -U pip

Install dependencies needed to build the code with ``pip`` package manager.

::

    #CentOS
    yum install python-devel libffi-devel gcc openssl-devel

    #Ubuntu
    apt-get install -y python-dev libffi-dev gcc libssl-dev

Kolla-Ansible deploys OpenStack using `Ansible <http://www.ansible.com>`__. Many DEB
based systems do not meet Kolla's Ansible version requirements.

It is recommended to use pip to install Ansible >2.0. Ansible >2.0 may be
installed using.

::

    pip install ansible

.. WARNING::
   Kolla uses PBR in its implementation. PBR provides version information
   to Kolla about the package in use. This information is later used when
   building images to specify the Docker tag used in the image built. When
   installing the Kolla package via pip, PBR will always use the PBR version
   information. When obtaining a copy of the software via git, PBR will use
   the git version information, but **ONLY** if Kolla has not been pip
   installed via the pip package manager. This is why there is an operator
   workflow and a developer workflow.

Install required python clients
===============================

On the system where the OpenStack CLI/Python code is run, the Kolla community
recommends installing the OpenStack python clients if they are not installed.
This could be a completely different machine then the deployment host or
deployment targets.

::

    pip install python-novaclient
    pip install python-neutronclient
    pip install python-openstackclient

Additional steps for upstart and other non-systemd distros
==========================================================

For Ubuntu 14.04 which uses upstart and other non-systemd distros, run the
following.

::

    mount --make-shared /run
    mount --make-shared /var/lib/nova/mnt
    If /var/lib/nova/mnt is not partitioned, can do below work around

    mkdir -p /var/lib/nova/mnt /var/lib/nova/mnt1
    mount --bind /var/lib/nova/mnt1 /var/lib/nova/mnt
    mount --make-shared /var/lib/nova/mnt

For mounting /run and /var/lib/nova/mnt as shared upon startup, edit
/etc/rc.local to add the following.

::

    mount --make-shared /run
    mount --make-shared /var/lib/nova/mnt

.. note::

    If centos/fedora/oraclelinux container images are built on an Ubuntu host,
    the back-end storage driver must not be AUFS (see the known issues in
    Building Container Images). Note On ubuntu 16.04, please uninstall lxd and
    lxc packages. (issue with cgroup mounts, mounts exponentially increasing
    when restarting container).

Install Kolla
=============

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
current directory.

::

   #CentOS
   cp /usr/share/kolla/ansible/inventory/* .

   #Ubuntu
   cp /usr/local/share/kolla/ansible/inventory/* .

Edit the ``~/all-in-one`` inventory file to add the following lines after the
configuration of initial groups.

::

    [baremetal:children]
    control

Automatic host bootstrap
========================

Edit the ``/etc/kolla/globals.yml`` file to configure interfaces.

::

    network_interface: “ens3”
    neutron_external_interface: “ens4"

Generate passwords. This will populate all empty fields in the
``/etc/kolla/passwords.yml`` file using randomly generated values to secure the
deployment. Optionally, the passwords may be populated in the file by hand.

::

    kolla-genpwd

To quickly prepare hosts, playbook bootstrap-servers can be used.This is an
Ansible playbook which works on Ubuntu 14.04, 16.04 and CentOS 7 hosts to
install and prepare the cluster for OpenStack installation. This also installs
Docker on the hosts.

::

    kolla-ansible -i <<inventory file>> bootstrap-servers

Pull container images
=====================

Edit the file ``/etc/systemd/system/docker.service.d/kolla.conf`` to include
the MTU size to be used for Docker containers.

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

   Verify that the MountFlags parameter is configured as shared. If you do not
   set the MountFlags option correctly then kolla-ansible will fail to deploy the
   neutron-dhcp-agent container and throws APIError/HTTPError.  Restart Docker.

Restart Docker and ensure that Docker is running.

::

    systemctl daemon-reload
    systemctl restart docker

The Kolla community builds and pushes tested images for each tagged release of
Kolla.  Pull required images with appropriate tags.

::

    kolla-ansible pull

View the images.

::

    docker images

Deploy kolla
============

Kolla-Ansible is used to deploy containers by using images built by Kolla.There
are two methods of deployment: *all-in-one* and *multinode*.  The *all-in-one*
deployment installs all OpenStack services on a single host.  In the
*multinode* deployment, OpenStack services can be run on specific hosts.  This
documentation describes deploying an *all-in-one* setup.To setup *multinode*
see the :doc:`multinode`.

All variables for the environment can be specified in the files:
``/etc/kolla/globals.yml`` and ``/etc/kolla/passwords.yml``.

Edit the ``/etc/kolla/globals.yml`` file to modify the dafault environment
variables.  The default for ``kolla_base_distro`` is ``centos`` and for
``kolla_install_type`` is ``binary``. The kolla_base_distro can be modified to
ubuntu/oraclelinux if desired.The ``kolla_install_tupe`` can be modified to
source if desired.

::

    kolla_base_distro: “ubuntu"
    kolla_install_type: "source"
    kolla_internal_vip_address: “192.168.137.79”

.. note::

    The kolla_internal_vip_address must be unique and should belong to the same
    network to which the first network interface belongs to.

.. note::

    The kolla_base_distro and kolla_install_type should be same as base and
    install_type of the images pulled.

The ``network_interface`` variable is the interface to which Kolla binds API
services. For example, when starting Mariadb, it will bind to the IP on the
interface list in the ``network_interface`` variable.

::

    network_interface: "ens3"

The ``neutron_external_interface`` variable is the interface that will be used
for the external bridge in Neutron. Without this bridge the deployment instance
traffic will be unable to access the rest of the Internet.

::

    neutron_external_interface: "ens4"

In case of deployment using the _nested_ environment (eg. Using Virtualbox
VM’s, KVM VM’s), verify if your compute node supports hardware acceleration for
virtual machines by executing the following command in the *compute node*.

::

    egrep -c '(vmx|svm)' /proc/cpuinfo

If this command returns a value of **zero**, your compute node does not support
hardware acceleration and you **must** configure libvirt to use **QEMU**
instead of KVM. Create a file /etc/kolla/config/nova/nova-compute.conf and add
the content shown below.

::

    mkdir /etc/kolla/config/nova
    cat << EOF > /etc/kolla/config/nova/nova-compute.conf
    [libvirt]
    virt_type=qemu
    EOF

For *all-in-one* deployments, the following commands can be run. These will
setup all of the containers on the localhost. These commands will be
wrapped in the kolla-script in the future.

.. note:: Even for all-in-one installs it is possible to use the Docker
   registry for deployment, although not strictly required.

First, validate that the deployment targets are in a state where Kolla may
deploy to them. Provide the correct path to inventory file in the following
commands.

::

    kolla-ansible prechecks -i /path/to/all-in-one

Deploy OpenStack.

::

    kolla-ansible deploy -i /path/to/all-in-one

View the containers deployed.

::

    docker ps -a

Generate the ``admin-openrc.sh`` file. The file will be created in
``/etc/kolla/`` directory.

::

    kolla-ansible post-deploy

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

.. note::

    Different hardware results in varying deployment times.

After successful deployment of OpenStack, the Horizon dashboard will be
available by entering IP address or hostname from kolla_external_fqdn, or
kolla_internal_fqdn. If these variables were not set during deploy they default
to kolla_internal_vip_address.

.. _Docker Hub Image Registry: https://hub.docker.com/u/kolla/
.. _launchpad bug: https://bugs.launchpad.net/kolla/+filebug
