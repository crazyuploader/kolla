==========================
Provide REST API for Kolla
==========================
Kolla provides a mechanism to deploy openstack on containers. Deployment
is controlled by the contents of various property files, notably
globals.yml and inventory of groups, services, and hosts.

The current kolla CLI provides:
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

The current plan for mitaka is to add to the CLI:
- upgrade/update of specific hosts or groups
- validation of properties (eg enable_haproxy: "maybe" would be disallowed)
- provide status of services:
  - per-host status (running/created/paused/stopped/deleted)
  - per-host version
  - per-host uptime
- view container logs

The REST API would implement all the features of the CLI. With the introduction
of the REST API, the CLI would be restructured to remove all the business
logic such that it would be a thin wrapper on the rest API.

===================
Problem Description
===================
kolla is a big step forward in providing an openstack environment that can be
deployed and upgraded more easily. However the openstack/kolla environment
can be quite complex with services spread across many hosts. When problems arise
it can be very difficult to diagnose them.

- When there is a problem in a container, it is not simple to run diagnostics to
get to the root cause of the problem. The REST API would provide the ability
to fetch and view container logs (whether local on the hosts or centralized
via rsyslog). This facility would only provide a basic viewer to allow the
kolla user to quickly view the log of a container that failed to deploy or is
continuously restarting. Log analysis would be done with other log tools.

- There is currently no easy way to view the health of the openstack
container environment. The REST API will provide the ability to view the location,
run status, and versions of all the kolla containers (basically, the 'docker ps'
command). While this could be done via the CLI, it is not optimal in environments
with a large number of containers. Providing access to this via a REST API makes it
possible to have third party applications expose the container health of the entire
environment to simplify system management and diagnostics. Additionally the container
image version info allows the users to see what versions are running where and whether
an upgrade actually successfully upgraded the image.

- Many users find it desirable to make modifications to the service configuration files.
This is an odd thing to try to do in a CLI and since they are a bit spread out (not
all config files have augmentation files under /etc/kolla). The REST API will provide
functionality to list, fetch and update the various files.

- Some of the information that users are interested in is very difficult to represent
clearly via a CLI and may want to be interacted with programmatically.  One example is
the Ansible variable data.  Both inheritance and jinja2 processing factor into the
value of our Ansible variables at run time.  Representing what a variable's value is,
and how it came to be what it is in CLI output is not pretty.  A REST API will make
it easier to give clients access to complex data sets.

- There has been interest shown in having an easier way to manage multiple kolla
environments.  Providing a REST API which could be called via a remote CLI (or
some other program) makes it easier to control multiple kolla environments.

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

Dependencies
------------
As kolla is used to install openstack, there can be no dependency on any installed
openstack service or packages.

Minimal dependencies will be necessary to run the ReST API. Kolla will provide a
container implementation of the ReST API. No database, message queue, or other
OpenStack services will be necessary to run the ReST API.

It should be possible to install the REST API service via an rpm or debian installation,
but that is outside the scope of this project.

Security
--------
Authentication will be provided by:
- password authentication on web server using local account (PAM) (required)
- ldap (optional)
- keystone (optional)

Note that keystone would only be supported when that service is external to
the openstack environment being deployed by kolla.

Primary Assignees
-----------------
- Borne Mace
- Steven Dake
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
- add support for health monitoring
- add support for log viewing

Testing
=======
- write functional tests to cover REST API for single host and
multi-hosts environment
- unit tests

Documentation
=============
- REST API Reference
- REST API User's Guide