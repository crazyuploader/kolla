=================
How To Contribute
=================

Basics
~~~~~~

* Our source code is hosted on `OpenStack GitHub`_, but pull requests submitted
  through GitHub will be ignored. Bugs should be filed on launchpad_,
  not GitHub.

* Please follow OpenStack `Gerrit Workflow`_ to to contribute to Kolla.

* Note the branch you're proposing changes to. ``master`` is the current focus
  of development, use ``stable/VERSION`` for proposing an urgent fix, where
  ``VERSION`` is the current stable series.

* Please file a launchpad_ blueprint for any significant code change and a bug
  for any significant bug fix or add a TrivialFix tag for simple changes.

* We don't recommend to have launchpad blueprint or bug for documentation
  changes. Neither TrivialFix is required for the same.

.. _OpenStack GitHub: https://github.com/openstack/kolla
.. _Gerrit Workflow: http://docs.openstack.org/infra/manual/developers.html#development-workflow
.. _launchpad: https://bugs.launchpad.net/kolla

Development Environment
~~~~~~~~~~~~~~~~~~~~~~~

* Please follow our `quickstart`_ to deploy your environment and test your changes

.. _quickstart: http://docs.openstack.org/developer/kolla/quickstart.html
