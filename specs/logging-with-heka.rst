..
 This work is licensed under a Creative Commons Attribution 3.0 Unported
 License.

 http://creativecommons.org/licenses/by/3.0/legalcode

..
 This template should be in ReSTructured text. The filename in the git
 repository should match the launchpad URL, for example a URL of
 https://blueprints.launchpad.net/kolla/+spec/awesome-thing should be named
 awesome-thing.rst .  Please do not delete any of the sections in this
 template.  If you have nothing to say for a whole section, just write: None
 For help with syntax, see http://sphinx-doc.org/rest.html
 To test out your formatting, see http://www.tele3.cz/jbar/rest/rest.html

=================
Logging with Heka
=================

https://blueprints.launchpad.net/kolla/+spec/heka

Kolla currently uses Rsyslog for logging.  And Change Request ``252968`` [1]
suggests to use ELK (Elasticsearch, Logstash, Kibana) as a way to index all the
logs, and visualize them.

This spec suggests using Heka [2] instead of Logstash, while still using
Elasticsearch for indexing and Kibana for visualization.

What is Heka?
Heka is a open-source stream processing software created and maintained by
Mozilla.

Using Heka will provide a lightweight and scalable log processing solution
for Kolla.

Problem description
===================

Change Request ``252968`` [1] adds an Ansible role named "elk" that enables
deploying ELK (Elasticsearch, Logstash, Kibana) on nodes with that role.  This
spec builds on that work, proposing a scalable log processing architecture
based on the Heka [2] stream processing software.

We think that Heka provides for a lightweight, flexible and powerful solution
for processing data streams, including logs.

Using Heka our primary goal is distributing the logs processing load across the
OpenStack nodes rather than using a centralized log processing engine that
represents a bottleneck and a single-point-of-failure.

We also know from experience that Heka provides all the necessary flexibility
for processing other types of data streams than log messages.  For example, we
already use Heka together with Elasticsearch for logs, but also with collectd
and InfluxDB for statistics and metrics.

Proposed change
===============

We propose to build on the ELK infrastructure brought by CR ``252968`` [1], and
use Heka to collect and process logs in a distributed and scalable way.

This is the proposed architecture:

.. image:: logging-with-heka.svg

In this architecture Heka runs on every node of the OpenStack cluster.  Each
Heka instance reads and processes the logs local to the node it runs on, and
sends these logs to Elasticsearch for indexing.  Elasticsearch may be
distributed on multiple nodes, for resiliency and scalability.

Heka, written in Go, is fast and has a small footprint, making it possible to
run it on every node of the cluster.  In contrast, Logstash runs in a JVM and
is known [3] to be too heavy to run on every node.

Another important aspect is flow control and avoiding the loss of log messages
in case of overload.  Heka’s filter and output plugins, and the Elasticsearch
output plugin in particular, support the use of a disk based message queue.
This message queue allows plugins to reprocess messages from the queue when
downstream servers (Elasticsearch) are down or cannot keep up with the data
flow.

With Logstash it is often recommended [3] to use Redis as a centralized queue,
which introduces some complexity and other points-of-failures.

Removing Rsyslog
----------------

Kolla currently uses Rsyslog.  The Kolla services are configured to write their
logs to Syslog, and Rsyslog gets the logs from the ``/dev/log`` Unix socket and
dispatches them to log files on the local file system.  Rsyslog running in
a Docker container, the log files are stored in a Docker volume
(``/var/lib/docker/volumes/rsyslog/_data``).

With Rsyslog already running on each cluster node, the question of using two
log processing daemons, namely ``rsyslogd``  and ``hekad``, has been raised on
the Kolla mailing list.  It would indeed be better to run only one daemon.  The
spec evaluates that possibility.

Also, it is important to note that RabbitMQ logs are not available today.  This
is related to RabbitMQ not writing its logs to Syslog.  RabbitMQ just doesn't
support logging to Syslog currently.

Use Heka's ``DockerLogInput`` plugin
------------------------------------

To remove Rsyslog and only use Heka one option would be to make the Kolla
services write their logs to ``stdout`` or ``stderr`` and rely on Heka's
``DockerLogInput`` plugin [4] for reading the logs.  Our experiments have
revealed a number of problems with this option:

* The ``DockerLogInput`` plugin doesn't currently work for containers that have
  a tty allocated.  And Kolla currently allocates a tty for all containers (for
  good reasons).

* When ``DockerLogInput`` is used there is no way to differentiate log messages
  for containers running multiple  processes.  ``neutron-agents`` is an example
  of a multi-process container.

* If Heka is stopped and restarted later then log messages will be lost, as the
  ``DockerLogInput`` plugin doesn't currently have a mechanism for tracking its
  positions in the log streams.  This is in contrast to the ``LogstreamerInput``
  plugin [5] which does include that mechanism.

* This option does not address the case of the system logs (the kernel logs
  for example).

For these reasons we think that relying on the ``DockerLogInput`` plugin may
not be a practical option.

For the note, our experiments have shown that the OpenStack containers logs
written to ``stdout`` are visible to neither Heka nor ``docker logs``.  For the
OpenStack containers logs to be visible ``stderr`` must be used (by setting
``use_stderr`` to ``yes`` in the OpenStack service configuration).  The reason
of this problem is currently unknown.  And it seems that other people have
come across that issue [6].

Use local log files
-------------------

Another option consists of configuring all the Kolla services to log into local
files, and using Heka's ``LogstreamerInput`` plugin [5].

This option involves using a shared volume, mounted both into the service
containers and into the Heka container.  The services write logs into files
placed in that volume, and Heka reads logs from the files found in that volume.

This option doesn't present the problems described in the previous section. And
it relies on Heka's ``LogstreamerInput`` plugin, which, based on our
experience, is efficient and robust.

Keeping file logs locally on the nodes has been established as a requirement by
the Kolla developers.  With this option, and the Docker volume used, there's no
need for additional mechanisms for storing the logs locally on the nodes.

For this option to be applicable all the services must have the capability of
logging into files.  To our knowlegde all the Kolla services have this
capability, so that shouldn't be a problem in practice.

Also, for this option to work the services should have the permissions required
to create files in the volume.  For services that don't have the root
priviledges (most, if not all, of the Kolla services at time of this writing)
using ``sudo chown`` will be required in the service containers'
``extend_start.sh`` script.  Note that this technique is already used.  See [7]
for example.

Still use Rsyslog?
------------------

A third option involves using both Rsyslog and Heka.  Instead of having
the services write their logs into files, as proposed in the previous
option, the services would still write their logs into Syslog, and Rsyslog
would still be used to collect these logs and write them into files placed
into a specific volume.

TO BE COMPLETE

Create an ``heka`` user
-----------------------

For security reasons an ``heka`` user will be created in the Heka container and
the ``hekad`` daemon will run under that user.

Security impact
---------------

[How does this feature impact the securtiy of the deployed OpenStack.]

Performance Impact
------------------

[Does this feature impact the performance of the deployment or the
resultant OpenStack installation.]

Alternatives
------------

An alternative to this proposal involves using Logstash in a centralized
way as done in [1].

Also, Logstash could be run on each cluster node, as this spec proposes
with Heka.  But this would mean running a JVM on each cluster node.

Implementation
==============

Assignee(s)
-----------

  Éric Lemoine (elemoine)

Milestones
----------

Target Milestone for completion: Mitaka 3 (March 4th, 2016).

Work Items
----------

[Work items or tasks -- break the feature up into the things that need to be
done to implement it. Those parts might end up being done by different people,
but we're mostly trying to understand the timeline for implementation.]

Testing
=======

[How are you proposing to test this feature.]

Documentation Impact
====================

[What documentation will be done to discribe this feature to developers
and operators.]

References
==========

[1] <https://review.openstack.org/#/c/252968/>
[2] <http://hekad.readthedocs.org>
[3] <http://blog.sematext.com/2015/09/28/recipe-rsyslog-redis-logstash/>
[4] <http://hekad.readthedocs.org/en/latest/config/inputs/docker_log.html>
[5] <http://hekad.readthedocs.org/en/latest/config/inputs/logstreamer.html>
[6] <https://review.openstack.org/#/c/269952/>
[7] <https://github.com/openstack/kolla/blob/e410386/docker/mariadb/extend_start.sh#L21>
