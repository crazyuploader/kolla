==============
Making reviews
==============

Ansible roles
=============

Logrotation
-----------

* For OpenStack services there should be a ``cron-logrotate-PROJECT.conf.j2``
  template file in ``ansible/roles/common/templates`` with the following
  content:

.. code::

   "/var/log/kolla/PROJECT/*.log"
   {
   }

* For OpenStack services there should be a entry in the ``services`` list
  in the ``cron.json.j2`` template file in ``ansible/roles/common/templates``.

Docker images
=============
