.. _quickstart-developers:

==========================
Developer Quickstart Guide
==========================

Install Kolla
=============

To clone the Kolla repo:

::

   git clone https://git.openstack.org/openstack/kolla

To install Kolla's Python dependencies use:

::

    pip install -r kolla/requirements.txt -r kolla/test-requirements.txt

Kolla holds configurations files in ``etc/kolla``. Copy the configuration files
to ``/etc``:

::

   cd kolla
   cp -r etc/kolla /etc/

Local Registry
==============

A local registry is not required for an ``all-in-one`` installation. For
a multinode deployment, it's required and will provide a significant performance
boost. Check out the :doc:`multinode` for more information on using a local
Docker registry. Otherwise, the `Docker Hub Image Registry`_ contains all images
from each of Kolla's major releases. The latest release tag is 3.0.0 for Newton.

Building Container Images
=========================

The Kolla community builds and pushes tested images for each tagged release of
Kolla. Developers should be running from master where it's recommended to build
images locally.

Before running the below instructions, ensure the docker daemon is running
or the build process will fail. To build images using default parameters run:

::

   cd kolla
   ./tools/build.py

By default ``build.py`` will build all containers using CentOS as the base
image and binary installation as base installation method.

Build only the required containers for a deployment:

::

   ./tools/build.py cron heka kolla-toolbox glance haproxy keystone mariadb \
   memcached neutron nova rabbitmq heat horizon haproxy

For more information about building Kolla container images, check the detailed
instruction in :doc:`image-building`.

.. _deploying-kolla:

Deploying in a VM
=================

When deploying Kolla in a VM, see if your compute node supports
hardware acceleration for virtual machines.

For this, run the follow command in **compute node**::

    $ egrep -c '(vmx|svm)' /proc/cpuinfo

If this command returns a value of **zero**, your compute node does not
support hardware acceleration and you **must** configure libvirt to use
**QEMU** instead of KVM.

For this, change the **virt_type** option in the `[libvirt]` section
of **nova-compute.conf** file inside the ``/etc/kolla/config/`` directory.

::

    [libvirt]
    virt_type=qemu

A bare metal system with Ceph takes 18 minutes to deploy. A virtual machine
deployment takes 25 minutes. These are estimates; different hardware may be
faster or slower but should be near these results.

Deploying Kolla
===============

The Kolla community provides two example methods of Kolla deploy: *all-in-one*
and *multinode*. The *all-in-one* deploy is similar to
`devstack <http://docs.openstack.org/developer/devstack/>`__ deploy which
installs all OpenStack services on a single host. In the *multinode* deploy,
OpenStack services can be run on specific hosts. This documentation only
describes deploying an *all-in-one* setup since it's simpler. To setup
*multinode* see the :doc:`multinode`.

Each method is represented as an Ansible inventory file. More information on
the Ansible inventory file can be found in the Ansible `inventory introduction
<https://docs.ansible.com/intro_inventory.html>`__.

All variables for the environment can be specified in the files:
``/etc/kolla/globals.yml`` and ``/etc/kolla/passwords.yml``.

Generate passwords for ``/etc/kolla/passwords.yml`` using the provided
``kolla-genpwd`` tool. The tool will populate all empty fields in the
``/etc/kolla/passwords.yml`` file using a psuedo-random number generator to
secure the deployment. Optionally, the passwords may be populated in
``/etc/kolla/passwords.yml`` by hand.

::

   ./tools/generate_passwords.py

Modify ``/etc/kolla/globals.yml`` in an editor. Check and edit, if needed, these
parameters: ``kolla_base_distro``, ``kolla_install_type``. These parameters
should match what you used in the ``kolla-build`` command line. The defaults for
``kolla_base_distro`` is ``centos`` and for ``kolla_install_type`` is
``binary``. As an example, if the ubuntu distro and source type is desired,
please set ``globals.yml`` with these entries:

::

   kolla_base_distro: "ubuntu"
   kolla_install_type: "source"

The ``network_interface`` variable is the interface to which Kolla binds API
services. For example, when starting up Mariadb it will bind to the IP on the
interface list in the ``network_interface`` variable. ::

   network_interface: "eth0"

The ``neutron_external_interface`` variable is the interface that will be used
for the external bridge in Neutron. Without this bridge the deployment instance
traffic will be unable to access the rest of the internal network or external
Internet. In the case of a single interface on a machine, a veth pair may be
used where one end of the veth pair is listed here and the other end is in a
bridge on the system.

::

   neutron_external_interface: "eth1"

If using a local docker registry, set the ``docker_registry`` information where
the local registry is operating on IP address 192.168.1.100 and the port 4000.

::

   docker_registry: "192.168.1.100:4000"


For *all-in-one* deploys, the following commands can be run. These will
setup all of the containers on the localhost. These commands will be
implemented in kolla-ansible in the future.

.. note:: Even for all-in-one installs it is possible to use the docker
   registry for deployment, although not strictly required.

First, check that the deployment targets are in a state where Kolla may deploy
to them:

::

   ./tools/kolla-ansible prechecks

Run the deployment:

::

    ./tools/kolla-ansible deploy

.. _Docker Hub Image Registry: https://hub.docker.com/u/kolla/
