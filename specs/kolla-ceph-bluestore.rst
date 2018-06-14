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
1. Deploy Kolla Ceph and enable bluestore as default (the default value of
the parameter ``ceph_osd_store_type`` is ``bluestore`` in
``/etc/kolla/globals.yml``)

2. Deploy Kolla Ceph and enable filestore in the configuration file (change
the value of the parameter ``ceph_osd_store_type`` to ``filestore`` in
``/etc/kolla/globals.yml``)

Proposed change
===============

Exposing the store type
-----------------------
Define new configuration parameter ``ceph_osd_store_type`` in Kolla
configuration file ``/etc/kolla/globals.yml`` to indicate the store type used
in Kolla Ceph.

Existing Kolla Containers
-------------------------
In the existing Ceph-OSD container, the OSD store type will be handled when
start the Ceph OSD container. There are four disk partition types in the
bluestore, such as osd data, block, wal, and db. See [3]. The following types
of labels in kolla correspond to disk partitions:

* ``KOLLA_CEPH_OSD_BOOSTRAP_BS_xxx`` means this partition will be used as osd
data, or as osd data and block when no corresponding block label is defined
* ``KOLLA_CEPH_OSD_BOOSTRAP_BS_xxx_B`` means this partition will be used as
block
* ``KOLLA_CEPH_OSD_BOOSTRAP_BS_xxx_W`` means this partition will be used as
block.wal
* ``KOLLA_CEPH_OSD_BOOSTRAP_BS_xxx_D`` means this partition will be used as
block.db

Here, ``xxx`` is the suffix used to indicate the above volumes belong to the
same Ceph OSD.

In addition, you can also use this label directly:

* ``KOLLA_CEPH_OSD_BOOSTRAP_BS`` means this partition will be used as data and
block

**So here are three situations**:

1. If the osd partition label is ``KOLLA_CEPH_OSD_BOOSTRAP_BS``, then the disk
will be automatically initialized into two partitions in the osd bootstarp
process, only contains osd data and block partitions.

*Note: Please make sure the osd partition number is 1. If it is other value,
then kolla is not sure if you want to use the whole disk, it will not process
this disk.*

2. If the osd partition label is ``KOLLA_CEPH_OSD_BOOSTRAP_BS_xxx`` and you
additionally define the block partition as "KOLLA_CEPH_OSD_BOOSTRAP_BS_xxx_B",
at the same time you can also define db partition and wal partition (optional).
kolla will initialize osd with your defined disk partition.

*Note: You can define four partitions on the same disk, or on four disks, and
you can practice them as you like. If you want to install a production
environment, please refer to the ceph documentation for proper deployment.*

3. If the osd partition label is ``KOLLA_CEPH_OSD_BOOSTRAP_BS_xxx`` and you don't
define a block partition, then kolla will automatically initialize the entire
disk as osd data and block. Also you can customize the wal and db partitions,
but make sure it is not on the same disk as osd partition (optional), kolla
will initialize wal and db based on your defined disk partition.

*Note: Please make sure the osd partition number is 1. If it is other value,
then kolla is not sure if you want to use the whole disk, it will not process
this disk.*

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

Updater(s)
-----------
  Wang Wei (wangwei)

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
.. [1] http://docs.ceph.com/docs/master/

.. [2] https://docs.openstack.org/kolla-ansible/latest/reference/ceph-guide.html

.. [3] http://docs.ceph.com/docs/mimic/rados/configuration/bluestore-config-ref/