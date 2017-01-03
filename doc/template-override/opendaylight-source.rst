==================
OpenDaylight Build
==================

To build OpenDaylight, use of a template override
"opendaylight-template-overrides.j2" is needed.
The template override enables OpenDaylight use
with OpenStack by installing required networking-odl
plugin in neutron-server container.

To install a different version of OpenDaylight then packages provide
a source build (technically uses a prebuilt binary package) is required.

Building OpenDaylight Containers
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~


- For source builds append the following to /etc/kolla/kolla-build.conf,
  selecting the version of OpenDaylight to use for your source build.
- Change opendaylight_distro to match the folder where
  opendaylight build resides. For example, if using prebuilt archive from OpenDaylight downloads,
  "distribution-karaf-0.5.2-Boron-SR2.tar.gz" use
  "distribution-karaf-0.5.2-Boron-SR2"
kolla-build.conf
________________
::


    opendaylight_distro = distribution-karaf-0.5.2-Boron-SR2
    [opendaylight]
    type = url
    location = https://nexus.opendaylight.org/content/repositories/opendaylight.release/org/opendaylight/integration/distribution-karaf/0.5.2-Boron-SR2/distribution-karaf-0.5.2-Boron-SR2.tar.gz

- To build the container (source or binary) execute the follow command:
  kolla-build --template-override \
  contrib/template-override/opendaylight-template-overrides.j2 opendaylight
