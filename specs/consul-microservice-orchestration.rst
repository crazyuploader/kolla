..
   This work is licensed under a Creative Commons Attribution 3.0 Unported
 License.

 http://creativecommons.org/licenses/by/3.0/legalcode

======================
Microservice Orchestration using Consul
======================

This blueprint specifies a microservice-style way of service discovery and
configuration in the Kolla OpenStack deployment. Applying microservice design
principles makes the services in containers more robust and agile.

Problem description
===================

Kolla has containerized OpenStack services into Docker containers. In Kolla
deployment, OpenStack services are split into small units, which are deployed in
individual containers. Currently there are more than 20 types of containers and
this number is constantly increasing. As these containers collaborate to
constitute a functional OpenStack deployment, configurations (e.g.,
environmental variables like IP addresses of the Database container) have to be
made before or at the time of "docker run/ansible-playbook". As a result,
containers are tightly bound to the hosts, which makes it difficult to deploy
in large and dynamic environment, especially in the multi-node environment. On
the other hand, characteristics of Docker containers (e.g., agile, application
per container) make them an excellent choice for building a microservices-based
architecture.

Another problem with the existing implementation is that monitoring service
availability relies solely on port check in haproxy. This sometime may not be
true. For example, the 3306 port of the database is openning, while the database
can not respond to user request. So that it requires more advanced check to each
services.

To meet the microservice-style DevOps and monitoring requirement , we must
implement the service configuration/discovery using existing Ansible playbooks
and consul provides the most efficient ways for discovering, configuring,
monitoring services on-the-fly in the infrastructure.

Use cases
---------
1. Dynamic service configuration/discovery for scale out. No need to restart the
   haproxy container.
2. Checking the health of the service and triggering appropriate handler (e.g.,
   send pageduty message to admin). Support more advanced check than port
   opening by haproxy.
3. Failover handler and high availability

Proposed change
===============

This section first describes the high level idea of how to use consul to enable
dynamic service discovery/configuration for Kolla containers and then provides
the details of the changes that need to be made on current Kolla project.

High level idea
---------

In Kolla, services are configured into two parts. The
front end is accessed via haproxy, while haproxy directs the requests to the
backend services. The key is to associate each service with
correct IP address of the backend container. In the current ansible deployment,
the haproxy reads the IP address of each backend service at deployment time and
replies on jinja2 to generate the target haproxy configuration file.

With dynamic service configuration and discovery, haproxy will be configured
with the IP address of the backend service only if the service becomes
available. The service configurations (e.g., IP address and node name) are
registered in a high-available configuration place (formed by consul server).
Subsequently, the haproxy retrieves the configurations and updates its
configuration file dynamically. When a new host is added to the deployment,
the haproxy will automatically discover the service container on the new host,
rather than manually updating and running ansible again.

Changes to Kolla
---------

This new feature requires the following changes

1. Add consul containers
2. Use confd to start/reload haproxy
3. service definition, check, configuration in consul

The remaining of this subsection describes the above changes in detail.

**Consul container** Consul containers run consul agents. Since the agent runs
in two mode - server and client, we prepare two types of container images:

    docker/consul/consul-client and docker/consul/consul-server

The server agents form the consul cluster, which hold the service key/value
pairs. The consul server container also has a web UI that display the current
status of the cluster.

The consul client agent monitors, checks, and registers pre-defined services
running on the same host. Therefore, the consul client container must be
deployed with the containers that provide services (e.g., database,
keystone, nova-API).

Note that due to port conflict, consul server container and client container
can not be co-located. In most case, this should not be a problem because the
haproxy container are separate from the other service containers. Refer to
ansible/inventory/multinode-consul for sample deployment.

**Confd in haproxy container** Confd is a configuration management tool that
keeps local configuration files up-to-date using data stored in consul and
reloads applications to pick up new config file changes.

Confd containered is configured with the following files to generate the target
haproxy configuration file.

    ansible/roles/haproxy/templates/confd.json.j2   to generate run_command
    ansible/roles/haproxy/files/haproxy.toml        confd configuration file
    ansible/roles/haproxy/templates/haproxy.cfg.tmpl.j2  template haproxy confg
                                                         file

The detailed description is in the Implementation section.

**Service definition, discovery, and monitoring** Each service is presented as
a key/value pair, e.g., </openstack/database/conntrol01, 10.10.10.101> in the
consul cluster. Service is defined and monitored by the consul client container.
Service definition is in the template file
ansible/role/consul-client/templates/consul-services.json.j2. Monitoring is
implemented in different ways. For example, we can check if the well-known port
3306 is open for a database service (see
ansible/role/consul-client/templates/consul-register.json.j2). If the service
check success, the consul client will register the key/value pair by access
the consul cluster

    curl -X PUT -d '192.168.21.102' http://192.168.21.102:8500/v1/kv/openstack/database/control01

As a result of updating the key, confd process in the haproxy container will
pick up the IP address, update the haproxy configuration, and reload the haproxy
process.

Security impact
---------------

None.


Performance Impact
------------------

None.

Implementation
==============

The following section uses the Mariadb container as an example. The deployment
of consul is integrated into the existing ansible workflow. To enable the consul
feature, in the ansible/group_vars/all.yml, set the

  enable_consul: "yes"

Then run the ansible command as usual

  ansible-playbook -i inventory/multinode-consul -e @/etc/kolla/globals.yml -e @/etc/kolla/passwords.yml site.yml

In inventory/multinode-consul, consul-server belongs to the support nodes.
The consul-client is defined as children of control group, because each
consul-client monitors the service containers in the control node (TODO: how
monitoring the service on compute and network node).

To explain what happened behind the above command, the remaining of this
section will split the above command into three steps

(1) Create consul server and client
(2) Create haproxy container
(3) Start the Mariadb container

Create consul server and client containers.
------------------

  ansible-playbook -i inventory/multinode-consul -e @/etc/kolla/globals.yml -e @/etc/kolla/passwords.yml site.yml --tags consul

This playbook will create two kinds of containers: consul server and consul
client. The consul server container runs consul agents in server mode to form
the backend key/value store, while the consul client container runs consul agent
in the client mode to monitor, registrate the services.

First the consul server starts the consul server agent with the configuration
file generated from templates/consul.json.j2. The main content of this
consul.json.j2 are

    "start_join": the IP of the hosts in the [consul-server] section in the
                  inventory file
    "bootstrap_expect": the expected number of consul servers

When the consul cluster is formed, we can point to the web UI as

    http://10.10.10.103:8500/ui

The UI will display the consul nodes (including consul server and client),
services, and key/value pairs.

The consul ansible playbook role will also create the consul-client container.
Note that consul-client container sets on each host along with any those
service contaiers. In this example, the consul client container is co-located
with the mariadb container so that it can monitor and register the service.

The consul-client container will start consul client agent. In addition to the
consul.json.j2 as in the consul-server container, consul-client has
consul-services.json.j2 template file. This template file is to monitor services
running in the host and register the service as keyvalue pair in the consul
cluster, e.g.,

    /openstack/database/<hostname>     <IP address>

The templates/consul-services.json.j2 defines both services and the check
mechanism. For database, we can monitor if the 3306 port is open or not.
Once the check is passed, the script will create the key/value pair so that the
confd haproxy.cfg.tmpl.j2 file can be updated with the latest IP of the database
and the haproxy process will be reloaded to pick up the latest change.

Create haproxy container
------------------

    ansible-playbook -i inventory/multinode-consul -e @/etc/kolla/globals.yml -e @/etc/kolla/passwords.yml site.yml --tags haproxy

In the haproxy container, the set_configs.py will create a run command for
confd, as well the configuration files for confd using templates/confd.json.j2.
The command for the haproxy container will be,

    confd -interval 1 -backend consul -node <IP address of contsul servers>

The command tells confd to use consul as the backend configuration management
and the address of the consul server.

The set_configs.py also creates the configuration files for confd and places it
in /etc/confd/. The two configuration files are

    /etc/confd/conf.d/haproxy.toml
    /etc/confd/templates/haproxy.cfg.tmpl

/etc/confd/conf.d/haproxy.toml tells confd to the source a toml file,
the target file, and the keys to watch. In this haproxy container, it will
watch all the keys under /openstack
and create the target haproxy configuration file as /etc/haproxy/haproxy.cfg.
Whenever the key/value changes under the key/value space of /openstack,
confd will reload the haproxy process to reflect the update-to-date services.

/etc/confd/templates/haproxy.cfg.tmpl is the haproxy template file that confd
will use to create the target file. To avoid ansible jinja2 changing some of
the content, we comment out the part that should be interperated by confd.

    | {% raw %}
    | {{range gets "/openstack/database/\*"}}
    | server {{base .Key}} {{.Value}}:3306 check inter 2000 rise 2 fall 5
    | {{end}}
    | {% endraw %}

As a result, the IP of the real Mariadb server will be inserted by confd.

Start the Mariadb container
------------------

The introduction of consul does not change the content of the Mariadb
containers. So to create the database container, we run the ansible command

    ansible-playbook -i inventory/multinode-consul -e @/etc/kolla/globals.yml -e @/etc/kolla/passwords.yml site.yml --tags mariadb

Although mariadb is created, haproxy does not get the IP address of the database
service directly. Instead haproxy configuration file is updated by confd when it
detect that the key/value pair is inserted by the consul-client.

Work Items
----------

1. Add all services into the service definition file of consul-client, i.e.,
   ansible/roles/consul-client/consul-services.json.j2
2. Design a better way to check and register services as in
   ansible/roles/consul-client/service_register.sh.j2
3. Combine consul-client and consul-server in a single ansible role
4. How to monitor the service on compute and network nodes?
