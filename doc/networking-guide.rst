.. _networking-guide:

============================
Enabling Neutron Extensions
============================

Overview
========
Kolla deploys Neutron by default as OpenStack networking component. This guide
describes configuring and running Neutron extensions like LBaaS,
Networking-SFC, QoS, etc.

Networking-SFC
==============

Preparation and deployment
--------------------------

Modify the configuration file ``/etc/kolla/globals.yml`` and change
the following:

::

    neutron_plugin_agent: "sfc"

Networking-SFC is an additional Neutron plugin. For SFC to work, this plugin
has to be installed in ``neutron-server`` container as well. Modify the
configuration file ``/etc/kolla/kolla-build.conf`` and add the following
contents:

::

    [neutron-server-plugin-networking-sfc]
    type = git
    location = https://github.com/openstack/networking-sfc.git
    reference = mitaka

Verification
------------

Verify the build and deploy operation of Networking-SFC container. Successful
deployment will bring up an SFC container in the list of running containers.
Run the following command to login into the ``neutron-server`` container:

::

    docker exec -it neutron_server bash

Neutron should provide the following CLI extensions.

::

    #neutron help|grep port

    port-chain-create                 [port_chain] Create a Port Chain.
    port-chain-delete                 [port_chain] Delete a given Port Chain.
    port-chain-list                   [port_chain] List Port Chains that belong
                                      to a given tenant.
    port-chain-show                   [port_chain] Show information of a
                                      given Port Chain.
    port-chain-update                 [port_chain] Update Port Chain's
                                      information.
    port-pair-create                  [port_pair] Create a Port Pair.
    port-pair-delete                  [port_pair] Delete a given Port Pair.
    port-pair-group-create            [port_pair_group] Create a Port Pair
                                      Group.
    port-pair-group-delete            [port_pair_group] Delete a given
                                      Port Pair Group.
    port-pair-group-list              [port_pair_group] List Port Pair Groups
                                      that belongs to a given tenant.
    port-pair-group-show              [port_pair_group] Show information of a
                                      given Port Pair Group.
    port-pair-group-update            [port_pair_group] Update Port Pair
                                      Group's information.
    port-pair-list                    [port_pair] List Port Pairs that belongs
                                      to a given tenant.
    port-pair-show                    [port_pair] Show information of a given
                                      Port Pair.
    port-pair-update                  [port_pair] Update Port Pair's
                                      information.

For setting up a testbed environment and creating a port chain, please refer
to the following link:

    https://wiki.openstack.org/wiki/Neutron/ServiceInsertionAndChaining

For the source code, please refer to the following link:

    https://github.com/openstack/networking-sfc


OVS-DPDK Source build
=====================

CentOS,Fedora and Oracle linux currently do not provide packages for ovs with dpdk.
The Ubuntu packages do not support uio based drivers.

to use ovs-dpdk on these plathforms effectivly a source build is required.
the following template-overide and kolla-build.conf will allow creation of an ovs-vswitchd
container with dpdk support.


Building ovs with dpdk containers form source
---------------------------------------------
(this will likely not be part of final patchset in this form)


- append the follow to /etc/kolla/kolla-build.conf to select the version
  of ovs and dpdk to user for your source build.

kolla-build.conf
________________

[ovsdpdk-plugin-ovs]
type = git
location = https://github.com/openvswitch/ovs.git
reference = v2.6.0

[ovsdpdk-plugin-dpdk]
type = git
location = http://dpdk.org/git/dpdk
reference = v16.07

- Next create a ~/template-override.j2 file with the follow contence

template overide example 
________________________

{% extends parent_template %}

{% macro sed(file='', expressions=[]) -%}

RUN /bin/true ; {% for expression in expressions %} sed -i "{{ file }}" -e "{{ expression }}" && {% endfor %} /bin/true

{%- endmacro %}

# compile ovs
{% block  ovsdpdk_install %}

{% if base_distro in ['centos', 'fedora', 'oraclelinux', 'rhel'] %}
    {% set ovs_dpdk_packages = [
        'kernel-devel-$(uname -r)',
        'redhat-lsb-core',
        'pciutils',
        'autoconf',
        'libtool',
        'fuse-devel',
        'gcc',
        'make',
        'autoconf',
        'automake',
        'libpcap-devel',
        'python-devel',
        'python-six'
     ] %}

{% elif base_distro in ['ubuntu'] %}

    {% set ovs_dpdk_packages = [
        'linux-headers-$(uname -r)',
        'fdutils',
        'libxtst6',
        'libnuma-dev',
        'autoconf',
        'automake',
        'libtool',
        'libfuse-dev',
        'gcc',
        'make',
        'build-essential',
        'libpcap-dev',
        'python-dev',
        'python-six'
    ] %}

{% endif %}

{{ macros.install_packages(ovs_dpdk_packages | customizable("packages")) }}

ADD plugins-archive /
RUN ln -s /plugins/ovsdpdk-plugin-ovs-archive-*/ /ovs && ln -s /plugins/ovsdpdk-plugin-dpdk-archive-*/ /dpdk
WORKDIR /dpdk
{% set RTE_TARGET='x86_64-native-linuxapp-gcc' %}
RUN make config T="{{ RTE_TARGET }}"
WORKDIR "/dpdk/build"

{{ sed( file="/dpdk/build/.config", expressions=["s/CONFIG_RTE_BUILD_COMBINE_LIBS=n/CONFIG_RTE_BUILD_COMBINE_LIBS=y/",
                                     "s/CONFIG_RTE_MAX_MEMSEG=.*$/CONFIG_RTE_MAX_MEMSEG=1024/",
                                     "s/CONFIG_RTE_LIBRTE_VHOST=.*$/CONFIG_RTE_LIBRTE_VHOST=y/",
                                     "s/CONFIG_RTE_LIBRTE_KNI=.*$/CONFIG_RTE_LIBRTE_KNI=n/",
                                     "s/CONFIG_RTE_KNI_KMOD=.*$/CONFIG_RTE_KNI_KMOD=n/",
                                     "s/CONFIG_RTE_EAL_IGB_UIO=.*$/CONFIG_RTE_EAL_IGB_UIO=$y/",
                                     "s/CONFIG_RTE_BUILD_SHARED_LIB=.*$/CONFIG_RTE_BUILD_SHARED_LIB=n/",
                                    ])
}}

RUN  make -j $(nproc) EXTRA_CFLAGS='-fPIC' && make install
WORKDIR /ovs
RUN ./boot.sh && \
./configure --with-dpdk="/dpdk/build" --prefix=/usr --with-dbdir=/etc/openvswitch --with-rundir=/run/openvswitch && \
make -j $(nproc) CFLAGS='-O3 -fPIC' && make install



{% endblock %}




- To build the container execute the follow command: 'tools/build.py --template-override ~/template-override.j2 dpdk' 

prep servers for ovs-dpdk container
-----------------------------------
(this section will be automated at a later date)

before deploying the ovs-dpdk conatiner the follow steps must be preformed on the host.

- hugepages should be allocated for use by dpdk and guest instances.
  This can be done at runtime via sysfs or at kernel boot time via the kernel commandline.
  To presistently allocate hugepages on the kernel commandline append
  "default_hugepagesz=2M hugepagesz=2M hugepages=2048"
  On ubuntu this can be done by adding GRUB_CMDLINE_LINUX="default_hugepagesz=2M hugepagesz=2M hugepages=2048"
  to /etc/default/grub and regenerating the grub config via  'sudo grub-mkconfig  -o /boot/grub/grub.cfg'

- load kernel dpdk compatible kernel modules this can be done via adding the module to /etc/modules
   e.g.
   ubuntu@kolla-ovsdpdk:~/kolla$ cat /etc/modules
   # /etc/modules: kernel modules to load at boot time.
   #
   # This file contains the names of kernel modules that should be loaded
   # at boot time, one per line. Lines beginning with "#" are ignored.

   uio_pci_generic
   vfio_pci

- before deploying ovs-dpdk containers you need to bind the phyical nic to the kernel driver.
  a new tool "ovs-dpdkctl.sh" has been introduced to preform this configuration.
  
  To use this tool you must first generate the configfile.
  This can be done by executing ovs-dpdkctl.sh gen_config and setting the
  bridge_mappings and port_mappings vairable on the commanline.
  e.g. sudo bridge_mappings=physnet1:br-ex port_mappings=ens5:br-ex tools/ovs-dpdkctl.sh gen_config && tools/ovs-dpdkctl.sh show_config
  
  in this example i am assuming your neutron_external_interface is "ens5".

  this will result in the creation of a config similar to this

  [ovs]
  bridge_mappings = physnet1:br-ex
  port_mappings = ens5:br-ex
  cidr_mappings =
  pmd_coremask = 0x2
  ovs_mem_channels = 4
  ovs_socket_mem = 512
  dpdk_interface_driver = uio_pci_generic
  hugepage_mountpoint = /dev/hugepages
  pci_whitelist = '-w 0000:00:05.0'

  [ens3]
  address = 0000:00:03.0
  driver =e1000

  [ens4]
  address = 0000:00:04.0
  driver =e1000


  [ens5]
  address = 0000:00:05.0
  driver = uio_pci_generic

  To bind the nics to the drivers specified in the config execute the following command

  sudo tools/ovs-dpdkctl.sh bind_nics

  to rebind nics to there original driver

  sudo tools/ovs-dpdkctl.sh unbind_nics

  TODO: install utilty with kolla-host playbook and execute on startup with systemd service file.

Deploy ovs-dpdk
---------------

to deploy ovs-dpdk instead of ovs simpley add 'ovs_datapath: "netdev"' to /etc/kolla/global.yml

