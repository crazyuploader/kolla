============================
Heat development environment
============================

There are 3 type of networks:

* access

  This network is used to access all instances.

* internal

  This network is used as internal network for Kolla.

* external

  This network is used as external network for Kolla.

There are 5 type of instances:

* storage
* compute
* control
* network
* master

Requirements
============

To be able to run this Heat environment you 

Configuration
=============

Credentials file
----------------

Parameters
----------

.. code::

   IMAGE="Ubuntu 16.04 (Xenial Xerus)"
   FLAVOR="t2-c1-m1-d8"
   KEYNAME="berendt"
   NETWORK="public"
   ROUTER="b1systems_default_router"

   COUNT_NETWORK=3
   COUNT_STORAGE=3
   COUNT_COMPUTE=3
   COUNT_CONTROL=3

   NAME=kolla
