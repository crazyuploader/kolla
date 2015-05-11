..
   This work is licensed under a Creative Commons Attribution 3.0 Unported
 License.

 http://creativecommons.org/licenses/by/3.0/legalcode

======================
High-Availability
======================

Kolla deployments will be maturing from evaluation-level environments to
highly available and scalable environments supporting production
applications and services. The goal for Kolla HA is to provide active/active,
highly available and independently scalable OpenStack services. This spec
focuses on providing high availability within a single Kolla-based
OpenStack deployment.

Problem description
===================

OpenStack consists of several core and infrastrucutre services. The services
work in concert to provide a cloud computing environment. By default, the
services are single points of failure and are unable to scale beyond a single
instance. 

Use cases
---------
1. Fail any one or a combination of OpenStack core and/or infrastructure
   services and the overall system continue to operate.
2. Scale any one or a combination of OpenStack core and/or infrastructure
   services without any interruption of service.

Proposed change
===============

The spec consists of the following components for providing high 
availability and scalability to Kolla-based OpenStack services:

MySQL Galera: A synchronous multi-master database clustering technology
for MySQL/InnoDB databases that includes features such as:

  * Synchronous replication
  * Active/active multi-master topology
  * Read and write to any cluster node
  * True parallel replication, on row level
  * Direct client connections, native MySQL look & feel
  * No slave lag or integrity issues

Several OpenStack services utilize a message queuing system to send and
receive messages between software components. The intention of this
spec is to leverage RabbitMQ as the messaging system since it is most
commonly used within the OpenStack community. Clustering and RabbitMQ
Mirrored Queues provide active/active and highly scalable message
queuing for OpenStack services.

* RabbitMQ Clustering: If your RabbitMQ broker consists of a single node,
  then a failure of that node will cause downtime, temporary
  unavailability of service, and potentially loss of messages. A cluster
  of RabbitMQ nodes can be used to construct the RabbitMQ broker.
  Clustering RabbitMQ nodes are resilient to the loss of individual nodes
  in terms of overall availability of the service. All data/state
  required for the operation of a RabbitMQ broker is replicated across
  all nodes, for reliability and scaling. An exception to this are message
  queues, which by default reside on the node that created them, though
  they are visible and reachable from all nodes.

* RabbitMQ Mirrored Queues: While exchanges and bindings survive the loss
  of individual nodes, message queues and their messages do not. This is
  because a queue and its contents reside on exactly one node, thus the
  loss of a node will render its queues unavailable. To solve these
  various problems, RabbitMQ has developed active/active high-availability
  for message queues. This works by allowing queues to be mirrored on
  other nodes within a RabbitMQ cluster. The result is that should one
  node of a cluster fail, the queue can automatically switch to one of the
  mirrors and continue to operate, with no unavailability of service. This
  solution still requires a RabbitMQ Cluster, which means that it will not
  cope seamlessly with network partitions within the cluster and, for that
  reason, is not recommended for use across a WAN (though of course,
  clients can still connect from as near and as far as needed).

HAProxy provide load-balancing between clients and OpenStack API Endpoints.
HAProxy is a free, very fast and reliable software solution offering high
availability, load balancing, and proxying for TCP and HTTP-based
applications. HAProxy implements an event-driven, single-process model
which enables support for a high number of simultaneous connections.

Keepalived is a routing software written in C. The main goal of the
Keepalived project is to provide simple and robust facilities for
load-balancing and high-availability to Linux systems and Linux-based
infrastructures. Keepalived will track the HAProxy process and fail
over/back between HAProxy instances with minimal little-to-no service
interruption. Keepalived implements the Virtual Router Redundancy
Protocol (VRRP). VRRP creates virtual routers, which are an abstract
representation of multiple routers, i.e. master and backup routers, acting
as a group. The default gateway of a participating host is assigned to the
virtual router instead of a physical router. If the physical router that
is routing packets on behalf of the virtual router fails, another physical
router is selected to automatically replace it. The physical router that
is forwarding packets at any given time is called the master router.

Multiple Neutron L3 and DHCP Agents will be deployed per tenant network for
high-availability and scalability purposes.

Glance can use Swift as the back-end to store OpenStack images. Just as with
the rest of the OpenStack API's, HAProxy and Keepalived provide high
availability to the Glance API and Registry endpoints.

Swift: Multiple Swift Proxy services will be used to provide high
availability to the Swift object, account and container storage rungs.
Standard Swift replication provides high-availability to data stored within
a Swift object storage system. The replication processes compare local data
with each remote copy to ensure they all contain the latest version. Object
replication uses a hash list to quickly compare subsections of each
partition, and container and account replication use a combination of
hashes and shared high water marks.

Security impact
---------------

Keystone UUID vs PKI tokens.

Performance Impact
------------------

HAProxy:
Keepalived:
Galera:
RabbitMQ Clustering:
RabbitMQ Mirrored Queues:
Neutron L3/DHCP Agent HA:
Swift-backed Glance image store:

Implementation
==============


Assignee(s)
-----------

Primary assignee:

kolla maintainers

Work Items
----------

1. Deploy existing Kolla across mutliple physical hosts.
2. Create containers for HAProxy, Keepalived.
3. Add Galera Support to existing MariaDB container set.
4. Add clustering/mirrored queue support to RabbitMQ container set.
5. Add L3/DHCP agent HA to existing Neutron agent container set.
6. Create Swift containers.
7. Add Swift backend support for Glance API container.

Testing
=======


Documentation Impact
====================


References
==========

* [VRRP] http://en.wikipedia.org/wiki/Virtual_Router_Redundancy_Protocol
