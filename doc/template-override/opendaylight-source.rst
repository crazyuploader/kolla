OpenDaylight Source build
-------------------------

Ubuntu Linux does not provide packages for OpenDaylight.
To install OpenDaylight on Ubuntu or with a different
version then is currently packaged, a source build
(technically using a prebuilt binary package) is required.

Building OpenDaylight containers from source
============================================

- Append the following to /etc/kolla/kolla-build.conf to select the version
  of OpenDaylight to use for your source build.

kolla-build.conf
________________
::

    [opendaylight]
    type = url
    location = https://nexus.opendaylight.org/content/repositories/opendaylight.release/org/opendaylight/integration/distribution-karaf/0.5.2-Boron-SR2/distribution-karaf-0.5.2-Boron-SR2.tar.gz

- Change opendaylight_distro in template-override to match the version folder
  (for "distribution-karaf-0.5.2-Boron-SR2.tar.gz" use "distribution-karaf-0.5.2-Boron-SR2"
  used in kolla-build.conf
- To build the container execute the follow command:
    tools/build.py --template-override \
    contrib/template-override/opendaylight-template-overrides.j2 opendaylight

Deploy Opendaylight
===================

To deploy 'Opendaylight + OpenvSwitch' instead of 'OpenvSwitch + Neutron Agent'
configure /etc/kollaglobal.yml as follows.

kollaglobal.yml
_______________
::

    ###############################
    # Neutron - Networking Options
    ###############################
    neutron_plugin_agent: "opendaylight"

    ###############################
    #  OpenDaylight
    ###############################
    opendaylight_mechanism_driver: "opendaylight_v2"

    ####################
    # OpenStack options
    ####################
    enable_opendaylight: "yes"
