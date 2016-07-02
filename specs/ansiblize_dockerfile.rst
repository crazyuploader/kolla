..
 This work is licensed under a Creative Commons Attribution 3.0 Unported
 License.

 http://creativecommons.org/licenses/by/3.0/legalcode

=================================
Build Docker image using Ansible
=================================

Include the URL of your launchpad blueprint:

https://blueprints.launchpad.net/kolla/+spec/ansiblize-dockerfile

Problem description
===================

Kolla uses Dockerfiles to build the images. But there are many disadvantage to
using Dockerfile.

1. Dockerfille is almost like a bunch of shell scripts and shell scripts are 
   bad, that is why Ansible is being used to deploy Kolla. 
2. It is hard to handle the complex environments put forward by different Linux 
   distros and their releases.  For example, when we need to detect the docker 
   image distro, we are using following trick now.

::
    RUN if [ $(awk '{match($0, /[0-9]+/,version)}END{print version[0]}' /etc/system-release) != "{{ supported_distro_release }}" ]; then \
        echo "Only supported {{ supported_distro_release }} release on {{ base_distro }}"; false; \
    fi \

The above script is not idempotent. Another example, when creating a user, you 
must test whether that particular user exist.

::
    RUN id -u ceph &> /dev/null || useradd --user-group ceph

These scripts are ugly and cannot be reused. Moreover, the logic of shell 
scripts are hard to understand and difficult to maintain.

Dockerfiles are also hard to extend and modify. As of now we have no mechanism 
to extend a certain Dockerfile easily. And it is also hard to change the 
repository location too.

Current Dockerfile also has many useless and meaningless layers, which are
never shared with others images. Merging these layers into one has a lot of
benefits. For example, it is not required to run some cleanup script at each
``RUN`` directive. This can be done towards the end of the playbooks and can 
speed up the build process.

Use cases
---------

There is no much change in the usage. But we will implement customization in the
following ways.

1. Customize the images. This can be done by adding a custom role to the image.
2. Some variable used in the Dockerfile should be able to be changed easily. For
   example  the repository location.

Proposed change
===============

In the base image,
1. install the Ansible from the repository.
2. Put the Ansible Playbooks in each Dockerfile folder.

And when the build process is started,

1. Generate all the docker images using Jinja2 templates like now.
2. Copy all the custom role and variable files to the Playbooks in the Dokerfile
   folder.
3. The Playbooks will load roles dynamically.
3. In the Dockerfile, use ``COPY`` directive to COPY all the playbooks to the 
   container.
4. ``RUN`` the Playbooks in container by using Ansible docker plugins
5. Continue to use the ``include_header`` and ``include_footer`` parameters to 
   give the user a chance to change the Dockerfile directives, like ``ENV``, 
   ``LABEL`` and ``CMD`` etc.


Security impact
---------------
none

Performance Impact
------------------
Due to the following the build process will be faster.
1. There will be fewer layers than before.
2. Lesser cleanup tasks.
3. Still uses the parent image as it is now. So the total size of all the image
   is not changed

Alternatives
------------

1. Use the current scripts and Dockerfile, but this will be hard to maintain, 
   change and customize.
2. There is a implementation about the customization[1]. But it is impossible
   to make some custom changes without touching the kolla code.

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

We should focus on the proposed change now. The work item will be listed here
after that.

Testing
=======
none

Documentation Impact
====================
We should focus on the proposed change now.

References
==========

* [1] https://review.openstack.org/#/c/326688/
