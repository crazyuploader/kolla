..
 This work is licensed under a Creative Commons Attribution 3.0 Unported
 License.

 http://creativecommons.org/licenses/by/3.0/legalcode


=============================
Moving configuration to Kolla
=============================


https://blueprints.launchpad.net/kolla/+spec/config-in-kolla


Problem description
===================

After we split kolla-ansible, we ran into problem of kolla-kubernetes still
having dependency on kolla-ansible just for config generation. It would be good
to make config templates reusable just as docker containers, as they will be
mostly the same and it's easier to keep them in sync between projects as much
as we can.

Proposed change
===============

- Move configuration templates to Kolla under dedicated dir /configs
- Create dependency for both kolla-ansible and kolla-k8s to kolla
- Install kolla as part of kolla-ansible installation
- Refactor current kolla-ansible config tasks to make use of files in kolla
- Create logic to render config templates from kolla in k-k8sh

Alternatives
------------

Keep templates in k-ansible and create copy of them in k-k8s

Implementation
==============

Assignee(s)
-----------

- inc0
- sdake

Milestones
----------
Ocata-3

Work Items
----------

- Remove all ansible-specific variables from templates
- Move templates to kolla
- Change config tasks to use kolla templates
- Create logic in k-k8s to render and use these templates
