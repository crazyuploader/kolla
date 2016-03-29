Kuryr in Kolla
==============

"Kuryr is a Docker network plugin that uses Neutron to provide networking
services to Docker containers. It provides containerised images for the common
Neutron plugins" [1]. Kury requires at least Keystone and neutron. Kolla makes
kuryr deployment faster and accessible.

Requirements
------------

* A minimum of 3 hosts for a vanilla deploy

Preparation and Deployment
--------------------------

To allow docker daemon connect to the consul client, add the following in the docker.server
file.

::

  ExecStart= -H tcp://0.0.0.0:2375 -H unix:///var/run/docker.sock --cluster-store=consul://172.16.1.13:8500  --cluster-advertise=172.16.1.13:2375

Deploy the OpenStack cloud and kuryr network plugy

::

  kolla-ansible kuryr

Create a Virtual Network
--------------------------------

::

    docker network create -d kuryr --ipam-driver=kuryr --subnet=10.1.0.0/24 --gateway=10.1.0.1 docker-net1

To list the created network,

::

    docker network ls

The created network is also available from openstack CLI

::

    openstack network list


[1] https://github.com/openstack/kuryr
