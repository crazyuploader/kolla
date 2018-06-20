======================================
Allow Kolla to deploy neutron with ovn
======================================

https://blueprints.launchpad.net/kolla/+spec/neutron-ovn

Kolla currently only supports traditional neutron deployment. 

This spec suggests to allow Kolla to deploy neutron with ovn [1] , and
make the neutron_ovn configurable.

Problem description
===================
In the traditional neutron deployment environment, neutron provides 
virtual L2 and L3 function, and also security groups implemented by iptables.

OVN (Open Virtual Network) is a subproject of OVS (Open vSwitch) to 
support virtual network abstraction, OVN complements the existing 
capabilities of Open vSwitch to add native support for virtual network 
abstractions, such as virtual L2 and L3 overlays and security groups.

Deployment of neutron with ovn can improve network performance and will 
make network more distributed. ovn has been adopted by other deployment 
framework like TripleO [3] .

Use cases
---------
1. Deploy Kolla and enable neutron_ovn in the configuration file (change
the value of the parameter ``enable_neutron_ovn`` to ``true`` in
``/etc/kolla/globals.yml``)

Proposed change
===============

Exposing the neutron_ovn option
-------------------------------
Define new configuration parameter ``enable_neutron_ovn`` in Kolla
configuration file ``/etc/kolla/globals.yml`` to indicate neutron ovn is used
in Kolla.

Add neutron_ovn related playbook
--------------------------------
Add new neutron ovn related playbook to kolla-ansible project.
No need to worry about the neutron_ovn docker image since it already exists. 

Security Impact
---------------
There is no security impact introduced.

Performance Impact
------------------
There is performance improvement for networking.

Implementation
==============

Assignee(s)
-----------

Milestones
----------
Target Milestone for completion: Rocky

Work Items
----------
1. Expose neutron_ovn option in Kolla configuration file
2. Write neutron_ovn related playbook
3. Update the docs

Testing
=======
The existing gate checks will be used to ensure neutron ovn successful deployment.

Documentation Impact
====================
The reference page ``Networking in Kolla`` [2] should be updated.
The page will document how to deploy neutron with ovn.

References
==========
[1] http://www.openvswitch.org//support/dist-docs/ovn-architecture.7.html
[2] https://docs.openstack.org/kolla-ansible/latest/reference/networking-guide.html
[3] https://github.com/openstack/tripleo-heat-templates/commit/e7cd03d2f0fcd8e3069246ced94f1a83869b8bea
