..
 This work is licensed under a Creative Commons Attribution 3.0 Unported
 License.

 http://creativecommons.org/licenses/by/3.0/legalcode


===================================
Build Docker image by using Ansible
===================================

Include the URL of your launchpad blueprint:

https://blueprints.launchpad.net/kolla/+spec/ansiblize-dockerfile

Problem description
===================

Kolla use Dockerfile to build the image. But there are many disadvantage of the
Dockerfile.

Dockerfille is almost a bunch of shell scripts. scripts are bad, that why we
using Ansible to deploy the kolla. It is hard to handle the complex environment
in different Linux distro and different distro release.  For example, when need
detect the docker image distro, we are using following trick now.

::
    RUN if [ $(awk '{match($0, /[0-9]+/,version)}END{print version[0]}' /etc/system-release) != "{{ supported_distro_release }}" ]; then \
        echo "Only supported {{ supported_distro_release }} release on {{ base_distro }}"; false; \
    fi \

The scripts is not idempotent. For example, when creating a user, you must test
whether this user exist.

::
    RUN id -u ceph &> /dev/null || useradd --user-group ceph

there ugly and can not be reused. Moreover, the shell script logical is hard to
read and maintain.

Dockerfile is also hard to extend and modify. We have no mechanism to extend
one certain Dockerfile easily now. And it is also hard to change the repository
location, too.

Current Dockerfile also has many useless and meaningless layers, which are
never be shared with others images. Merging these layers into one has much
benefit. For example, it is no need to run some cleanup script at each of
``RUN`` directive. This can be done in the last of the playbooks and can speed
up the build process.

Use cases
---------

There is no much change in the usage. But we implement customization in this
way.

1. Customize the images. This can be done by add a cusome role to the image.
2. Some variable used in the Dockerfile can be easily changed. Like the repository
   location

Proposed change
===============

In the base image, installing the Ansible from the repository at first.  Put
the Ansible Playbooks in each Dockerfile folder. When start the build process,

1. Generate the all the docker images by using Jinja2 template like now.
2. Copy all the custom role and variable files to the Playbooks in the Dokerfile folder.
3. The Playbooks will load the role dynamicly.
3. In the Dockerfile, use ``COPY`` directive to COPY all the playbooks to the container.
4. ``RUN`` the Playbooks in container by using Ansible docker connection plugins
5. Still use the ``include_header`` and ``include_footer`` parameters to give the user
   a chance to change the Dockerfile directives, like ``ENV``, ``LABEL`` and ``CMD`` etc.


Security impact
---------------
none

Performance Impact
------------------
This will speed up the build process.

1. There will be fewer layers than before. 
2. No more need to run many cleanup works.
3. We still use the parent image as now. So the total size of all the image is not changed

Alternatives
------------

1. Still using the current scripts Dockerfile, but hard to maintain, change and
   customization.
2. There is a implementation about the customization[1]. But it is impossible
   to make some custom without touch the kolla code.

Implementation
==============

Assignee(s)
-----------

Primary assignee:
  Jeffrey4l

Milestones
----------

Target Milestone for completion:
    newton-2

Work Items
----------

We should focus on the propose change now. The work item will be list here
after that.

Testing
=======
none

Documentation Impact
====================
We should focus on the propose change now. 

References
==========

* [1] https://review.openstack.org/#/c/326688/
