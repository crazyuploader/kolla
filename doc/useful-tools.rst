.. _useful-tools:

=========================================
Useful tools for Operators and Developers
=========================================

Useful tools
============

After successful deployment of OpenStack, run the following command can create
an openrc file ``/etc/kolla/admin-openrc.sh`` on the deploy node. Or view
``tools/openrc-example`` for an example of an openrc that may be used with the
environment.

::

   kolla-ansible post-deploy

After the openrc file is created, use the following command to initialize an
environment with a glance image and neutron networks:

::

   . /etc/kolla/admin-openrc.sh
   kolla/tools/init-runonce

The Horizon dashboard will be available by entering IP address or hostname from
``kolla_external_fqdn``, or ``kolla_internal_fqdn``. If these variables were not
set during deploy they default to ``kolla_internal_vip_address``.

.. _launchpad bug: https://bugs.launchpad.net/kolla/+filebug
