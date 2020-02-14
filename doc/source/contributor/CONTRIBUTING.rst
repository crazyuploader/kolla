============================
So You Want to Contribute...
============================

For general information on contributing to OpenStack, please check out the
`contributor guide <https://docs.openstack.org/contributors/>`_ to get started.
It covers all the basics that are common to all OpenStack projects: the
accounts you need, the basics of interacting with our Gerrit review system,
how we communicate as a community, etc.

Below will cover the more project specific information you need to get started
with Kolla.

Communication
~~~~~~~~~~~~~~
.. This would be a good place to put the channel you chat in as a project; when/
   where your meeting is, the tags you prepend to your ML threads, etc.

IRC Channel
    ``#openstack-kolla`` (irclogs_)

Mailing list(prefix subjects with ``[kolla]``)
    http://lists.openstack.org/pipermail/openstack-discuss/

Weekly Meetings
    Bi-weekly, on Wednesdays at 08:00 UTC on odd weeks in the
    ``#openstack-kolla`` IRC channel (`meetings logs`_)

Meeting Agenda
    https://wiki.openstack.org/wiki/Meetings/Kolla

Whiteboard
    Keep track of CI gate status, release status, stable backports,
    planning and feature development status.
    https://etherpad.openstack.org/p/KollaWhiteBoard

.. _irclogs: http://eavesdrop.openstack.org/irclogs/%23openstack-kolla/
.. _meetings logs:  http://eavesdrop.openstack.org/meetings/kolla/

Contacting the Core Team
~~~~~~~~~~~~~~~~~~~~~~~~~
.. This section should list the core team, their irc nicks, emails, timezones
   etc. If all this info is maintained elsewhere (i.e. a wiki), you can link
   to that instead of enumerating everyone here.

+-----------------------+---------------+------------------------------------+
| Name                  | IRC           | Email                              |
+=======================+===============+====================================+
| `Christian Berendt`_  | berendt       | berendt@betacloud-solutions.de     |
+-----------------------+---------------+------------------------------------+
| `Dincer Celik`_       | osmanlicilegi | hello@dincercelik.com              |
+-----------------------+---------------+------------------------------------+
| `Eduardo Gonzalez`_   | egonzalez     | dabarren@gmail.com                 |
+-----------------------+---------------+------------------------------------+
| `Jeffrey Zhang`_      | Jeffrey4l     | jeffrey.zhang@99cloud.net          |
+-----------------------+---------------+------------------------------------+
| `Marcin Juszkiewicz`_ | hrw           | marcin.juszkiewicz@linaro.org      |
+-----------------------+---------------+------------------------------------+
| `Mark Goddard (PTL)`_ | mgoddard      | mark@stackhpc.com                  |
+-----------------------+---------------+------------------------------------+
| `Michal Nasiadka`_    | mnasiadka     | mnasiadka@gmail.com                |
+-----------------------+---------------+------------------------------------+
| `Radoslaw Piliszek`_  | yoctozepto    | radoslaw.piliszek@gmail.com        |
+-----------------------+---------------+------------------------------------+
| `Surya Prakash`_      | spsurya       | singh.surya64mnnit@gmail.com       |
+-----------------------+---------------+------------------------------------+
| `caoyuan`_            | caoyuan       | cao.yuan@99cloud.net               |
+-----------------------+---------------+------------------------------------+

.. _Christian Berendt: https://launchpad.net/~berendt
.. _Dincer Celik: https://launchpad.net/~osmanlicilegi
.. _Eduardo Gonzalez: https://launchpad.net/~egonzalez90
.. _Jeffrey Zhang: https://launchpad.net/~jeffrey4l
.. _Marcin Juszkiewicz: https://launchpad.net/~hrw
.. _Mark Goddard (PTL): https://launchpad.net/~mgoddard
.. _Michal Nasiadka: https://launchpad.net/~mnasiadka
.. _Radoslaw Piliszek: https://launchpad.net/~yoctozepto
.. _Surya Prakash: https://launchpad.net/~confisurya
.. _caoyuan: https://launchpad.net/~caoi-yuan

New Feature Planning
~~~~~~~~~~~~~~~~~~~~
.. This section is for talking about the process to get a new feature in. Some
   projects use blueprints, some want specs, some want both! Some projects
   stick to a strict schedule when selecting what new features will be reviewed
   for a release.

New feature will be discussed via IRC or ML (with [kolla] prefix).
Kolla team uses blueprints in `Launchpad`_ to manage the new features.

Adding a new service
~~~~~~~~~~~~~~~~~~~~

Kolla aims to both containerise and deploy all services within the OpenStack
ecosystem. This is a constantly moving target as the ecosystem grows, so these
guidelines aim to help make adding a new service to Kolla a smooth experience.

The image
---------

Kolla follows `Best practices for writing Dockerfiles
<https://docs.docker.com/engine/userguide/eng-image/dockerfile_best-practices/>`__
when designing and implementing services where at all possible.

We use ``jinja2`` templating syntax to help manage the volume and complexity
that comes with maintaining multiple Dockerfiles for multiple different base
operating systems.

Images should be created under the ``docker`` directory. OpenStack services
should inherit from the provided ``openstack-base`` image, while supporting and
infrastructure services (for example, mongodb) should inherit from ``base``.

Services consisting of only one service should be placed in an image named the
same as that service, for example, ``horizon``. Services that consist of
multiple processes generally use a base image and child images, for example,
``glance-base``, ``glance-api``, and ``glance-registry``.

Jinja2 'blocks' are employed throughout the Dockerfile's to help operators
customise various stages of the build (refer to :ref:`Dockerfile Customisation
<dockerfile-customisation>`)

Some of these blocks are free form however, there are a subset that should be
common to every Dockerfile. The overall structure for a multi container service
is as follows:

.. code-block:: console

   FROM {{ namespace }}/{{ image_prefix }}openstack-base:{{ tag }}
   LABEL maintainer="{{ maintainer }}" name="{{ image_name }}" build-date="{{ build_date }}"

   {% block << service >>_header %}{% endblock %}

   {% import "macros.j2" as macros with context %}

   << binary specific steps >>

   << source specific steps >>

   << common steps >>

   {% block << service >>_footer %}{% endblock %}
   {% block footer %}{% endblock %}

.. note::

   The generic footer block ``{% block footer %}{% endblock %}`` should not be
   included in base images (for example, glance-base).

.. _Launchpad: https://blueprints.launchpad.net/kolla

Task Tracking
~~~~~~~~~~~~~~
.. This section is about where you track tasks- launchpad? storyboard? is there
   more than one launchpad project? what's the name of the project group
   in storyboard?

We track our tasks in Launchpad

   https://bugs.launchpad.net/kolla

Reporting a Bug
~~~~~~~~~~~~~~~
.. Pretty self explanatory section, link directly to where people should report bugs for
   your project.

You found an issue and want to make sure we are aware of it? You can do so
`HERE`_.

.. _HERE: https://bugs.launchpad.net/kolla

Getting Your Patch Merged
~~~~~~~~~~~~~~~~~~~~~~~~~
.. This section should have info about what it takes to get something merged. Do
   you require one or two +2's before +W? Do some of your repos require unit
   test changes with all patches? etc.

All changes proposed to Kolla require two +2 votes from core reviewers before
+W. We also require a release note on most changes, Kolla uses the following
release notes sections:

- ``features`` --- for new features or functionality; these should ideally
  refer to the blueprint being implemented;
- ``fixes`` --- for fixes closing bugs; these must refer to the bug being
  closed;
- ``upgrade`` --- for notes relevant when upgrading from previous version;
  these should ideally be added only between major versions; required when
  the proposed change affects behaviour in a non-backwards compatible way or
  generally changes something impactful;
- ``deprecations`` --- to track deprecated features; relevant changes may
  consist of only the commit message and the release note;
- ``prelude`` --- filled in by the PTL before each release or RC.

Other release note types may be applied per common sense.
Each change should include a release note unless being a ``TrivialFix``
change or affecting only docs or CI. Such changes should `not` include
a release note to avoid confusion.
Remember release notes are mostly for end users which, in case of Kolla,
are OpenStack administrators/operators.
In case of doubt, the core team will let you know what is required.

To add a release note, run the following command:

.. code-block:: console

   tox -e venv -- reno new <summary-line-with-dashes>

All release notes can be inspected by browsing ``releasenotes/notes``
directory.

To generate release notes in HTML format in ``releasenotes/build``, run:

.. code-block:: console

   tox -e releasenotes

Note this requires the release note to be tracked by ``git`` so you
have to at least add it to the ``git``'s staging area.

Project Team Lead Duties
------------------------
.. this section is where you can put PTL specific duties not already listed in
   the common PTL guide (linked below)  or if you already have them written
   up elsewhere, you can link to that doc here.

All common PTL duties are enumerated here in the `PTL guide <https://docs.openstack.org/project-team-guide/ptl.html>`_.
Kolla specific PTL duties are listed in `Kolla PTL guide <https://docs.openstack.org/kolla/latest/contributor/ptl-guide.html>`_.
