==============================
Deploy Kolla images with Mesos
==============================

Include the URL of your launchpad blueprint:

https://blueprints.launchpad.net/kolla/+spec/mesos

Kolla deploys the containers using Ansible, however this is just one
way to deploy the containers. For example TripleO deploys Kolla
containers using Heat in-guest agents. Mesos is a mature and widely
used framework for deploying containers, let’s add support for Mesos.

The main thrust here is to build a community around Mesos deployment
using Kolla containers.

Problem description
===================

The current deployment (Anisble) is done somewhat serially, meaning
that some services depend on others, and the deployment is controlled
by the command line (a user). In addition to deployment, Mesos
provides the following features that we would like to take advantage of:

- life-cycle management: like service monitoring, restart, scaling
  and rolling\restarts\upgrades
- service placement: we can make use of Mesos scheduler to more
  effectively place containers where we want (esp. during scaling/recovery)
- integration with core infrastructure services like DNS, Load
  Balancing, Service Discovery and Service components,
  synchronization via ZooKeeper.

One of the reason to use existing framework is to be able to reuse a
huge amount of functionality from proven stable and mature solution.
We hope that this will also give operators confidence to adopt
OpenStack. Mesos has been well tested at scale at many large companies
and should be easily capable of any scaling requirements.

Part of this change is to start all the containers at the same time
(in parallel) so that there are as few dependencies from the
deployment tool’s point of view.  This should enable a couple of things:
- faster initial deployment
- reduce unnecessary restarts during upgrades
- make each container more self sufficient

Proposed change
===============
- Add a deployment specific git repo (kolla-mesos) to contain the Mesos
  specific deployment code and boot strapping.
- Modify the Kolla interface into the docker containers slightly to
  allow custom (out of tree) scripts.
- Implement an all in one (AIO) basic OpenStack
- Implement a separate controller/compute setup similar to the Anisble one.
- Throughout add docs to assist users and contributors/reviewers.

Initial Mesos bootstrapping could be done initially via Ansible and
later via Ironic/PXE (we aim to be practical and do what is easiest
for the AIO).

Security impact
---------------
Mesos and Marathon are mature products used by various companies in
production. The central configuration storage will require careful
security risk assessment. The deployed OpenStack’s security should not
be affected by the deployment tool.

Performance Impact
------------------
Given that the Mesos slaves are distributed and we want all containers
to start in parallel, the deployment *may* be faster, though this is
not the main focus.

Alternatives
------------
Kubernetes was evaluated by the Kolla team and found to not work as it
did not support net=host and pid=host features of docker.

Implementation
==============

Primary Assignee(s)
-----------
  Angus Salkeld (asalkeld)
  Kirill Proskurin (kproskurin)
  Michal Rostecki (nihilifer)

Other contributor(s):
  Sam Yaple (SamYaple)
  Michal Jastrzebski (inc0)
  <Please add your name here if you are getting involved in kolla-mesos>

Milestones
----------

Target Milestone for completion:
  mitaka

Work Items
----------
1. Implement microservice architecture:
use service discovery for service self-configuration
   b. service registration
   c. DNS and LB self-configuration based on service registry information
2. Allow a custom startup script to run (change in kolla)
3. Add startup scripts to kolla-mesos to read config from zookeeper
   instead of bindmounted directory. Propose oslo.config changes to use this method.
4. Add startup scripts for service discovery so that services only
   start once their needs are met.
5. Add bootstrapping code to install Zookeeper, Mesos master and slave.
6. Add calls to to marathon to deploy containers.

Testing
=======

Functional tests will be implemented in the OpenStack check/gating system to
automatically check that the Mesos deployment works for an AIO environment.

Documentation Impact
====================
A quick start guide will be written to explain how to deploy.
A develop guide will be written on how to contribute and how the deployment works.

References
==========
http://radar.oreilly.com/2015/10/swarm-v-fleet-v-kubernetes-v-mesos.html
