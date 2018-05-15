=========================================
Allow Kolla Ceph to deploy bluestore OSDs
=========================================

https://blueprints.launchpad.net/kolla/+spec/kolla-ceph-bluestore

Kolla Ceph currently only supports filestore. In Queens release, the version of
Ceph is Luminous, and the bluestore is the default store type. See [1].

This spec suggests to allow Kolla Ceph to deploy bluestore OSDs by default, and
make the store type configurable.

Problem description
===================
In Ceph Luminous, the bluestore is the default store type when deploy Ceph. As
Kolla Ceph currently only supports filestore, so it is not aligned with Ceph
default behaviour. We should support both filestore and bluestore in Kolla
Ceph.

In Ceph bluestore, there are up to three partitions belong to one Ceph OSD,
they are used for block, block.wal and block.db. We should support to activate
the three partitions when deploy Ceph bluestore OSDs if the corresponding
labels are defined and associated with the physical devices.

Use cases
---------
1. Kolla distinguishes the store type of osd mainly based on whether the label
of the disk partition contains "_BS". If "_BS" is included, then this osd is bluestore.
If "_BS" is not included, it is filestore.

Proposed change
===============

Osd initialization
------------------
For osd initialization, if the disk name contains "_BS", kolla will initialize
osd to bluestore, otherwise, kolla will initialize osd to filestore.

For the bluestore initialization, please don't use block device with db and wal
on the same disk. The db and wal are optional, if you do not have a higher
performance disk, you can choose not to configure db and wal devices.

Indicate block, block.wal and block.db belonging to the same Ceph OSD according
to the partition labels, it keeps the same method used in Kolla Ceph filestore.
* ``KOLLA_CEPH_OSD_BOOSTRAP_BS_xxx`` is the block partition label of one bluestore
OSD
* ``KOLLA_CEPH_OSD_BOOSTRAP_BS_xxx_W`` is the block.wal partition label of one
bluestore OSD
* ``KOLLA_CEPH_OSD_BOOSTRAP_BS_xxx_D`` is the block.db partition label of one
bluestore OSD
Here, ``xxx`` is the suffix used to indicate the above partition belong to the
same Ceph OSD.

Security Impact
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
2. Check disk partition labels when start Ceph-OSD container if the store
type is bluestore
3. Modify the Ceph-OSD starting script to support bluestore
4. Active block, block.wal and block.db configurable in Ceph bluestore OSD

Testing
=======
The existing gate checks will be used to ensure Ceph bluestore OSD
successful deployment.

Documentation Impact
====================
The reference page ``Ceph in Kolla`` [2] should be updated.
The page will document how to change the Ceph store type and how to deploy Ceph
bluestore OSD.

References
==========
[1] http://docs.ceph.com/docs/master/
[2] https://docs.openstack.org/kolla-ansible/latest/reference/ceph-guide.html
