================================
Collectd-ceilometer-plugin Build
================================

To enable the collectd-ceilometer-plugin you must use the
``collectd-ceilometer-plugin-template-overrides.j2`` template-override file.
This plugin enables you to send data from collectd to either ceilometer or
gnocchi, or collectd notifications to aodh. This depends on the configuration
options that you set.

For more information on this plugin please refer to the following repo:
https://github.com/openstack/collectd-ceilometer-plugin

Building Collectd Containers
~~~~~~~~~~~~~~~~~~~~~~~~~~~~

To enable the collectd-ceilometer-plugin you must add the following lines to
your kolla-build.conf file. Choose your desired version as appropriate:

  ::

    [collectd-plugin-collectd-ceilometer-plugin]
    type = git
    location = https://github.com/openstack/collectd-ceilometer-plugin.git
    reference = master

Then build the images with the template override file provided in the
``contrib/template-override`` directory.

  ::

   $ kolla-build --template-override /path/to/collectd-ceilometer-plugin-template-overrides.j2 collectd
