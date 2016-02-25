Nova in Kolla
=============

Overview
--------
Currently Kolla can deploy the nova services:

- nova-api
- nova-scheduler
- nova-conductor
- nova-consoleauth
- nova-novncproxy
- nova-spicehtml5proxy
- nova-compute-ironic

Post-Deployment Configurations
------------------------------

Setting Nova public key and quotas
----------------------------------

You will need to configure nova public key as follows:

::

    nova keypair-add --pub-key ~/.ssh/id_rsa.pub mykey

Setting Nova quotas
-------------------

As an example, if you would like to increase the quota to allow 40 m1.small
instances to be created

::

    # Get admin user and tenant IDs
    ADMIN_USER_ID=$(openstack user list | awk '/ admin / {print $2}')
    ADMIN_PROJECT_ID=$(openstack project list | awk '/ admin / {print $2}')

    # 40 instances
    nova quota-update --instances 40 $ADMIN_PROJECT_ID
    nova quota-update --user $ADMIN_USER_ID --instances 40 $ADMIN_PROJECT_ID

    # 40 cores
    nova quota-update --cores 40 $ADMIN_PROJECT_ID
    nova quota-update --user $ADMIN_USER_ID --cores 40 $ADMIN_PROJECT_ID

    # 96GB ram
    nova quota-update --ram 96000 $ADMIN_PROJECT_ID
    nova quota-update --user $ADMIN_USER_ID --ram 96000 $ADMIN_PROJECT_ID 
