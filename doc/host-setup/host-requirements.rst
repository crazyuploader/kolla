.. _host-requirements:

=========================
Host machine requirements
=========================

The recommended deployment target requirements:

- At least 2 (or more) CPUs
- At least 2 (or more) network interfaces
- At least 8 GB of memory
- At least 40 GB of storage

.. NOTE:: Some commands below may require root permissions (e.g. pip, apt-get).

Recommended Environment
=======================

Kolla can be deployed in virtual machine or on bare metal. If developing or
evaluating Kolla, the community recommends using bare metal, but it's not
required. Follow the instructions in this document to get started with
deploying OpenStack on bare metal or a virtual machine with Kolla. There
are other deployment environments referenced below in
`Additional Environments`_.

Additional Environments
=======================

Two virtualized development environment options are available for Kolla. These
options permit the development of Kolla without disrupting the host operating
system.

If developing Kolla on an OpenStack cloud environment that supports Heat,
follow the :doc:`heat-dev-env`.

If developing Kolla on a system that provides VirtualBox or Libvirt in addition
to Vagrant, use the Vagrant virtual environment documented in
:doc:`vagrant-dev-env`.

Currently the Heat development environment is entirely non-functional. The
Kolla core reviewers have debated removing it from the repository but have
resisted to provide an opportunity for contributors to make Heat usable for
Kolla development. The Kolla core reviewers believe Heat would offer a great
way to develop Kolla in addition to Vagrant, bare metal, or a manually setup
virtual machine.

For more information refer to
`_bug 1562334 <https://bugs.launchpad.net/kolla/+bug/1562334>`__.
