================================
Zero downtime upgrade with Kolla
================================

OpenStack services rolling upgrade and zero-downtime upgrade implementation
status is varied between services and it is still in active development.
Currently, Kolla only implements upgrade mechanism from services.

As a deployment tool, Kolla should support fully upgrade, capture and bring
avalability of service to higher degree.

Problem description
===================

Firstly, in order to upgrade OpenStack services, Kolla utilizes these
mechanism via calling service CLI and total downtime is equal or larger (than)
service downtime.

Secondly, in Kolla (especially Kolla-Ansible), every services are put behind
HAProxy. So even in best case that some services support rolling upgrade (in
which at some point we need to put some nodes down), but there is still a
chance HAProxy does not realize that current node is down when upgrading, so
user sees a downtime here, even other nodes are still running.

Thirdly, as a deployment tool, users need Kolla fully supporting the
rolling-upgrade features from OpenStack services and toward the zero-downtime
goals. Currently, because OpenStack services are in development for
rolling-upgrade (with minimal downtime), so the total downtime of the whole
OpenStack system deployed by Kolla is a gap we need to solve.

Proposed change
================

1. Adding buffer layer to HAProxy, this layer serves as HTTP(s) requests
buffering, storing requests in memory. Buffering can be enabled in upgrading
progress and disable afterthat. Users will meet some delay while sending
requests to OpenStack services but no downtime happen.

2. Adding buffer layer for Message Queue.

3. Upgrading process can consume lots of time in case of very big database. So
this buffer layer solution is the first step to solve the problem of upgrading
downtime. We need to integrate another mechanism such as blue-green upgrade [1]
with this buffer layer for completely eliminate the downtime.

Dependencies
------------

Following solutions is just in first stage of PoC, but any suggestion is
welcome.

- OpenResty [2] with Intermission [3] as HTTP buffer layer.

Proposed architecture
---------------------

#. Option 1

+----------------------------+
|          Client            |
+-------------+--------------+
              |
              |
+------------ v--------------+
|                            |
| +------------------------+ |
| | OpenResty/Intermission | |
| +------------------------+ |
|                            |
|         Buffering          |
|                            |
+-------------+--------------+
              |
              |
+-------------v--------------+
|          HAProxy           |
+-------------+--------------+
              |
              |
+-------------v--------------+
|         Backends           |
+----------------------------+

#. Option 2

+----------------------------+
|          Client            |
+-------------+--------------+
              |
              |
              |
+-------------v--------------+
|          HAProxy           +--------------+
+-------------+--------------+              |
              |                             |
              |                             |
+-------------v--------------+    +---------v---------+
|         Backends           |    |   Buffer node     |
+----------------------------+    +-------------------+

The buffer node is turned on when upgrading process is started, it holds
connections temporarily and replay after upgrading process is done. Afterthat,
buffer node is turned off.


Implementation
==============

Primary Assignee(s)
-------------------
  Duong Ha-Quang (duonghq)
  Hieu LE (hieulq)

Work Items
----------
1. Containerize buffering layer
2. Implement buffer deployment and control mechanism in Ansible
3. Implement buffer deployment and control mechanism in Kubernetes

Documentation Impact
====================

TBA

Demonstration (PoC)
===================

OpenResty/Intermission is tested buffering while upgrade Neutron in AIO setup.
Demonstration clip is uploaded at [4].

References
==========

- [1] - http://martinfowler.com/bliki/BlueGreenDeployment.html
- [2] - https://openresty.org/en/
- [3] - https://github.com/basecamp/intermission
- [4] - https://www.youtube.com/watch?v=Ss37ZzXW2Xc
