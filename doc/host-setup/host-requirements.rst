.. _host-requirements:

=========================
Host machine requirements
=========================

The recommended deployment target requirements:

- At least 2 (or more) network interfaces
- At least 8 GB of memory
- At least 40 GB of storage

.. NOTE:: Some commands below may require root permissions (e.g. pip, apt-get).

Recommended Environment
=======================

Kolla can be deployed in virtual machine or on bare metal. If developing or
evaluating Kolla, the community recommends using bare metal, but it's not
required. Continue on to the quickstart for instructions to get started
with deploying OpenStack on bare metal or a virtual machine with Kolla. There
are other deployment environments referenced below in
`Additional Environments`_.

Additional Environments
=======================

If developing Kolla on a system that provides VirtualBox or Libvirt in addition
to Vagrant, use the Vagrant virtual environment documented in
:doc:`vagrant-dev-env`.
