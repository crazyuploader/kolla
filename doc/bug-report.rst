Please fill out the following fileds when reporting bug.

Image sha: If kolla-ansible pull images from kollaglue in Docker Hub, fill the field.
The argument of build.py: If kolla-ansible pull images which are built by yourself, fill the field.
The field you changed in kolla-build.conf: If kolla-ansible pull images which are built by yourself, fill the field.
The git commit id of kolla: To find out which version of kolla-ansible was used, the git commit id is needed.
Inventory: all-in-one or multinode

# The image sha of the container could be found using the following command.
`` $ docker inspect <your-conatiner-id>|grep Image|head -n 1 ``
