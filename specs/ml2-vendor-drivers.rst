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
does not include a common repeatable way to (re)build OpenStack
based container images with 3rd party vendor drivers that reside
outside of OpenStack. A big class of drivers that fall into this
category are the Neutron ML2 drivers are that are currently not part
of the Neutron Server code base and hence are not automatically
included in the neutron-server container built by Kolla. 

Problem description
===================

OpenStack vendors that currently use 3rd party ML2 vendor drivers
in their OpenStack installations to configure their networking
requirements cannot immediately use the capabilities that Kolla
containers could bring to their OpenStack based clouds.

This blueprint aims to come up with a consistent and repeatable
way to build and publish Kolla containers which include one or
more 3rd party vendor drivers in these containers.

Many of these 3rd party vendor drivers in turn depend on other
Python packages for them to work completely. This proposed
change ensures that these external package dependencies are
satisfied also.

Use cases
---------
1. Neutron-server container built with 1 additional 3rd party ML2 driver.
The container could either reside out-of-tree in the vendor's repo or
published to Dockerhub. As per the currently understanding, it may not
be possible to publish these "custom" containers to tarballs.openstack.org.

2. Provide a extensible and flexible framework for adding multiple 3rd
party vendor drivers to the same container to allow for customers that have
devices from multiple vendors in their OpenStack installation.

Proposed change
===============

Using helpful documentation provided in [1], the implementation aims
to provide a way to build a neutron-server container from source using the
template-override methodology.

The implementation provides a way to build binary Kolla container images
using the plugin-archive methodology also. This way the vendor can choose
the option that works best for their use case.

These changes can stay either within tree in Kolla or out-of-tree in the
vendor repo based on the philosophy of the Kolla core team.

Security impact
---------------
A Kolla container built with out-of-tree 3rd party vendor code could be
open to vulnarabilities introduced by this driver. So, it is imperative
that the vendors that want to participate in this should provide CIs to
prove the health of their containers.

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
  Rocky-1

Work Items
----------
1. Neutron-server container build working with template-override.
2. Neutron-server container build working with plugin-archive.
3. Decision on where the container build would reside.

Testing
=======
How are you proposing to test this feature.

Documentation Impact
====================

References
==========
[1] https://docs.openstack.org/kolla/latest/admin/image-building.html
