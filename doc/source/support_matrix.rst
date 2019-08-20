.. _support_matrix:

===========================
Kolla Images Support Matrix
===========================

Support clause definitions
==========================

T - Tested
----------

Coverage:

* CI in both kolla and kolla-ansible projects are testing that images
  are functional
* kolla core team is maintaining versions

M - Maintained
--------------

Coverage:

* kolla core team is maintaining versions

C - Community maintained
-------------------------

Coverage:

* supported by the broader community (not core team) or not supported at all

empty - Not Available/Unknown
-----------------------------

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
| fluentd            | *T*    | *T*    | *T*    | *T*    | *T*    | *T*    |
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
| fluentd            | *CM*   | *CM*   | *CM*   | *CM*   | *CM*   | *CM*   |
+--------------------+--------+--------+--------+--------+--------+--------+

