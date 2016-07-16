.. _setup-host-ubuntu:

===================
Setup Host - Ubuntu
===================

Setup a Ubuntu host before for running Kolla.

Install Dependencies
====================

Where Docker is used it is recommended to use the latest available LTS kernel.
The latest LTS kernel available is the wily kernel (version 4.2). While all
kernels should work for Docker, some older kernels may have issues with some of
the different Docker backends such as AUFS and OverlayFS. In order to update
kernel in Ubuntu 14.04 LTS to 4.2, run:

::

    apt-get install linux-image-generic-lts-wily

.. WARNING::
   Operators performing an evaluation or deployment should use a stable
   branch.  Operators performing development (or developers) should use
   master.

.. NOTE:: Install is *very* sensitive about version of components. Please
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


Dependencies for the master branch are:

=====================   ===========  ===========  =========================
Component               Min Version  Max Version  Comment
=====================   ===========  ===========  =========================
Ansible                 2.0.0        none         On deployment host
Docker                  1.10.0       none         On target nodes
Docker Python           1.6.0        none         On target nodes
Python Jinja2           2.8.0        none         On deployment host
=====================   ===========  ===========  =========================

Make sure the ``pip`` package manager is installed and upgraded to latest
before proceeding:

::

   yum install epel-release
   yum install python-pip

   # Upgrade pip and check version
   pip install -U pip
   pip -V

Docker
------

Since Docker is required to build images as well as be present on all deployed
targets, the Kolla community recommends installing the official Docker, Inc.
packaged version of Docker for maximum stability and compatibility. Follow
Docker's setup guide https://docs.docker.com/engine/installation/linux/ubuntulinux/ .

Please note that Kolla releases are not in sync with Docker in any way, so some
things could stop working with new version. The latest release of Kolla is
tested to work with ``docker-engine >= 1.10.0``. To check your Docker version
run this command:

::

    docker --version

To allow for mount propogation within the containers, the host's directory
``/run`` needs to be a shared mount. You can also add it to ``/etc/rc.local``
to run upon startup.

::

    mount --make-shared /run

.. NOTE:: If CentOS/Fedora/Oraclelinux container images are built on an Ubuntu
  host, the backend storage driver must not be AUFS (see the known issues in
  :doc:`image-building`).

.. NOTE:: On Ubuntu 16.04, please uninstall ``lxd`` and ``lxc`` packages. (issue
  with cgroup mounts, mounts exponentially increasing when restarting container).

On the target hosts you also need an updated version of the Docker python
libraries:

.. NOTE:: The old docker-python is obsoleted by python-docker-py.

using ``pip`` to install a latest version:

::

    pip install -U docker-py

NTP
---

OpenStack, RabbitMQ, and Ceph require all hosts to have matching times to
ensure proper message delivery. In the case of Ceph, it will complain if the
hosts differ by more than 0.05 seconds. Some OpenStack services have timers as
low as 2 seconds by default. For these reasons it is highly recommended to
setup an NTP service of some kind. While ``ntpd`` will achieve more accurate
time for the deployment if the NTP servers are running in the local deployment
environment, `chrony <http://chrony.tuxfamily.org>`_ is more accurate when
syncing the time across a WAN connection. When running Ceph it is recommended
to setup ``ntpd`` to sync time locally due to the tight time constraints.

::

    apt-get install ntp

Libvirt
-------

Libvirt is started by default on many operating systems. Please disable
``libvirt`` on any machines that will be deployment targets. Only one copy of
libvirt may be running at a time.

::

    service libvirt-bin stop
    update-rc.d libvirt-bin disable

Apparmor will sometimes prevent libvirt from working.

::

   /usr/sbin/libvirtd: error while loading shared libraries: libvirt-admin.so.0: cannot open shared object file: Permission denied

If you are seeing the libvirt container fail with the error above, disable the
libvirt profile.

::

   apparmor_parser -R /etc/apparmor.d/usr.sbin.libvirtd

Ansible
-------

Kolla deploys OpenStack using `Ansible <http://www.ansible.com>`__. Install
Ansible from distribution packaging if the distro packaging has recommended
version available.

Some implemented distro versions of Ansible are too old to use distro
packaging. It is recommended to use pip to install Ansible >2.0.

::

    pip install -U ansible

If there is an available version of Ansible that meets Kolla's version
requirements it can be installed by:

::

    apt-get install ansible


Install Python Clients
======================

On the system where the OpenStack CLI/Python code is run, the Kolla community
recommends installing the OpenStack python clients if they are not installed.
This could be a completely different machine then the deployment host or
deployment targets. The following requirements are needed to build the
client code::

   apt-get install python-dev libffi-dev libssl-dev gcc

To install with ``pip`` do::

    pip install -U python-openstackclient

Local Registry
==============

A local registry is not required for an ``all-in-one`` installation. Check out
the :doc:`multinode` for more information on using a local registry. Otherwise,
the `Docker Hub Image Registry`_ contains all images from each of Kolla's major
releases. The latest release tag is 2.0.1 for Mitaka.

.. _Docker Hub Image Registry: https://hub.docker.com/u/kolla/
