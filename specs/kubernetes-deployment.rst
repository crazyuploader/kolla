===================================
Deploy Kolla images with Kubernetes
===================================

https://blueprints.launchpad.net/kolla/+spec/kolla-kubernetes

Kubernetes was evaluated by the Kolla team in the first two months of the
project and it was found to be problematic because it did not support net=host,
pid=host, and --privileged features in docker.  Since then, it has developed
these features. (https://github.com/kubernetes/kubernetes/releases/tag/v1.2.0)

Though Kolla deploys the containers using Ansible, we can leverage the current
work by using the config generation and injecting the configs into
Kubernetes to configure the services. Therefore, there will be community overlap
between kolla-ansible, kolla, and kolla-kubernetes even though they will in
in seperate repos.


Problem description
===================

Kubernetes
- life-cycle management: service monitoring, restarting, and scaling
- upgrades: rolling

Kubernetes has services/tools that can provide service monitoring, health
checks, service scaling, and upgrades. We can use the scheduler to assign work
loads to appropriate nodes. Kubernetes also has built in container health checks
that will monitor a container's status. Finally, we can use the replication
controller to scale up and down our stack [1].

For upgrades, Kubernetes has a tool called 'deployments'[2], which will
detect when there is a config change in the container and start scaling
down the current running container and scaling up the upgraded container. If
the new container fails, it can roll back, a nice feature containers provide
for us.  Though this is oversimplified for OpenStack, we can make use of this.


Proposed change
===============

- Add a deployment specific git repo (kolla-kubernetes) to contain the
  Kubernetes deployment code.

Service Config Management
-------------------------
Config generation will be completely decoupled from the deployment. The
containers only expect a config file to land in a specific directory in
the container in order to run.  With this decoupled model, anyone can use
any tool to generate configs. But, because we want to reuse existing work, we
will use ansible and jinja2 templates to generate our config. The config files
will be injected into the kubernetes configmap and loaded into the containers.
The containers will pick up the configs when they are launched and run with
them[3].

Bootstrapping
-------------

Bootstrapping the Kolla containers involves running a single task that will
initialize the databases.  This task will run for all services and it will
be the first task in deployment.

Dependencies
------------

Kubernetes does not have dependencies.  We will launch all the services as a
group and use kubernetes health checks to stablize the deployment over time
until it settles into a working state.

Upgrades
--------

Kubernetes has a tool called a Deployment, where you define a desired state for
your pods and the deployment will move your cluster to the desired state when
a change is detected [4].

Reconfigure
-----------

We generate a new config and load it into the Kubernetes configmap. We then
create an action that will restart the container so that the service picks
up the new config file and runs with it.

Security impact
---------------

We will run the containers as non root and use SELinux to make sure
someone cannot break out of a container.

Performance Impact
------------------

Since were not using dependencies for the service deployment, the services will
take a different amount of time to start up for each deployment because the
order will always vary when the services become actvie.


Implementation
==============

Primary Assignee(s)
-----------
  Ryan Hallisey (rhallisey)

Other contributor(s):
  Michal Rostecki (mrostecki)
  Swapnil Kulkarni (coolsvap)
  MD NADEEM (mail2nadeem92)
  Vikram Hosakote (vhosakot)
  Jeff Peeler (jpeeler)
  Martin Andre (mandre)
  Ian Main (Slower)
  <Please add your name here if you are getting involved in kolla-kubernetes>

Milestones
----------

Target Milestone for completion:
  Newton

Work Items
----------
1. Create kolla-kubernetes repo


Testing
=======

Functional tests will be implemented in the OpenStack check/gating system to
automatically test that the Kubernetes deployment works for an AIO
environment.


Documentation Impact
====================
Add a quick start guide, which will explain how to deploy kolla-kubernetes.
Add a developer guide on how to contribute, which also explains how the
deployment works.


References
==========

- [1] http://kubernetes.io/v1.0/docs/user-guide/managing-deployments.html
- [2] https://cloud.google.com/container-engine/docs/replicationcontrollers/
- [3] https://github.com/kubernetes/kubernetes/blob/master/docs/design/configmap.md
- https://github.com/kubernetes/kubernetes
