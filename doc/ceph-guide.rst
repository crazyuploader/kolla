Ceph in Kolla
===============

Requirements
------------
    At least two disks (2 OSDs), can be all-in-one or multi-node

Preparation and Deployment
--------------------------
For the disks that you use for ceph, you need to do the following.Note: you will lose all data on this disk.

::

    # parted  $DISK -s -- mklabel gpt mkpart KOLLA_CEPH_OSD_BOOTSTRAP 1 -1
    where $DISK == /dev/sdb or something similiar

e.g.:

::

    # parted /dev/sdb -s -- mklabel gpt mkpart KOLLA_CEPH_OSD_BOOTSTRAP 1 -1
    # parted /dev/sdb print
    Model: VMware, VMware Virtual S (scsi)
    Disk /dev/sdb: 10.7GB
    Sector size (logical/physical): 512B/512B
    Partition Table: gpt
    Number  Start   End     Size    File system  Name                      Flags
         1      1049kB  10.7GB  10.7GB               KOLLA_CEPH_OSD_BOOTSTRAP


Edit the [storage] group in your inventory which contains the hostname(or IP) of the ceph hosts which have the above disks. Note: ssh authentication is required for Ceph, even in all-in-one.(TODO: insert link to bug around this if there is one). Example using one disk of the controller node and one disk of compute1.

::

    file: ansible/inventory/multinode
    ...
    [storage]
    controller
    compute1
    ...


Enable ceph in /etc/kolla/globals.yml (ceph is disabled by default).

::

    file: /etc/kolla/globals.yml
    ....
    enable_ceph: "yes"
    ....

And run playbook

Debugging ceph
--------------

If you run ceph on all-in-one, or with less than three nodes, you have to change a few things. There are two ways to do this; change crush_ruleset or change the default number of copies for pool. The following example demonstrates the latter example:

- If you run all-in-one, you have to set pool to 1, if two node, it's 2 (in this post)

::

    # docker exec ceph_mon ceph osd pool set rbd size 2 (default only have rdb pool)


- If you've deployed glance,nova,cinder, you have to change all pools

::

    # for p in images vms volumes backups rbd; do docker exec ceph_mon ceph osd pool set $p size 2; done

After changing this you should restart all ceph osd containers.

Check ceph status, the sample output shows a healthy cluster:

::

    # docker exec ceph_mon ceph -s
    cluster 5fba2fbc-551d-11e5-a8ce-01ef4c5cf93c
     health HEALTH_OK
     monmap e1: 1 mons at {controller=10.0.0.128:6789/0}
            election epoch 2, quorum 0 controller
     osdmap e18: 2 osds: 2 up, 2 in
      pgmap v27: 64 pgs, 1 pools, 0 bytes data, 0 objects
            68676 kB used, 20390 MB / 20457 MB avail
                  64 active+clean




