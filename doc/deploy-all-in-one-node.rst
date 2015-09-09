Deploy Openstack all in one node using Ansible
==============================================


Deploy Openstack to ubuntu host(ubuntu docker image)
----------------------------------------------------



The machine minimal requirements:

- two network interfaces.

The machine recommended requirements:

- two network interfaces.
- more than 8gb main memory.
- at least 40gb disk space.

Since ansible uses ssh to deploy Openstack, make sure you can use root to login the host via ssh without password.
Also, run the command, ``"docker run -i -t --net=host ubuntu su"`` to check if there are any issues in your docker environment.
If the command display "su: System error", there are some issue in your docker environment.
Try to upgrade you kernel or docker.

The guide assumes that you have build images using the following command.

::

    tools/build.py -n 172.22.2.81:5000/kollaglue --base ubuntu --type source --push

The IP, "172.22.2.81", is the host running private docker registry.
If you don't have private docker registry, read the document DeployingRegistryServer_.

First, add ``--insecure-registry 172.22.2.81:5000`` to ``DOCKER_OPTS`` in ``/etc/default/docker``.
And restart the docker service. So docker can pull image from your private docker registry.

Copy all kolla config to ``"/etc"``, And modify the file, ``"/etc/kolla/globals.yml"``. Do the below tasks.

- Set ``"kolla_base_distro"`` to ``"ubutnu"``.
- Set ``"kolla_install_type"`` to ``"source"``.
- Set ``"docker_registry"`` to ``"172.22.2.81:5000"``.
- Set ``"docker_insecure_registry"`` to ``"True"``.

Change the following values if needed:

- network_interface
- neutron_external_interface
- kolla_internal_address

After doing these tasks, just run the following command

::

    tools/kolla-ansible -i ansible/inventory/all-in-one -p ansible/site.yml deploy

And just wait it to finish. :)


.. _DeployingRegistryServer: https://docs.docker.com/registry/deploying/
