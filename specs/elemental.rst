..
 This work is licensed under a Creative Commons Attribution 3.0 Unported
 License.

 http://creativecommons.org/licenses/by/3.0/legalcode

..
 This template should be in ReSTructured text. The filename in the git
 repository should match the launchpad URL, for example a URL of
 https://blueprints.launchpad.net/kolla/+spec/awesome-thing should be named
 awesome-thing.rst .  Please do not delete any of the sections in this
 template.  If you have nothing to say for a whole section, just write: None
 For help with syntax, see http://sphinx-doc.org/rest.html
 To test out your formatting, see http://www.tele3.cz/jbar/rest/rest.html

==========
docker-dsl
==========

https://blueprints.launchpad.net/kolla/+spec/docker-dsl

Operators need near complete customization of Dockerfiles to run with specific
plugins or meet other CI requirements.  This customization should occur outside
of the runtime Dockerfiles since those should be immutable.

Problem description
===================

The current build system lacks many features required by Operators.  The most
significant of these is a simple easy to use mechanism to plug in stuff into
existing containers.  To do that presently the raw Dockerfile.j2 must be
modified.

Use cases
---------
#. Work with all supported distributions: CentOS, Debian, Fedora, Oracle Linux
   and Ubuntu
#. Maintain all metadata relating to a container set in one file in the Kolla
   repository, for a total of 40 container sets.
#. customize list of binary packages installed
#. customize list of from source binary packages installed
#. customize list of from binary binary packages installed
#. customize list of from source source packages installed
#. customize list of gpg signing keys used for either DEB or RPM
#. Work with yum repo RPM files from URI
#. Work with yum repo RAW files
#. Work with apt repo DEB files from URI
#. Work with apt repo RAW files
#. Work with yum packakes RPM files from URI
#. Work with yum packages RAW files
#. Work with apt packakes DEB files from URI
#. Work with apt packages RAW files
#. Work with pip packages from python mirrors
#. Work with proxies
#. Customize files within the container

Proposed change
===============

Introduction of a new DSL: Elemental.  The DSL stores all metadata related
to a container set.  The DSL is minimalistic in nature.  Its sole purpose is
to describe the packages and files that should be placed inside a Dockerfile.
This is not a project to rewrite the world.  This project is about solving
the various problems with our build system as they exist today, specifically
the varying degrees of customization people have bolted onto build.py.  We
need nearly full customization, the definition of which is described in this
specification.

After the DSL is parsed by yaml.loads, it is merged with 1 user-provided override
file called ``elemental-merge.yml`` in /etc/kolla.  If that file is not present
no merging will be done.  A merge will add any keys from elemental_merge.yml to
the global DSL keyspace.

After the merging is complete, a file called ``elemental-override.yml`` in
/etc/kolla is read.  If that file is not present, no overriding will be done.
An override replaces what was there previously in the key with what is in the
override key (and all of its children).   The ``elemental-override.yml`` file
offers a mechanism to delete existing content from Kolla's shipped DSL.

A tool called eparse.py parses the DSL and produces raw Dockerfiles.  The
build.py tool builds the raw Dockerfiles output by eparse.  A third tool is
developed which takes all of the CLI from build.py and includes both build.py
and eparse.py to compose a complete build system.

The processing involves:

#. Read the DSL for each container set
#. Read the /etc/kolla/elemental-merge.yml file
#. Read the /etc/kolla/elemental-override.yml file
#. Merge the DSLs that were originally individual files into one dictionary
#. Any entries in /etc/elemental-merge.yml are merged directly in the dictionary
#. Any top level keys in /etc/elemental-override.yml completely replace any
   keys in the existing parsed dictionary
#. For each container in the DSL:
#. If a repo section exists in the final merged and overridden DSL, repo files
   will be written.  Repo files may be raw files stored on disk, or URI locations
   in which case the distro specific tools will be used to install it.
#. If a gpg_keys section exists in the final merged and overridden DSL, gpg files
   will be written.  Gpg files may be raw files stored on disk, or URI locations
   in which case the distro specific tools will be used to install it.  If the
   gpg_key should be retrieved from a keyserver, the correct Dockerfile commands
   will be written to do that.
#. If a all_packages section exists in the final merged and overridden DSL,
   package install Dockerfile syntax will be written.
#. If a bin_packages section exists in the final merged and overridden DSL,
   package install Dockerfile syntax will be written if building from binary.
#. If a src_packages section exists in the final merged and overridden DSL,
   package install Dockerfile syntax will be written if building from source.
#. If a pip_packages section exists in the final merged and overridden DSL,
   package install Dockerfile syntax will be written if building from source.
#. If a all_commands section exists in the final merged and overridden DSL,
   raw native docker commands will be placed in the Dockerfile.
#. If a bin_commands section exists in the final merged and overridden DSL,
   raw native docker commands will be placed in the Dockerfile.
#. If a src_commands section exists in the final merged and overridden DSL,
   raw native docker commands will be placed in the Dockerfile.
#. An optimization step to de-layer can happen last or at any of these steps.

Security impact
---------------
There is no security impact.

Performance Impact
------------------
The build times will increase less then 5 seconds.

Alternatives
------------
Use include files for jinja2.  I am not sure exactly how this would work for
the 115 containers we have.  I guess we could have a
/etc/kolla/build/neutron-server-custom-repo and repeat that same pattern for
the following list ['bin_commands', 'src_commands', all_commands',
'bin_packages', 'src_packages', 'all_packages', 'repos', 'gpg_keys'] for every
container we have.  The downside of this approach taken to an extreme is
container_images * 8 files would need to be added for customization.  Adding
920 files just for customization seems extremely untidy and will end up looking
alot like a DSL, just spread out all over the filesystem.

The current proof of concept of this plan specifies 4 files be used, instead of
1, meaning we would end up with 460 jinja2 files just in our current
implementation.

I also have concerns about programming errors during making jinja2 customizeable
which apply similarly to this specification.

Implementation
==============

Assignee(s)
-----------

Primary assignee:
  <stdake@cisco.com>

Other Contributors:
  Swapnil Kulkarni(coolsvap)

Can optionally can list additional ids if they intend on doing
substantial implementation work on this blueprint.

Milestones
----------

Target Milestone for completion:
  mitaka-2

Work Items
----------

Testing
=======
Unit tests and our functional gate.

Documentation Impact
====================
The documentation will need to change minimally.

References
==========
The DSL reference::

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
