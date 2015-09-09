Deploy OpenStack all in one node using Ansible
==============================================


Deploy OpenStack to ubuntu host(ubuntu docker image)
----------------------------------------------------



The machine minimal requirements:

- two network interfaces.

The machine recommended requirements:

- two network interfaces.
- more than 8gb main memory.
- at least 40gb disk space.

To verify your Ubuntu kernel is sufficient to operate Kolla, run the command:

::

    # docker run -i -t --net=host ubuntu su

If the command displays "su: System error",
you hit the DockerBug_. This is a possible way to solve the issue:

::

    # apt-get install linux-image-generic-lts-vivid
    # reboot



The guide assumes that you have build images using the following command.

::

    # tools/build.py -n 172.22.2.81:5000/kollaglue --base ubuntu --type source --push

The IP, "172.22.2.81", is the host running private docker registry.
If you don't have a private docker registry,
read the document DeployingRegistryServer_.

First, add ``--insecure-registry 172.22.2.81:5000``
to ``DOCKER_OPTS`` in ``/etc/default/docker``.
And restart the docker service.
So docker can pull image from your private docker registry.

Clone the kolla repository and copy kolla config to ``"/etc"``:

::

    # git clone https://github.com/stackforge/kolla
    # cd kolla
    # cp -rf etc/kolla/ /etc/

And modify the file, ``"/etc/kolla/globals.yml"``. Do the below tasks.

- Set ``"kolla_base_distro"`` to ``"ubuntu"``.
- Set ``"kolla_install_type"`` to ``"source"``.
- Set ``"docker_registry"`` to ``"172.22.2.81:5000"``.
- Change kolla_internal_address value. Specify an unused IP address in your network
  to act as a VIP for kolla_internal_address.

Change the following values if needed:

- network_interface
- neutron_external_interface

After doing these tasks, just run the following command in kolla directory:

::

    # tools/kolla-ansible -i ansible/inventory/all-in-one -p ansible/site.yml deploy

And just wait for it to finish. :)


.. _DeployingRegistryServer: https://docs.docker.com/registry/deploying/
.. _DockerBug: https://github.com/docker/docker/issues/5899
