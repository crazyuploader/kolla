===================================
Deploy Kolla images with Kubernetes
===================================

https://blueprints.launchpad.net/kolla/+spec/kolla-kubernetes

Kubernetes was evaluated by the Kolla team in the first two months of the
project and it was found to be problematic because it did not support net=host,
pid=host, and --privileged features in docker.  Since then, it has developed
these features [1].

Though Kolla deploys the containers using Ansible, Kolla-Kubernetes can
reuse the current work by using the config generation and injecting the configs
into Kubernetes to configure the services. Therefore, there will be community
overlap between kolla and Kolla-Kubernetes even though they will be in
separate repos.


Problem description
===================

Kubernetes
- life-cycle management: service monitoring, HA, and health checks
- upgrades: rolling

Kubernetes has services that provide Kolla-Kubernetes with service monitoring,
health checks, service scaling, and upgrades. The community can use the
scheduler and node affinity trait to assign work loads to appropriate nodes [2].
Kubernetes also has built in health checks that monitors a container's status.
Finally, Kolla-Kubernetes can use the replication controller to scale up and
down our stack [3].

For upgrades, Kubernetes has an object called 'deployments'[4], which detects
when a pod needs to change. It starts to scale down the current running
pods and scale up the new pods.


Proposed change
===============

- Add a deployment specific git repo (Kolla-Kubernetes) to contain the
  Kubernetes deployment code.
- Kubernetes >= 1.3.0
- Docker >= 1.10.0

Service Config Management
-------------------------

Config generation will be completely decoupled from the deployment. The
containers only expect a config file to land in a specific directory in
the container in order to run.  With this decoupled model, anyone can use
any tool to generate configs. But, because Kolla-Kubernetes wants to reuse
existing work, the community will use customized ansible and jinja2 templates
to generate the config. The config files will be injected into the kubernetes
configmap and loaded into the containers. The containers will pick up the
configs when they are launched and run with them [5][6].

Bootstrapping
-------------

Bootstrapping the Kolla containers involves running a single task per service
that will initialize the databases and create the users.  This task will run
for all services and it will be the second task in deployment, after the
database is created. The bootstrapping task will be a Kubernetes Job, which will
run the task until completion then terminate the pods [7].

Each service will have a bootstrap task so that when we upgrade, we can re-use
the bootstrap tasks to upgrade the database.  This will allow deployment and
upgrades to follow the same pipeline.

Alternativly, we can add a bootstrap container to every pod that will do the
bootstrap and exit.  This would couple together the bootstrapping process with
each pod and be more Kubernetes like [8].

Dependencies
------------

Kubernetes does not have dependencies.  The operator will launch all the
services and use kubernetes health checks to stabilize the deployment
over time.

Dependencies can be handled at the orchestration level, but aren't necessary.

Upgrades
--------

Kubernetes has an object called a Deployment, where the operator defines a
desired state for the pods and the deployment will move the cluster to the
desired state when a change is detected.

Reconfigure
-----------

The operator generates a new config and loads it into the Kubernetes configmap.
Kubernetes will detect if a pod has a change in the configmap. If there
is a change, the containers in that pod will restart, picking up the change [6].

HA Architecture
---------------

Kubernetes uses health checks to bring up the services.  Kolla-Kubernetes will
use the same checks when monitoring if a service is active.  When a service
fails, the replication controller will be responsible for bringing up
a new container in its place [9][10].

However, Kubernetes does not cover all the HA corner cases. For instance,
fencing. But, there are ways the operator can get around this [11]. For example,
to deal with storage fencing, the operator can use ceph backed storage [12][13].
This is an option that the community can document in order to provide
Kolla-Kubernetes with a production ready solution if Kubernetes cannot.

Persistent Storage
------------------

Kubernetes has many types of persistent storage [14]. Since Kubernetes doesn't
guarantee a pod will always land on a host, it makes node based persistent
storage unlikely, unless we use node affinity.

Persistent storage in Kolla-Kubernetes will come from volumes backed by
different storage offerings to provide persistent storage.

Security impact
---------------

Kolla-Kubernetes will run the containers as non root wherever possible.
SELinux or AppArmor will be in place to make sure if someone breaks out of a
container, their ability to do damage is limited.

Performance Impact
------------------

Since Kolla-Kubernetes is not using dependencies for the service deployment, the
services will take a different amount of time to start up for each deployment
because the order will always vary when the services become active.
As such, the true performance impact to the various actions is unknown.


Implementation
==============

Primary Assignee(s)
-----------
  Ryan Hallisey (rhallisey)

Other contributor(s):
  kolla-core team [15]
  Alex Polvi (polvi)
  Andrew Battye
  Brandon Jozsa (v1k0d3n)
  Britt Houser (britthouser)
  Davanum Srinivas (dims)
  Egor Guz (eghobo)
  Hui Kang (huikang)
  Ian Main (Slower)
  Jinay Vora (jvora)
  Keith Byrne (kbyrne)
  Kevin Fox (kfox1111)
  Marga Millet (fragatina)
  Marian Schwarz
  Mark Casey (mark-casey)
  Md Nadeem (mail2nadeem92)
  Michael Schmidt
  Michal Rostecki (mrostecki)
  Qiu Yu (unicell)
  Rajath Agasthya (rajathagasthya)
  Rob Mason
  Sean Mooney (sean-k-mooney)
  Serguei Bezverkhi (sbezverk)
  Sidharth Surana (ssurana)
  Zdenek Janda (xdeu)
  <Please add your name here if you are getting involved in Kolla-Kubernetes>

Milestones
----------

Target Milestone for tech-preview code:
  Newton

Work Items
----------
1. Create Kolla-Kubernetes repo
2. Build yaml files for each service
3. Orchestration tools

Testing
=======

Functional tests will be implemented in the OpenStack check/gating system to
automatically test that the Kubernetes deployment works for an AIO
environment [16].


Documentation Impact
====================
Add a quick start guide, which explains how to deploy Kolla-Kubernetes.
Add a developer guide on how to contribute which also explains how the
deployment works.


References
==========

- [1] https://github.com/kubernetes/kubernetes/releases/tag/v1.2.0
- [2] http://kubernetes.io/docs/user-guide/node-selection/
- [3] http://kubernetes.io/v1.0/docs/user-guide/managing-deployments.html
- [4] https://cloud.google.com/container-engine/docs/replicationcontrollers/
- [5] https://github.com/kubernetes/kubernetes/blob/master/docs/design/configmap.md
- [6] https://github.com/kubernetes/kubernetes/issues/24957
- [7] http://kubernetes.io/docs/user-guide/jobs/
- [8] http://blog.kubernetes.io/2015/06/the-distributed-system-toolkit-patterns.html
- [9] http://kubernetes.io/docs/user-guide/replication-controller/
- [10] http://kubernetes.io/docs/user-guide/replicasets/
- [11] http://kubernetes.io/docs/admin/high-availability/#master-elected-components
- [12] http://kubernetes.io/docs/user-guide/volumes/#rbd
- [13] http://docs.ceph.com/docs/master/cephfs/eviction/
- [14] http://kubernetes.io/docs/user-guide/volumes/
- [15] https://review.openstack.org/#/admin/groups/460,members
- [16] https://etherpad.openstack.org/p/kolla-newton-summit-kolla-gate-walkthru
- https://github.com/kubernetes/kubernetes
