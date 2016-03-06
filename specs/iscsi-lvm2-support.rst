..
 This work is licensed under a Creative Commons Attribution 3.0 Unported
 License.

 http://creativecommons.org/licenses/by/3.0/legalcode

..

===========================
iscsi and lvm2 support in kolla
===========================

https://blueprints.launchpad.net/kolla/+spec/iscsi-lvm2-docker


Introduction
============
 
lvm volumes as well as iscsi are essentials features which offers a wide specter
of disk management and sharing functions and presently widely used in many
applications.

Problem description
===================

Currently Kolla does not support iscsi or lvm2 volumes, as no drivers and binaries
are part of base image.

Use cases
---------
1. Cinder volumes (iscsi helper)
2. LVM Swift volumes

Proposed change
===============

In order to support LVM volumes, it is suggested to add driver and lvm2 binaries into
the base image. In order to address iscsi support, it is suggested to dedicate a docker
container which would "own", all shared via iscsi volumes, control and manage them
based on requests from different clients.

Scope
-----

The scope of this BP is just to introduce support for iscsi and LVM, developing API for Kolla's
clients (cinder,nova, etc) to communicate with these features is out of scope of this BP.  

Security impact
---------------

None

Performance Impact
------------------

None

Alternatives
------------

None, these features must be implwmwnted  to maintain feature parity with conventional
OpenStack systems.

Implementation
==============

Assignee(s)
-----------

TODO

Milestones
----------

 TODO 

Work Items
----------

1. Add LVM2 support to the base image.
2. Create new docker container from new base image which supports LVM2
   and extend it with iscsi driver and binaries
3. Integrate new iscsi into kolla deployment sequence.

Testing
=======
These features can easily be tested in any test bed.

Documentation Impact
====================
The documentation needs to be adjasted to reflect new features support.

References
==========
[1] http://linux-iscsi.org/wiki/ISCSI
[2] https://sourceware.org/lvm2/
