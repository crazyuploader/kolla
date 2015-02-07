..
   This work is licensed under a Creative Commons Attribution 3.0 Unported
 License.

 http://creativecommons.org/licenses/by/3.0/legalcode

======================
Containerize OpenStack
======================

WHen upgrading or downgrading OpenStack, it is possible to use package based
management or image-based management.  Containerizing OpenStack is meant to
optimize image-based management of OpenStack.  Containerizing OpenStack
solves a manageability and availability problem with the current state of the
art deployment systems in OpenStack.

Problem description
===================

To upgrade an image-based OpenStack solution, it is simply a matter of loading
the new image into the system, and starting the new image.  In the case of
TripleO image loading occurs with a reboot, which is sub-optimal.  Containers
provide the same image-based upgrade process.  When using a container based
imaging process, care must be taken to reconnect the image with the appropriate
node-persistent storage and system services such as systemd where necessary.
An image based upgrade process is atomic.

Compare this to an upgrade process based on package upgrades.  Upgrading a
package set using yum or deb is *not* atomic.  Some packages may be upgraded
while system services are running, resulting in failures or indeterministic
behavior.

Downgrade behaves the same way.

The TripleO approach using image-based management is great because it is atomic
but terrible because nodes are shut down to reimage the system.  Containers
offer an atomic approach to image based management where the upgrade process
takes on average less then 10 seconds of downtime as measured with the repo
at [1] without interruption to VM services.  Compare with the full
shutdown and reboot cycle of TripleO, containers offer fantastic availability
increases.

Use cases
---------
1. Upgrade any type of node in the system.  End-user wants to upgrade her
   system to deploy a new upstream release without interrupting service for
   significant periods.
2. Downgrade any type of node in the system.  End-user wants to downgrade
   her system to revert a failed upgrade or revert to an older version of
   OpenStack which may not suffer from a new feature problem.

Proposed change
===============
An OpenStack deployment based on containers are grouped into a container set.
The container set has the following properties:

* Each container set is composed of more container subsets or one or more
  individual containers
* Each container set is launched together as one unit
* If a container set has subsets, those are also launched as one unit
* Each container has a single responsibility
* Each container is highly avilable where the contianer software supports
  a HA model

The top level container sets are composed of:

* database control
* messaging control
* high availability control
* OpenStack control
* Openstack compute operation
* OpenStack storage operation

The various container sets are composed in more detail as follows:

* Database control
  * galera
  * mariadb
  * mongodb
* Messaging control
  * rabbitmq
* High availability control
  * Corosync
  * Pacemaker
  * HAProxy
* OpenStack control
  * keystone
  * glance-controller
    * glance-api
    * glance-registry
  * nova-controller
    * nova-api
    * nova-conductor
    * nova-scheduler
  * neutron-controller
    * neutron-server
    * agents
      * dhcp
      * l3
      * linux-bridge
      * metadata
  * ceiloemter-controller
    * ceilometer-alarm
    * ceilometer-api
    * ceilometer-base
    * ceilometer-central
    * ceilometer-collector
    * ceilometer-notification
  * heat-controller
    * heat-api
    * heat-engine
* Openstack compute operation
  * nova-compute
  * nova-libvirt
  * neutron-agents-linux-bridge
* OpenStack storage operation
  * Cinder
  * Swift
    * swift-account
    * swift-base
    * swift-container
    * swift-object
    * swift-proxy-server

In order to achieve the results desired, we plan to permit super-privileged
containers.  A super-privileged container is defined as any container launched
with the --privileged=true flag to docker that:

* bind-mounts any host operating system directory with -v
* shares any namespace with the --ipc=host, --pid=host, or --net=host flags

We will use the docker flag --restart=always to provide some measure of
high availability for the individual containers and ensure they operate
correctly as currently designed.

A small python or shell deploy tool will be created to launch a container
set on a single node.  Even though the deploy script only executes on a
single node, the containers will be designed to run multi-node and the
deploy tool should take some form of information to allow it to operate
multi-node.  The deploy tool should take a set of key/value pairs as inputs
and convert them into inputs into the environment passed to Docker.  These
key/value pairs could be a file or enviornment variables.

The technique for launching the deploy script is not handled by Kolla.  This 
is a problem for a higher level deployment tool such as TripleO or Fuel to
tackle.

Security impact
---------------

Container usage with super-privileged mode may possibly impact security.  For
example, when using --net=host mode and bind-mounting /run which is necessary
for a compute node, it is possible that a compute breakout could corrupt the
host operating system.

To mitigate security concerns, solutions such as SELinux and AppArmor whould
be used where appropriate to contain the security privileges of the containers.

Performance Impact
------------------

The upgrade or downgrade process changes from a day long outtage to a 10
second outage across the system.

Implementation
==============


Assignee(s)
-----------

Primary assignee:

kolla maintainers

Work Items
----------

1. Container Sets
2. Containers
3. A minimal proof of concept single-node deployment tool

Testing
=======

Functional tests will be implemented in the OpenStack check/gating system to
automatically check that containers pass each container's functional tests
stored in the project's repositories.

Documentation Impact
====================

The documentation impact is unclear as this project is a proof of concept
with no clear delivery consumer.


References
==========

* [1] https://github.com/sdake/compute-upgrade
