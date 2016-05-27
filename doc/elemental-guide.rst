.. elemental:

============================================
Elemental: Kolla's Dockerfile generation DSL
============================================

Overview
========
Kolla has undergone several transitions of Dockerfile generation incuding
the following:

1. Kolla used raw Dockerfiles and a shell script to build - variable
   replacement was done with @@VARIABLE@@ by the shell script
2. Kolla built a python build tool that built the raw Dockerfiles using
   correct depepdenciess.
3. Kolla changed all the raw Dockerfiles to jinja2 files to solve multi-distro
   implementation issues.  Previously we used symlinks which were unmanageable.
4. Kolla changed the build tool to work with the raw jinja2 files.

Now Kolla does not allow the ability to customize our images.  The current
customizations require ``hacky`` implementations all over build.py and a
bunch of black magic in the Dockerfiles themselves, for example, to do something
basic like import a from-source plugin.  From binary plugin doesn't work at
all.

THe Solution
------------
The kolla community plans to go through another iteration of our Dockerfile
eneration, this time describing only the metadata required to build the
Dockefiles for consumption by docker build in YAML DSL.  The YAML DSL
will provie full merging and overidding capability in two files, and the
implementation, in comparison to the current 5+ ways Kolla customization
works today is vastly simplified.

The DSL for the base container, arguably our most complex container, is
structured as follows::

base:
  all_common_commands:
    - first command run on all distro variants from source or from binary
    - second command run on all distro variants from source or from binary
    - ...
  bin_common_commands:
    - first command run on all distro variants from binary
    - second command run on all distro variants from binary
    - ...
  src_common_commands:
    - first command run on all distro variants from source
    - second command run on all distro variants from source
    - ...
  root: the root location from the docker directory where this container
        should be built
  centos:
    parent: The parent image used to build this image - in this case centos:7
    repos:
      - First CentOS repository
      - Second CentOS repository
      - ...
    gpg_keys:
      - First gpg key
      - Second gpg key
      - ...
    all_packages:
      - First package to be installed from RPM from binary or source
      - Second package to be installed from RPM from binary or source
      - ...
    bin_packages:
      - First package to be installed from RPM from binary
      - Second package to be installed from RPM from binary
      - ...
    src_packages:
      - First package to be installed from RPM from source
      - Second package to be installed from RPM from source
      - ...
    all_commands:
      - first command run on this distro variants from source or from binary
      - second command run on this distro variants from source or from binary
      - ...
     bin_commands:
      - first command run on this distro variant from binary
      - second command run on this distro variant from binary
      - ...
  src_commands:
    - first command run on this distro variant from source
    - second command run on this distro variant from source
    - ...
  debian:
    same structure as centos
  fedora:
    same structure as centos
  oracleinux:
    same structure as centos
  rhelosp:
    same structure as centos
  ubuntu:
    same structure as centos

Every elemental.yml file should follow this structure to be considered
mergeable for Kolla.

Parser Details
==============
In the repo section, the parser is smart enough to determine if the file 
is a http URI, or a .repo file (RPM variants), or a .list file (DEB variants)
and do the proper thing with it.

In the gpg_keys section, the parser is smart enough to determine if the file
is a http URI, or a local file on the filesystem, or a key to be obtained
via the Ubuntu keyserver.

Very few keys are mandatory.  If they are not present, they just won't be
rendered in the temporary Dockerfile to be used by build.py.

Merging Customization
=====================
The operator provides a file /etc/kolla/elemental-merge.yml.  The build.py
tool will take that file and merge it with the elemental.yml files on the
disk.  In this way, any custom packages may be included in the built
Docker containers.

Overriding Customization
========================
The operator provides a file /etc/kolla/elemental-override.yml.  The build.py
tool will take the kolla provided elemental.yml files, the elemental-merge.yml
file, delete any sections from that merged contents that are present in the
override fie, and use the override values instead.

Conclusion
==========
Using the EKD (Elemental Kolla DSL), Kolla can completely customize every
aspect of image building.  In the future, it should be possible to provide
custom parsers which optimize the building of Dockerifles based upon operator
desires.


