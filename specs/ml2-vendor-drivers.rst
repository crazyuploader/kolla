..
 This work is licensed under a Creative Commons Attribution 3.0 Unported
 License.

 http://creativecommons.org/licenses/by/3.0/legalcode

..
 This template should be in ReSTructured text. The filename in the git
 repository should match the launchpad URL, for example a URL of
 https://blueprints.launchpad.net/kolla/+spec/awesome-thing should be named
 awesome-thing.rst . Please do not delete any of the sections in this
 template. If you have nothing to say for a whole section, just write: None
 For help with syntax, see http://sphinx-doc.org/rest.html
 To test out your formatting, see http://www.tele3.cz/jbar/rest/rest.html

==============================================
Kolla containers with 3rd party vendor drivers
==============================================

https://blueprints.launchpad.net/kolla/+spec/kolla-vendor-drivers

The current Kolla infrastructure to build OpenStack container images
can be extended to include a way to (re)build OpenStack based
container images with 3rd party vendor drivers that reside outside
of OpenStack. A big class of drivers that fall into this category
are the Neutron ML2 drivers that are currently not part of the
Neutron Server code base and hence are not automatically included
in the neutron-server container built by Kolla.

Problem description
===================

Kolla takes care of building containers with 3rd party vendor drivers
when the drivers are in-tree within OpenStack. Examples include Cinder
and Ironic vendor drivers.

When these drivers reside out-of-tree, like in the case of Neutron ML2
drivers, Kolla does not automatically build containers with these
drivers. If Kolla were to build a neutron-server container with all
available external drivers, the resulting container can potentially
become very large. Building a neutron-server container individually
for every vendor driver would mean the Kolla project would have to
deal with a significant number of neutron-server containers.

This blueprint proposes a way for 3rd party vendor drivers to provide a
way to build their conatiners within the Kolla project. These containers
will not be built by Kolla or uploaded to Kolla's Dockerhub registry. An
OpenStack operator, can build these containers with 3rd party vendor
drivers on their own. The vendor driver provider can alternatively
provide pre-built containers within their external repo or upload to
their own Dockerhub repo. It is also the resposibility of the vendor
drivers to prove the health of their Kolla based containers.

Many of these 3rd party vendor drivers in turn depend on other Python
packages for them to work completely. This proposed change ensures
that these external package dependencies are satisfied.

This blueprint also provides a way for 3rd party vendor drivers to add
their configuration to the kolla-ansible tree. This way, OpenStack
operators can use kolla-ansible to configure and deploy their vendor
driver based Kolla containers.


Use cases
---------
1. Neutron-server container built with 1 additional 3rd party ML2 driver.
The container could either reside out-of-tree in the vendor's repo or
published to Dockerhub.

2. Provide a extensible and flexible framework for adding multiple 3rd
party vendor drivers to the same container to allow for customers that have
devices from multiple vendors in their OpenStack installation.

3. Vendor configuration added to kolla-ansible allows operators to
generate vendor driver configuration and deploy these containers using
the Kolla framework.

Proposed change
===============

Using helpful documentation provided in [1], the implementation aims
to provide a way to build a neutron-server container from source using the
template-override methodology.

The implementation provides a way to build binary Kolla container images
using the plugin-archive methodology also. This way the vendor can choose
the option that works best for their use case. These changes can stay
within tree in contrib directory in Kolla.

Kolla-ansible will have a way to generate configuration for vendor drivers
that are added to the contrib directory.

Security impact
---------------
A Kolla container built with out-of-tree 3rd party vendor code could be
open to vulnerabilities introduced by this driver. So, it is imperative
that the vendors that want to participate in this make sure their
drivers do not introduce any security risks.

The security impact would be identical to a non-Kolla based OpenStack
installation.

Performance Impact
------------------
Performance of the resulting deployment would be similar to a non-Kolla
based OpenStack deployment running with these 3rd party vendor drivers.

Implementation
==============

Assignee(s)
-----------

Primary assignee:
  Sandhya Dasu launchpad-id : sadasu

Milestones
----------

Target Milestone for completion:
  Rocky-3

Work Items
----------
1. Neutron-server container build working with template-override.
2. Neutron-server container build working with plugin-archive.
3. Configuration for these drivers added to kolla-ansible.

Testing
=======
These changes will be tested in a multinode OpenSatck Kolla setup
where the Neutron Server container would have to configure Cisco UCSM
and Cisco Nexus interfaces based on configuration provided to
the neutron-server container built with the networking-cisco 3rd
party ML2 drivers built into it.

Documentation Impact
====================

References
==========
[1] https://docs.openstack.org/kolla/latest/admin/image-building.html
