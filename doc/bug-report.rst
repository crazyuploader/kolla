Please use the following template when filing a bug:

Image SHA: If kolla-ansible pulls images from kollaglue in Docker Hub, please enter the SHA in the field.

build.py arguments: If the used images are built on the local deployment, please specify the build.py arguments.

kolla-build.conf changes: If the used images are built on the local deployment, please specify the kolla-build.conf arguments which have been customized.

Kolla repository git SHA: To find out which version of kolla-ansible was used, the git SHA is needed.

inventory type: all-in-one or multinode

Version of Ansible/Docker/docker-py:

The number of controller node and compute node:

Distribution and Version for deploy node and deployment targets:

# The image SHA of the container could be found using the following command.
`` $ docker inspect <your-conatiner-id>|grep Image|head -n 1 ``
