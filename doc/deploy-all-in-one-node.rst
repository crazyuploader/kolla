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

It is generally a good idea to run a recent kernel. On Ubuntu LTS::

    sudo apt-get install linux-image-generic-lts-vivid
    sudo reboot

The guide assumes that you have build images using the following command.

::
<<<<<<< HEAD

    tools/build.py --registry 172.22.2.81:4000 --base ubuntu --type source --push

The IP, "172.22.2.81", is the host running private docker registry.
To deploy a private docker registry,
please read the document  DeployingRegistryServer_.

First, add ``--insecure-registry 172.22.2.81:4000``
to ``DOCKER_OPTS`` in ``/etc/default/docker``.
And restart the docker service.
This will permit Docker to pull from the deployment's private registry.

Clone the kolla repository and copy kolla config to ``"/etc"``:

::

=======
To build the images - use following steps
1.  Clone the kolla repository and copy kolla config to ``"/etc"``:
>>>>>>> 7c58f82... BUG:1502633: Imroving the all-in-one Deployment document
    git clone https://github.com/openstack/kolla
    cd kolla
    sudo cp -rf etc/kolla/ /etc/

And modify the file, ``"/etc/kolla/globals.yml"``. Do the below tasks.

- Set ``"kolla_base_distro"`` to ``"ubuntu"``.
- Set ``"kolla_install_type"`` to ``"source"``.
- Set ``"docker_registry"`` to ``"localhost:5010"``.
- Set ``"docker_insecure_registry"`` to ``"True"``.
- Set ``"docker_pull_policy"`` to ``"missing"``.

- Verify network_interface: "eth0" is correctly configured.
  (It should be primary network_interface. 
   Use ifconfig to display the interface. Replace with correct primary interface name
   e.g. if primary interface was enp5s0f0, replace  eth0 with enp5s0f0)
- Verify neutron_external_interface: "eth1" is correctly configured.
  (It should be secondary network_interface. 
   Use ifconfig to display the interface. Replace with correct secondary interface name
   e.g. if primary interface was enp5s0f1, replace  eth1 with enp5s0f1)

- Change kolla_internal_address value. 
  Specify an unissued IP address in the deployment environment
  (It should be  free address on primary network. 
   e.g. your primary network 10.1.2 / 24, Choose an address in this range which is not pinging)


Note - These  seeting in globals.xml overrides default settings  
Deafult settings are defined in ansible/group_vars/all.yml


2.  Run registry on localhost (Public port = 5010 / Docker port 5000)
    sudo docker run -d -p 5010:5000 --restart=always --name registry registry


3.  Build the images and 
    sudo tools/build.py -n localhost:5010/kollaglue --base ubuntu  --type source --debug --no-cache

After successful build (Without error), You should get all the images in docker. 
(It takes around 2 hrs to first time build all the images on normal network)
To verify the docker images in local registry -
    docker images | grep  "localhost:5010/kollaglue"
    docker ps | grep  "localhost:5010/kollaglue"

Note - Do not run next steps, untill all errors resolved in build process.
	

4.  Now you are ready to deploy OpenStack. Run ansible playbook
    sudo tools/kolla-ansible -i ansible/inventory/all-in-one -p ansible/site.yml deploy


Note: If any error is found, please verify configuration in /etc/kolla/glbals.yml

5.   After successful deployment, Lauch openstack
     https://<kolla_internal_address>  

Note: kolla_internal_address  is the address you configured for your OpenStack installation
      default openstack login is "admin/password"


Note: Deployment takes between 10 and 15 minutes from

a local private registry on gigabit networks.

Ref: For more details on local Registry deployment
.. _DeployingRegistryServer: https://docs.docker.com/registry/deploying/

