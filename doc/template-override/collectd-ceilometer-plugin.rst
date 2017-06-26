================================
Collectd-ceilometer-plugin Build
================================

To build the collectd container with collectd-ceilometer-plugin enabled you
need to use the "collectd-ceilometer-plugin-template-overrides.j2" file.

Building Collectd Containers
~~~~~~~~~~~~~~~~~~~~~~~~~~~~

To enable the collectd-ceilometer-plugin you must the following lines to your
kolla-build.conf file. Choose your desired version as appropriate:

  ::

    [collectd-plugin-collectd-ceilometer-plugin]
    type = git
    location = https://github.com/openstack/collectd-ceilometer-plugin.git
    reference = master

Then build the images with the template override file provided in the
``contrib/template-override`` directory.

  ::

   $ kolla-build --template-override /path/to/collectd-ceilometer-plugin-template-overrides.j2 collectd
