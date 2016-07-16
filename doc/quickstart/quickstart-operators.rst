.. _quickstart-operators:

=========================
Operator Quickstart Guide
=========================

Install Kolla
=============

Install Kolla and its dependencies:

::

    pip install kolla

Depending on your platform, Kolla holds configurations files in
``/usr/share/kolla/etc_examples/kolla/`` or
``/usr/local/share/kolla/etc_examples/kolla/`` Copy the configuration files to
``/etc``:

::

    cp -r /usr/share/kolla/etc_examples/kolla /etc/

Local Registry
==============

A local registry is not required for an ``all-in-one`` installation. For
a multinode deployment, it's required and will provide a significant performance
boost. Check out the :doc:`multinode` for more information on using a local
Docker registry. Otherwise, the `Docker Hub Image Registry`_ contains all images
from each of Kolla's major releases. The latest release tag is 3.0.0 for Newton.

Pulling Container Images
========================

The Kolla community builds and pushes tested images for each tagged release of
Kolla.  Pull required images with appropriate tags:

::

   kolla-ansible pull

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

   kolla-genpwd

Modify ``/etc/kolla/globals.yml`` in an editor. Check and edit, if needed, these
parameters: ``kolla_base_distro``, ``kolla_install_type``. These parameters
should match what you used in the ``kolla-build`` command line. The defaults for
``kolla_base_distro`` is ``centos`` and for ``kolla_install_type`` is
``binary``. As an example, if the ubuntu distro and source type is desired,
please set ``globals.yml`` with these entries:

::

   kolla_base_distro: "ubuntu"
   kolla_install_type: "source"


Please specify an unused IP address in the network to act as a VIP for
``kolla_internal_vip_address``. The VIP will be used with keepalived and added
to the ``api_interface`` as specified in the ``globals.yml`` ::

   kolla_internal_vip_address: "10.10.10.254"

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

.. note:: even for all-in-one installs it is possible to use the docker
   registry for deployment, although not strictly required.

First, check that the deployment targets are in a state where Kolla may deploy
to them:

::

   kolla-ansible prechecks

Run the deployment:

::

   kolla-ansible deploy

If APIError/HTTPError is received from the neutron-dhcp-agent container,
remove the container and recreate it:

::

   docker rm -v -f neutron_dhcp_agent
   kolla-ansible deploy

In order to see all available parameters, run:

::

   kolla-ansible -h

.. _Docker Hub Image Registry: https://hub.docker.com/u/kolla/
.. _launchpad bug: https://bugs.launchpad.net/kolla/+filebug
