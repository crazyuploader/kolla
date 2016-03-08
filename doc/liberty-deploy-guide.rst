Liberty Deployment Guide
========================

Overview
--------
We discovered in middle Mitaka development that it was possible for data
loss to occur if the data container is rebuilt.  In this scenario, Docker
pulls a new container, and the new container doesn't contain the data from
the old container.  Kolla stable/liberty is not to be used at this time, as
it results in *critical data loss problems*.

Resolution
----------
To rectify this problem, we plan to have a release of 1.1.0-rc1 on
April 1st, 2016.  We plan our final releae of 1.1.0 on April 15th, 2016.  The
work going into this version will be:

* Move forward to Docker 1.10.z as a minimum dependency.
* Move to named volumes to remove data loss scenario.
* Backport upgrade playbooks from Mitaka so Operators can effectively manage
  OSSA and CVE advisories in their OpenStack cloud without being forced to
  migrate to mitaka.
* Backport thin-containers for Neutron agents.
* Backport our docker integration module to remove the hard pin on
  Docker 1.8.2.
* We expect the docker containers themselves to be minimally modified.

Regards,
Steven Dake (Kolla PTL)
