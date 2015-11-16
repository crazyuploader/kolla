==========================
Provide REST API for Kolla
==========================
Kolla provides a mechanism to deploy openstack on containers. Deployment
is controlled by the contents of various property files, notably
globals.yml and inventory of groups, services, and hosts.
 
The current v2/liberty kolla CLI provides:
 
- view/update properties
- update passwords
- hosts
  - add/remove
  - setup (add kolla user ssh certificate)
- groups
  - add/remove
  - associate to hosts
- services
  - associate to groups
- deploy to specific groups, hosts, services
- stop/kill services on host
 
The current plan for v3/mitaka is to add to the CLI:
 
- upgrade/update of specific hosts or groups
- validation of properties (eg enable_haproxy: "maybe" would be disallowed)
- provide status of services:
  - per-host status (running/created/paused/stopped/deleted)
  - per-host version
  - per-host uptime
- view container logs
 
The REST API would support all the features of the CLI.
 
===================
Problem Description
===================
kolla is a big step forward in providing an openstack environment that can be
deployed and upgraded more easily. However the openstack/kolla environment
can be quite complex with services spread across many hosts. When problems arise
it can be very difficult to debug them.
 
Some examples:
 
- When there is a problem in a container, it is not simple to debug. Having
the ability to fetch or view the logs (whether local on the hosts or centralized
via rsyslog) would be very helpful.
 
- There is currently no easy way to view the health of the openstack environment.
Providing the ability to view the location, run status, and versions of all the
kolla containers would be very useful. While this could be done via the CLI, it
is not optimal in environments with a large number of containers. Providing access to
this via a REST API makes it possible to have a GUI to view the deployment health
of the entire environment.
 
- Many users find it desirable to make modifications to the service configuration files.
This is an odd thing to try to do in a CLI and since they are a bit spread out (not
all config files have augmentation files under /etc/kolla), it would be nice to
provide a REST API to list, fetch and update the various files.
 
- Some of the information that users are interested in is very difficult to represent
clearly via a CLI and may want to be interacted with programmatically.  One example is
the Ansible variable data.  Both inheritance and jinja2 processing factor into the
value of our Ansible variables at run time.  Representing what a variable's value is,
and how it came to be what it is in CLI output is not pretty.  A REST API will make
it easier to give clients access to complex data sets.
 
- There has been interest shown in having an easier way to manage multiple kolla
environments.  Providing a REST API which could be called via a remote CLI (or
some other program) makes it easier to control multiple kolla environments.
 
- There is no mechanism to provide a GUI to monitor/manage the openstack containers
deployment. A GUI would require an API to provide the business logic to perform
the features listed above. While this blueprint does not address building a GUI,
it is a requirement for any GUI to be developed to manage the kolla environment.
 
- Upgrades are complex. Users will want to selectively target upgrades to
servers or groups of servers. When kolla support exists for it, they may also
want to target upgrades to a particular service or set of services. This
is very difficult to do correctly via ansible. Even with a CLI,
it becomes difficult to manage. Having an API would allow a GUI to be developed
to make it easier to manage upgrades.
 
All the above could be done without a REST API. But it is very desirable to have a GUI
to manage the above (or at a minimum provide a programmatic API to allow users to
manage complex operations like upgrades).
 
 
Proposed Change
===============
- refactor the kollacli code to move all business logic into a common core to be shared
between CLI and REST API.
- Create WSGI webserver using pecan/paste.
- The CLI will be able to run with or without the REST API.
- Add controllers implementing the REST API
 
Installation
------------
The REST API service could be installed by:
- rpm
- apt
- docker container
- some combination of the above
 
As kolla is used to install openstack, there can be no dependency on any installed
openstack service or packages.
 
The actual installation mechanism is TBD.
 
Security
--------
Authentication will be provided by:
- password authentication on web server using local account (PAM)
- ldap (via PAM)
- keystone
 
Primary Assignees
-----------------
- Borne Mace
- Steve Noyes
 
Milestones
----------
Target Milestone for completion:
  mitaka
 
Work Items
----------
- implement simple / initial REST API supporting current CLI
commands
- update CLI to work against REST service
- update log gathering to be part of the REST service (separate tool
right now)
- support ldap & keystone authentication in the REST service.
- add support for service template / service configuration modification
- add support for service monitoring
- add support for log viewing
 
Testing
=======
- write functional tests to cover REST API for single host and
multi-hosts environment
 
Documentation
=============
- REST API Reference
- REST API User's Guide
