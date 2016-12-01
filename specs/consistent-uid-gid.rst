=================================================================
Consistent use of userid/gid for openstack services in containers
=================================================================

Include the URL of your launchpad blueprint:

https://blueprints.launchpad.net/kolla/+spec/example

This spec purposes to update kolla to explicitly set a consitent, operator
overidable, uid/gid  for each openstack service.  Doing so will allow us to
remove the chown operations on each container start and ensure that we use
consistent id's between upgrades.

Problem description
===================

Currently kolla adds users to images by doing a simple useradd command at build
time.  The problem is that the userid given is arbitrary based upon how many
users were added before the useradd command was run.  Additionally, it's
entirerly possible for two different services in containers to end up using
the same uid/gid on the host.  This causes kolla on startup of every container
to `chown` all of the files on all of volumes that are mapped into the
container, incase the uid/gid has changed between an older container and a new
one.  This is also problematic under glance when files are stored on a NFS
share.  As the restart of the service using a new container will change all the
filesystem permisions on the NFS store, potentally breaking other glance
services.  This is also problematic where two containers containers write files
that are read by other containers/servers (nova/libvirt).

Use cases
---------
1. Allowing a consistent uid/gid to be used between the container host and the
   container.  So that file writen by the container use the correct filesystem
   permisions on the host.
2. Containers that read/write to files that are read by other containers,
   should use different and consistent uid's for their services.
3. Upgrading a container should not cause file ownership to change.

Proposed change
===============

1. In the docker build jinja templates, update the useradd commands to also
   include -u <uid> -g <gid>.
2. In the docker image build code add the passing of uid and gid as varriables
   into jinja.
   a) Discussion here needed on how, each image/project in kolla gets its own
   'conf' section (that not many people know about afaik)
   should the uid and gid per project go into each conf section,
   or just globals.yml, or all the above????
   I don't know the answer here, seeking input
   b) should we add all services users to all templates?

3. Update the container start scripts to stop changing the ownership of files
   inside the container

Q. Do we need to update kolla-ansible to create the same user mapping on
   container hosts?
   - I am thinking yes.

Q. What happens to the existing users of kolla that have images built already,
   should the default behavior stay or die???
   - I would vote that the old behavior die, and with it the chowning on the
   start of each container stop, but asking for opinions here.


Security impact
---------------
This should improve security by establishing a map of uid/guid presumably
closing tiny holes where a new service using same uid/guid could have access
where it should not.

Performance Impact
------------------
N/A

Alternatives
------------

Do nothing and continue to work around non-consistent uid issues.

Implementation
==============

Assignee(s)
-----------

Primary assignee:
klindgren
harlowja

Milestones
----------

Target Milestone for completion:
  Ocata-1

Work Items
----------

1. Update templates
2. Do code
3. Email/releasesnotes? people telling them this is a new feature?
4. Profit

Documentation Impact
====================
None?
