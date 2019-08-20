.. _support_matrix:

===========================
Kolla Images Support Matrix
===========================

Support clause definitions
==========================

S - Supported
---------------

Coverage:

* CI in both kolla and kolla-ansible projects are testing that images
  are functional
* kolla core team is maintaining versions and keeping on track

M - Maintained
----------------

Coverage:

* kolla core team is maintaining versions and keeping on track

CS - Community supported
--------------------------

Coverage:

* supported by the broader community (not core team) or not supported at all

N/A - Not Available
-------------------

Not available *(e.g. not buildable)*.

.. important::
   Please add footnotes with a reason when adding to this category.

x86_64 images
=============

+--------------------+-----------------+-----------------+-----------------+
| Image              | CentOS          | Ubuntu          | Debian          |
|                    +--------+--------+--------+--------+--------+--------+
|                    | binary | source | binary | source | binary | source |
+====================+========+========+========+========+========+========+
| fluentd            | *S*    | *S*    | *S*    | *S*    | *S*    | *S*    |
+--------------------+--------+--------+--------+--------+--------+--------+

aarch64 images
==============

+--------------------+-----------------+-----------------+-----------------+
| Image              | CentOS          | Ubuntu          | Debian          |
|                    +--------+--------+--------+--------+--------+--------+
|                    | binary | source | binary | source | binary | source |
+====================+========+========+========+========+========+========+
| fluentd            | *M*    | *M*    | *M*    | *M*    | *M*    | *M*    |
+--------------------+--------+--------+--------+--------+--------+--------+

ppc64le images
==============

+--------------------+-----------------+-----------------+-----------------+
| Image              | CentOS          | Ubuntu          | Debian          |
|                    +--------+--------+--------+--------+--------+--------+
|                    | binary | source | binary | source | binary | source |
+====================+========+========+========+========+========+========+
| fluentd            | *CS*   | *CS*   | *CS*   | *CS*   | *CS*   | *CS*   |
+--------------------+--------+--------+--------+--------+--------+--------+

