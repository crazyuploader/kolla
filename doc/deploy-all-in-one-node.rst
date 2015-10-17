Deploy OpenStack all in one node using Ansible
==============================================


Deploy OpenStack to ubuntu host(ubuntu docker image)
----------------------------------------------------

Note : These steps are valid for any distro. 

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

To build the images - use following steps

1.  Clone the kolla repository and copy kolla config to ``"/etc"``:

    git clone https://github.com/openstack/kolla
    cd kolla
    sudo cp -rf etc/kolla/ /etc/

And modify the file, ``"/etc/kolla/globals.yml"``. Do the below tasks.

- Set ``"kolla_base_distro"`` to ``"ubuntu"``.
- Set ``"kolla_install_type"`` to ``"source"``.
- Set ``"docker_registry"`` to ``"172.22.2.81:4000"``.
- Set ``"docker_insecure_registry"`` to ``"True"``.
- Set ``"docker_pull_policy"`` to ``"missing"``.


Note : If you are building on other distros  Modify it accordingly
       Currenly supported distros are fedora / centos / oraclelinux / ubuntu

Note : For Docker Insecure Registry Config, The guide assumes that the 
       IP of the machine running Docker registry is 172.22.2.81:4000 (Modify it if required)
       In Ubuntu, add --insecure-registry 172.22.2.81:4000 to DOCKER_OPTS in /etc/default/docker.
       In CentOS, set INSECURE_REGISTRY to --insecure-registry 172.22.2.81:4000 in /etc/sysconfig/docker.

- Verify network_interface: "eth0" is correctly configured.
  (It should be primary network_interface.Use ifconfig to display the interface. 
  Replace with correct primary interface name, e.g. if primary interface is enp5s0f0, replace  eth0 with enp5s0f0)


- Verify neutron_external_interface: "eth1" is correctly configured.
  (It should be secondary network_interface. Use ifconfig to display the interface. 
   Replace with correct secondary interface name e.g. if secondary interface is enp5s0f1, replace  eth1 with enp5s0f1)

- Change kolla_internal_address value. 
  Specify an unissued IP address in the deployment environment
  (It should be  free address on primary network.  Select a range from rfc5737 
  e.g. 10.10.10.254 )

Note - network_interface is needed to contain the IP address 
       neutron_external_interface does not need
Note - These  seeting in globals.xml overrides default settings  
       Deafult settings are defined in ansible/group_vars/all.yml


2.  Run registry on localhost (Public port = 4000 / Docker port 5000)
    sudo docker run -d -p 4000:5000 --restart=always --name registry registry


3.  Build the images 
    sudo tools/build.py -n 172.22.2.81:4000/kollaglue --base ubuntu  --type source --debug --no-cache

Note - If any configuration is changes, modify the build command accordingly.

After successful build (Without error), You should get all the images in docker. 
(It takes around 2 hrs to first time build all the images on normal network)

To verify the docker images in local registry -
    docker images | grep "172.22.2.81:4000/kollaglue"
    docker ps | grep "172.22.2.81:4000/kollaglue"

Note - Do not run next steps, untill all errors resolved in build process.	

4.  Now you are ready to deploy OpenStack. Run ansible playbook
    sudo tools/kolla-ansible ansible/inventory/all-in-one ansible/site.yml deploy

Note: If any error is found, please verify configuration in /etc/kolla/glbals.yml

5.   After successful deployment, Lauch Horizon
     http://<kolla_internal_address>  

Note: kolla_internal_address  is the address you configured for your OpenStack installation
      default openstack login is "admin/password"

Note: Deployment takes between 10 and 15 minutes from

a local private registry on gigabit networks.

Ref: For more details on local Registry deployment
.. _DeployingRegistryServer: https://docs.docker.com/registry/deploying/
