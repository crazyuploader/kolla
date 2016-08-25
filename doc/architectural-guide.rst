.. architectural-guide:

===================
Architectural guide
===================

This guide will help you make configure kolla to suit your production needs.
It is meant to answer some of questions regarding basic configuration options
that kolla require or you might find useful.

Node types and services running on them
=======================================

Basic kolla inventory consists of several types of nodes, in ansible called
groups.

Controller - This is cloud controller node. It will host control services like
APIs or databases. This group should have odd number of nodes for quorum

Network - This is network node. It will host neutron agents and haproxy with
keepalived. These are nodes that will have floating ip defined in option
kolla_internal_vip_address.

Compute - These are servers for compute services. This is where VM's live.

Storage - Storage servers, for cinder-volume, lvm or ceph-osd

Network configuration
=====================

In kolla users can configure following network interfaces:

network_interface - While it is not used on it's own, this provides required
default for other interfaces below.

api_interface - This is interface for management network. Management network is
network OpenStack services uses to communicate to each other and databases.
There are know security risks there, so it's recommended to make this network
internal, not accessible from outside. Defaults to network_interface.

storage_interface - This is interface that is used by virtual machines to
communicate to Ceph. This can be heavily utilized so it's recommended to put
this network on 10Gig networking. Defaults to network_interface.

cluster_interface - This is another interface used by Ceph. It's used for data
replication. It can be heavily utilized too and if it becomes bottleneck it
might affect data consistency and performance of whole cluster. Defaults to
network_interface.

tunnel_interface - This interface is used by Neutron for vm-to-vm traffic
over tunneled networks (like VxLan). Defaults to network_interface.

neutron_external_interface - This interface is required by neutron. Neutron
will put br-ex on it. It will be used for flat networking as well as tagged
vlan networks. Has to be set separately.

Docker configuration
====================

Because docker is core of Kolla, proper configuration of it might change
experience of Kolla tremendously. There are couple of things worth pointing
out.

Storage driver
**************

In certain distributions docker storage driver defaults to devicemapper, which
can heavily hit performance of builds and deploys. We suggest to use btrfs or
aufs as driver. More details on which storage driver to use in
`docker documentation <https://docs.docker.com/engine/userguide/storagedriver/selectadriver/>`_.

Volumes
*******

Kolla puts nearly all of persistent data in docker volumes. These volumes are
created in docker working directory, which defaults to

::

    /var/lib/docker

We recommend to ensure that this directory has enough space and is placed on
fast disk as it will affect performance of builds, deploys as well as database
commits and rabbimq.

