=========================================================
More Generic Kolla Configuration (including bind address)
=========================================================

https://blueprints.launchpad.net/kolla/+spec/api-interface-bind-address-override

Kolla-ansible and Kolla-kubernetes have different requirements for
configuration and very different working and clustering models.

Problem description
===================

Kolla-ansible is able to configure templates by examining Ansible-specific
variables and merging config files at startup.

Kolla-kubernetes avoids many of the configuration tasks that Kolla-ansible
requires.  For example, there is no need to hardcode a fixed address for the
RabbitMQ endpoint or endpoints, you will use a Kubernetes service (and the
underlying DNS alias and Virtual IP) to locate the required RabbitMQ endpoint.
Similarly, because Kolla-kubernetes brings it's own networking fabric to the
party with a service-discovery model, server processes need to bind to 0.0.0.0
instead of a designated interface address.

The agreement made at OpenStack in Austin was that Kolla-Kubernetes would
concentrate on RabbitMQ and MariaDB and similar services without clustering
but with persistent storage and workload migration, then examine how to do
proper distributed functionality as the project progresses.

Even after Kolla-kubernetes is able to use RabbitMQ and MariaDB clustering,
operators will be able to choose between multiple options.  For a smaller
installation, an operator can choose to disable clustering in production
because the 30-60 second blip as Kubernetes reschedules the container is less
of an issue than the known hazards of clustered RabbitMQ and MariaDB that have
been experienced in production.  Conversely, a larger install has the option
of segmenting their RabbitMQ and MariaDB into smaller discrete databases or
using fully clustered RabbitMQ and MariaDB.

Furthermore, after Kolla-kubernetes is set up to use RabbitMQ and MariaDB
clustering, it is unlikely that the configuration mechanism or clustering
plugin will be the same for both cases.

Either way, it accelerates the effort of both projects to have shared
configuration files, so as to be able to generate truly universal
configurations.

Use cases
---------
1. Configuring Kolla-ansible containers as always
2. Configuring Kolla-kubernetes containers without clustering
3. Configuring Kolla-kubernetes containers with clustering

Proposed change
===============

1. Variables that were previously lookups to the Ansible inventory will be
   replaced by set_fact tasks in the least-generic role possible for that
   variable (e.g. interface address needs to be in common, RabbitMQ specific
   variables can be within the RabbitMQ role as long as they wouldn't be 
   used by other roles).
2. Clustering will be disabled on a per-service level with boolean variables,
   set by default to on, able to be set to off in globals.yml
3. Clustering-related components will be wrappered as blocks [1] in the
   configuration files so that Kolla-kubernetes can be used to generate
   templates from the Kolla-ansible template files without adding extensive
   weird logic on the Kolla-ansible side.
4. Eventually, the config templates will be able to be generated using just
   jinja2 and no ansible-specific objects feeding them.  Templates will be
   moved out of the ansible/ tree into the configs/ directory as they come to
   represent truly generic configs to be paired with truly generic containers.

Security impact
---------------
No change

Performance Impact
------------------
No change

Alternatives
------------

1. Kolla-kubernetes and Kolla-ansible have completely separate configuration
   file generation.  However, this means that fixes and changes are likely to
   not make it between the two trees.
2. Add a lot of logic to the existing Kolla templates for them to work either
   way without refactoring.

Implementation
==============

Primary assignee:
-----------------

  Ken Wronkiewicz

Other contributor(s):

Work Items
----------
1. Fix variables and disable clustering with boolean variables
2. Create blocks around templating Items
3. Create Kolla-kubernetes tools for generating config files
4. Move config templates to new location

Testing
=======
Existing gating checks should function on the Kolla-ansible side.
Kolla-kubernetes needs gating checks.

Documentation Impact
====================
No change

References
==========
Any links to external documentation.
 - [1] http://jinja.pocoo.org/docs/dev/templates/#template-inheritance