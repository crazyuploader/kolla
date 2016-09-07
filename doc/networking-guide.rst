.. _networking-guide:

===========================
Neutron Extensions in Kolla
===========================

Overview
========
Kolla can deploy and use OpenStack Neutron and extensions like QOS
integrated within Neutron. This guide describes configuring and running
Neutron extensions like lbaas, Networking-SFC, OVS-DPDK with Kolla.

Neutron Networking-SFC
==========================

Preparation and Deployment
--------------------------

Modify the file ``/etc/kolla/global.conf`` and change the following:

.. code-block:: console

    enable_networking_sfc: "yes"

Networking-SFC is an additional neutron plugin. For SFC to work, this plugin
has to be installed in neutron-server container as well. Modify the
config file ``/etc/kolla/kolla-build.conf`` and add the following contents:

.. code-block:: console

    [neutron-server-plugin-networking-sfc]
    type = git
    location = https://github.com/openstack/networking-sfc.git
    reference = master

Verify Operation
----------------

Verify the build and deploy operation of Networking-SFC container. Successful
deployment will bring up an SFC container in the list of running containers.
Run the following command to login into the neutron-server container:

.. code-block:: console

    docker exec -it neutron_server bash

Neutron should provide the following CLI extensions.

.. code-block:: console

    #neutron help|grep port

    port-chain-create                 [port_chain] Create a Port Chain.
    port-chain-delete                 [port_chain] Delete a given Port Chain.
    port-chain-list                   [port_chain] List Port Chains that belong
                                      to a given tenant.
    port-chain-show                   [port_chain] Show information of a
                                      given Port Chain.
    port-chain-update                 [port_chain] Update Port Chain's
                                      information.
    port-pair-create                  [port_pair] Create a Port Pair.
    port-pair-delete                  [port_pair] Delete a given Port Pair.
    port-pair-group-create            [port_pair_group] Create a Port Pair
                                      Group.
    port-pair-group-delete            [port_pair_group] Delete a given
                                      Port Pair Group.
    port-pair-group-list              [port_pair_group] List Port Pair Groups
                                      that belongs to a given tenant.
    port-pair-group-show              [port_pair_group] Show information of a
                                      given Port Pair Group.
    port-pair-group-update            [port_pair_group] Update Port Pair
                                      Group's information.
    port-pair-list                    [port_pair] List Port Pairs that belongs
                                      to a given tenant.
    port-pair-show                    [port_pair] Show information of a given
                                      Port Pair.
    port-pair-update                  [port_pair] Update Port Pair's
                                      information.

For setting up a testbed environment and creating a port chain, please refer
to the following link:

.. code-block:: console

    https://wiki.openstack.org/wiki/Neutron/ServiceInsertionAndChaining

For more information about how to manage shares, see the
`OpenStack User Guide
<http://docs.openstack.org/user-guide/index.html>`__.
