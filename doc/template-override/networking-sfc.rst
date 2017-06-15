====================
Networking-Sfc Build
====================

To build your neutron images wiht networking-sfc enabled you need to use the
`networking-sfc-template-overrides,j2` file. It will allow networking-sfc to
be install with the neutron-server container as a plugin.

Building Networking-Sfc Containers
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

To build the containers you can either specify the loaction of the
template-override file in your kolla-build.conf by including the following:

::

  template_override = /path/to/template-overrides.j2

Or you can specify the template on the command line when you build the images:

::

  $ kolla-build --template-override contrib/template-override/networking-sfc-template-overrides.j2
