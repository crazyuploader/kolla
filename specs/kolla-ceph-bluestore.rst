===========================
Allow Kolla Ceph to deploy bluestore OSDs
===========================

https://blueprints.launchpad.net/kolla/+spec/kolla-ceph-bluestore

Kolla Ceph currently only supports filestore. In Queens release, the version of
Ceph is Luminous, and the bluestore is the default store type. [1]_

This spec suggests to allow Kolla Ceph to deploy bluestore OSDs by default, and
make the store type configurable.

Problem description
===================
In Ceph Luminous, the bluestore is the default store type when deploy Ceph. But
Kolla currently only supports filestore, it is not aligned with Ceph default
behaviour. We should support both filestore and bluestore in Kolla Ceph.

In Ceph bluestore, there are up to three partions belong to one Ceph OSD, they
are used for block, block.wal and block.db. We should support to activate the
three partitions when deploy Ceph bluestore OSDs if the corresponding labels
are defined associated with the pyhsical devices.

Use cases
---------
1. Deploy Ceph with Kolla and enable bluestore as default
2. Deploy Ceph with Kolla and enable filestore in the configuration file

Proposed change
===============

Exposing the store type
-----------------------
Define new configuration parameter in Kolla configuration file to indicate the
store type used in Kolla Ceph.

Existing Kolla Containers
-------------------------
In the existing Ceph-OSD container, the OSD store type will be handled when
start the Ceph OSD container. If any one label of block, block.wal or
block.db is defined, activate the Ceph OSD according to the configuration. If
there is no label associated with blck.wal and blck.db, then activate Ceph OSD
in one device.

Indicate block, block.wal and block.db belonging to the same Ceph OSD according
to the partitions' lables, it keeps the same method used in Ceph filestore.
* KOLLA_CEPH_OSD_BOOSTRAP_BS_xxx: the block partition of one bluestore OSD
* KOLLA_CEPH_OSD_BOOSTRAP_BS_W_xxx: the block.wal of one bluestore OSD
* KOLLA_CEPH_OSD_BOOSTRAP_BS_D_xxx: the block.db of one bluestore OSD
Here, xxx is the suffix used to indicate the above partitions belong to the
same Ceph OSD.

Security impact
---------------
There is no security impact introduced.

Performance Impact
------------------
There is no performance imapct introduced.

Implementation
==============

Assignee(s)
-----------
  Tone Zhang (tone_zrt)

Milestones
----------
Target Milestone for completion: Rocky

Work Items
----------
1. Expose OSD store type in Kolla configuration file
2. Check disk partition lables when start Ceph-OSD container if the store
type is bluestore
3. Modify the Ceph-OSD starting script to support bluestore
4. Active block, block.wal and block.db configurable in Ceph bluestore OSD

Testing
=======
The existing gate checks will be used to ensure Ceph bluestore OSD
successful deployment.

Documentation Impact
====================
The reference page "Ceph in Kolla" [2]_ should be updated.
The page will document how to change the Ceph store type and how to deploy Ceph
bluestore OSD.

References
==========
.. [1] http://docs.ceph.com/docs
.. [2] https://docs.openstack.org/kolla-ansible/latest/reference/ceph-guide.html
