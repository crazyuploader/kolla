..
 This work is licensed under a Creative Commons Attribution 3.0 Unported
 License.

 http://creativecommons.org/licenses/by/3.0/legalcode

=============================================================
Universal deployment tool agnostic OpenStack containerization
=============================================================

https://blueprints.launchpad.net/kolla/+spec/universal-containers

This is a meta specification to discuss potential direction for Kolla to
provide universal deployment tool agnostic OpenStack containers in a
standarized way as a separate artifact.

Problem description
===================

There are different deployment tools that are already consuming containers for
OpenStack installation:

* Kolla-Ansible
* Kolla-K8s
* Kolla-Mesos (abandoned, but still good example)

and that others that could potentially use them as an option:

* Puppet
* Fuel
* Chef
* and etc.

Due to the number of potential consumers of OpenStack containers it'll be great
to have a single approach for containerizing all OpenStack services and have a
CI pipeline that will produce well tested images and publish them to make
different deployment tools be able to re-use the same containers. The main
benefit is that there will be huge community working on the same set of the
container images and consuming them in different deployments that will provide
great feedback.

Use cases
---------

1. Provide reusable universal containers with standarized characteristics,
   layers, versions, paths and etc. to make any deployment tool be able to
   consume them.
2. CI pipeline that will build, test and publish containers for supported
   stable and master branches with minimal latency to be consumed by different
   deployment tools.

Proposed change
===============

This section consists of the list of proposed key characteristics (use cases
for the deployment tools) needed to implement universal OpenStack containers.

Separate containers definitions and deployment tools
----------------------------------------------------

We should separate Docker container definitions from Ansible deployment code.
We should not mix "packaging" of OpenStack services with one of the possible
deployment tools that will be consuming them. From a technical point of view -
it's the only way to implement separate core teams and releasing model for the
deployment tool that will not affect lifecycle of the OpenStack
containerization. From implementation point of view it means we should move all
Ansible related code and wrappers to a separate repository.

One Repository per OpenStack component
--------------------------------------

Split Docker container definitions the same way as it is done for Puppet and
Ansible - single repository per OpenStack service. It'll allow to use more
precise versioning schema of container image manifests and enable more
intelligent testing and maintenance as we will have ability to have specific
jobs and separate core subteams for different repositories. Due to the fact
that there will be huge umber or repositories (few dozens), the preferred way
of their definition is to use some DSL. It'll allow managing same standartized
way of the images defintion across all repositories and implemented validation.

Avoid bootstrap code in containers
----------------------------------

Move bootstrapping scripts from the container itself to the deployment tool.
There are different options for implementing it - could be done using the
entry point script that will fetch needed boostrap scripts (and probably config
files) to the container and execute them or using the native features of the
deployment tools like ConfigMap in Kubernetes.

Unified paths and endpoints
----------------------------

Unify and document paths and way how the OpenStack services will be executed
on different base OSes and installation types. It's needed to ensure that all
deployment tools will be able to rely on the contract provided by Kolla and
don't depend on base OS or installation type. Additionally, it'll simplify
consumption of images from different sources such as builds from custom sources
and etc.

CI pipeline
-----------

CI should act as a pipeline that produces well tested container images with
the OpenStack services for all supported stable branches and current master.
All published containers should be never overriden to allow deployment tools
implement continuously upgradable clouds. In that case "well tested" means that
there should be OpenStack deployment jobs running some functional tests and
OpenStack components tests to ensure that OpenStack is up and running well.
Tempest tests with filters based on the set of deployed OpenStack services
could be used as the main tool for container images verification.

Security impact
---------------

No changes. In general it should simplify audit of the containers securite
because of the separation to different repositories and extraction of
additional software (such as Ansible) and bootstrap scripts.

Performance Impact
------------------

It probably impacts performance of the "build all images" tool that will need
to clone dozens of git repositories first. Deployment itself will not be
affected.

Alternatives
------------

Keep everything as is.

The most clear negative side of the proposal is that it will require testing
images with different deplyment tools and make any changes to image much more
difficult to make.

Implementation
==============

Assignee(s)
-----------

It's kind of meta spec to discuss proposed direction. I think it doesn't
require assignees, milestones and work items so far because of the wide
potential scope. If direction will be accepted, I'd like to propose covering
corresponding areas with separated specific specs.

Milestones
----------

TBD later.

Work Items
----------

TBD later.

Testing
=======

In general it'll require additional coverage in terms of testing and few
deployment tools to be used for testing in gate.

Documentation Impact
====================

Documentation will need significant updates and it'll be needed to make
separation between main "framework" repo, per-component repos with containers
definitions (if needed) and Ansible deployment tool.

References
==========

* `Ansible repos <https://github.com/openstack/?utf8=✓&query=ansible>`_
* `Puppet repos <https://github.com/openstack/?utf8=✓&query=puppet>`_
* `Kubernetes ConfigMap <http://kubernetes.io/docs/user-guide/configmap/>`_
