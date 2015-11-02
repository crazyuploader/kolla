Quickstart to Deploying OpenStack using Ansible
===============================================

Evaluation and Developer Environments
-------------------------------------

Two virtualized evaluation and development environment options are
available. These options permit the evaluation of Kolla without
disrupting the host operating system.

If developing or evaluating Kolla on an OpenStack cloud environment that
supports Heat, follow the :doc:`Heat evaluation and developer environment guide <devenv-heat>`.

If developing or evaluating Kolla on a system that provides VirtualBox,
Vagrant may be used and is documented in the :doc:`Vagrant evaluation and developer environment guide <devenv-vagrant>`.

If evaluating or deploying OpenStack on bare-metal with Kolla, follow the
instructions in this document to get started.

Host machine requirements
---------------------------------

The machine minimal requirements:

- Two network interfaces.

The machine recommended requirements:

- Two network interfaces.
- More than 8gb main memory.
- At least 40gb disk space.

Installing Dependencies
-----------------------

Kolla is tested on Fedora/Ubuntu/CentOS. It should work with other OS
distributions, but some need further testing. If other OS distributions can
be verified, update this doc accordingly. For Fedora/Ubuntu, follow below
recommendations:

Fedora: Kolla will not run on Fedora 22 or later currently. Fedora 22
compresses kernel modules with the .xz compressed format. The guestfs system
in the CentOS family of containers cannot read these images because a dependent
package supermin in CentOS needs to be updated to add .xz compressed format
support.

Ubuntu: For Ubuntu based systems where Docker is used, do not use AUFS when
starting Docker daemon unless you are running the Ubuntu with 3.19 kernel or
above. AUFS requires CONFIG\_AUFS\_XATTR=y set when building the kernel. On
Ubuntu, versions prior to 3.19 did not set this flag to be compatible with
Docker. In order to update kernel in Ubuntu 14.04 LTS to 3.19, run:

::

    sudo apt-get install linux-image-generic-lts-vivid

If you unable or not wish to upgrade the kernel, the Kolla community 
recommends using a different storage backend such as btrfs when running
Docker daemon.

.. NOTE:: Install is *very* sensitive about version of components.  Please
  review carefully because default Operating System repos are likely out of
  date.

=====================   ===========  ===========  =========================
Component               Min Version  Max Version  Comment
=====================   ===========  ===========  =========================
Ansible                 1.9.3        none         On deployment host
Docker                  1.7.0        1.8.2        On target nodes
Docker Python           1.2.0        none         On target nodes
Python Jinja2           2.6.0        none         On target nodes
=====================   ===========  ===========  =========================

To install Kolla tools and Python dependencies use:

::

    git clone https://git.openstack.org/openstack/kolla
    sudo pip install kolla

Since Docker is required to build images as well as be present on all deployed
targets, the Kolla community recommends installing the Docker Inc. packaged
version of Docker for maximum stability and compatibility with the following
command:

::

    curl -sSL https://get.docker.io | bash

This command will install the most recent stable version of docker, but please
note what Kolla releases are not in sync with docker in any way, so some things
could stop working with new version. Kolla release 1.0.0-liberty tested to
work with docker 1.8.2, to check you docker version run this command:

::

    docker --version

If your version is higher than recomended, consider downgrade it using this
commands:

::

    # Centos
    yum downgrade docker-engine-1.8.2-1
    service docker-engine restart

    # Ubuntu 14.04 LTS
    sudo apt-get install docker-engine=1.8.2-0~trusty

On the system where the OpenStack CLI/Python code is run, the Kolla community
recommends installing the OpenStack python clients if they are not installed.
This could be a completely different machine then the deployment host or
deployment targets. Before installing the OpenStack python client, there are
the following requirements needed by your system:

::

   # Ubuntu
   sudo apt-get install -y python-dev python-pip libffi-dev libssl-dev

   # Fedora
   yum install -y python-devel python-pip libffi-devel openssl-devel

   # Centos
   easy_install pip
   yum install -y python-devel libffi-devel openssl-devel

To install these clients use:

::

    pip install -U python-openstackclient

OpenStack uses healthcheck timers which run off wall-clock time rather then
starting a timer and expring the timer, encoding the expiration in the message
contents. In some cases, this timer interval can be on the order of 60
seconds. For OpenStack to Operate correctly with these tight health-check
timer intervals,  the Kolla community highly recommends running the ntpd
service on all deployment targets. To install, start, and enable ntp
execute the following:

::

    # Centos
    yum -y install ntp
    chkconfig ntpd enable
    service ntpd start

    # Ubuntu
    sudo apt-get install ntp

Libvirt is started by default on many operating systems. Please disable libvirt
on any machines that will be deployment targets. Only one copy of libvirt may
be running at a time.

::

    service libvirtd disable
    service libvirtd stop

Kolla deploys OpenStack using
`Ansible <http://www.ansible.com>`__. Install Ansible from distribution
packaging if the distro packaging has 1.9.2 or greater available. Currently
Ubuntu's version of Ansible is too old to use from packaging. On RPM
based systems install from packaging using:

::

    yum -y install ansible

On DEB based systems this can be done using:

::

    apt-get install ansible

If the distro packaged version of Ansible is too old, install Ansible using
pip:

::

    pip install -U ansible

Building Container Images
--------------------------

The Kolla community does not currently generate new images for each commit
to the repository. The push time for a full image build to the docker registry
is about 5 hours on 100mbit Internet, so there are technical limitations to
using the Docker Hub registry with our current OpenStack CI/CD systems.

The Kolla community builds and pushes tested images for each tagged release of
Kolla, but if running from master, it is recommended to build images locally.
All Docker images can be built as follows.

Before running the below instructions, ensure the docker daemon is running
or the build process would fail. To build images using default parameters run:

::

    kolla-build

By default docker will build all containers using Centos as base image and
binary installation as base installation method. To change this behavior you
could use this parameters from kolla-build:

::

--base [ubuntu|centos|fedora|oraclelinux]
--type [binary|source]

A docker build of all containers on Xeon hardware with SSDs and 100mbit network
takes roughly 30 minutes. The CentOS mirrors are flakey and the RDO delorean
repository is not mirrored at all. As a result occasionally some containers
fail to build. To rectify this, the build tool will automatically attempt three
retries of a build operation if the first one fails.

It is also possible to build individual containers. If for some reason the glance
containers failed to build, all glance related containers can be rebuilt as follows:

::

    kolla-build glance

In order to see all available parameters, run:

::

    kolla-build -h

Deploying Kolla
---------------

The Kolla community provide two example methods of Kolla deploy: *all-in-one* and
*multinode*. The "all-in-one" deploy is similar to `devstack
<http://docs.openstack.org/developer/devstack/>`__ deploy which installs all
OpenStack services on a single host. In the "multinode" deploy, you could chose on
which host to install each OpenStack component. This manual covers only
"all-in-one" method as most simple one.

Each method is represented as an Ansible inventory file. More information on the
Ansible inventory file can be found in the Ansible `inventory introduction
<https://docs.ansible.com/intro_inventory.html>`__.

All variables for the environment can be specified in the files:
"/etc/kolla/globals.yml" and "/etc/kolla/passwords.yml"

Start by editing /etc/kolla/globals.yml. Check and edit, if needed, this
parameters: kolla_base_distro, kolla_install_type.

The kolla\_\*\_address variables can both be the same. Please specify
an unused IP address in your network to act as a VIP for
kolla\_internal\_address. The VIP will be used with keepalived and
added to your "api\_interface" as specified in the globals.yml

::

    kolla_external_address: "openstack.example.com"
    kolla_internal_address: "10.10.10.254"

If you can't or don't want use additional unused IP address for this setup,
you could use hosts IP address here, but you will need to disable haproxy by
adding:

::

    enable_haproxy: "no"

To the end of this file.

The "network\_interface" variable is the interface that we bind all our
services to. For example, when starting up Mariadb it will bind to the
IP on the interface list in the "network\_interface" variable.

::

    network_interface: "eth0"

The "neutron\_external\_interface" variable is the interface that will
be used for your external bridge in Neutron. Without this bridge your
instance traffic will be unable to access the rest of the Internet. In
the case of a single interface on a machine, you may use a veth pair
where one end of the veth pair is listed here and the other end is in a
bridge on your system.

::

    neutron_external_interface: "eth1"

The docker\_pull\_policy specifies whether Docker should always pull
images from the repository it is configured for, or only in the case
where the image isn't present locally. If you are building your own
images locally without pushing them to the Docker Registry, or a local
registry, you must set this value to "missing" or when you run the
playbooks docker will attempt to fetch the latest image upstream.

::

    docker_pull_policy: "missing"

For "all-in-one" deploys, the following commands can be run. These will
setup all of the containers on the localhost. These commands will be
wrapped in the kolla-script in the future.

::

    kolla-ansible deploy

In order to see all available parameters, run:

::

    kolla-ansible -h

A bare metal system takes three minutes to deploy. A virtual machine
deployment takes five minutes. These are estimates; different
hardware may be faster or slower but should be near these results.

After successful deploy you can access you OpenStack dashboard by typing in
your browser IP addr or hostname you put in "kolla_external_address", or
kolla_internal_address in case then kolla_external_address uses
kolla_internal_address.

Useful tools
-------------
You can view tools/openrc-example for an example of an
openrc you can use with your environment. If you wish you may also run
the following command to initiate your environment with an glance image
and neutron networks.

::

    cd kolla/tools
    ./init-runonce

Debugging Kolla
---------------

The container's status can be determined on the deployment targets by
executing:

::

    docker ps -a

If any of the containers exited, this indicates a bug in the container. Please
seek help by filing a bug or contacting the developers via IRC.

 the logs can be examined by executing:

::

    docker logs <container-name>

Note some of the containers don't log to stdout at present so the above
command will provide no information. In general you will need to locate
container with rsyslog:

::

    docker ps | grep rsyslog

Copy container id and run this command to get inside this container:

::

    docker exec -it CONTAINER_ID bash

Now, you can read logs from all services in all containers in
/var/log/SERVICE_NAME

To learn more about docker command line operation please refer to `Docker
documentation <https://docs.docker.com/reference/commandline/cli/>`__.
