================================
Collectd-ceilometer-plugin Build
================================

To build the collectd container with the collectd-ceilometer plugin enabled you
need to use the "collectd-ceilometer-plugin-template-overrides.j2" file.
The template override enables collectd with the correct plugin installed in the
container.

Building Collectd Containers
~~~~~~~~~~~~~~~~~~~~~~~~~~~~

To enable the collectd-ceilometer-plugin within the collectd container, build
your images using the template-override file mentioned above:

  ::

   $ kolla-build --template-override /path/to/collectd-ceilometer-plugin-template-overrides.j2

You also have to edit your globals.yml file before you deploy your containers.

Edit the following lines in that file, depending on which plugins from the
collectd-ceilometer-plugin repo you want to enable. Enable ceilometer, gnocchi
and/or aodh respectively:

  ::

   enable_collectd: "yes"
   enable_ceilometer: "yes"
   enable_gnocchi: "yes"
   enable_aodh: "yes"

By default ceilometer uses mongodb as a backend for ceilometer. If you are
using this plugin it is you should change this to gnocchi.

  ::

   ceilometer_database_type: "gnocchi"
   ceilometer_event_type: "gnocchi"

In addition to this you should configure collectd to read additional
configuration files so that it can utilize these plugins.

  ::

    enable_collectd_plugins: "yes"

By default these will be read from "/etc/kolla/config/", if you wish to change
this location in your globals.yml edit the following line as well.

 ::

   node_custom_config: "/path/to/additional_configs"

 .. note::

    All .conf files will be read from this location.


Additional Configuration Files
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

From the collectd-ceilometer-plugin repo copy your desired .conf files from
``etc/collectd.conf.d/`` to the location defined by ``node_custom_config`` in
your globals.yml file.
Edit the following options in either your collectd-ceilometer-plugin.conf,
collectd-gnocchi-plugin.conf or collectd-aodh-plugin.conf files:

* Set the ModulePath:

  ::

    ModulePath "/collectd-ceilometer-plugin"

* Set the OS_AUTH_URL:

  ::

    OS_AUTH_URL "<OS_AUTH_URL>"


Both of these settings should match your kolla deployment.

