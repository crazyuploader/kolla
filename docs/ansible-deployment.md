Kolla with Ansible!
============================

Koalla extends the Kolla project past [TripleO][] into its own bonified
deployment system using [Ansible][].

[TripleO]: https://wiki.openstack.org/wiki/TripleO
[Ansible]: https://docs.ansible.com


Getting Started
---------------

To run the Ansible playbooks, you must specify an inventory file which tracks
all of the available nodes in your environment. With this inventory file
Ansible will log into each node via ssh (configurable) and run tasks. Ansible
does not require password less logins via ssh, however it is highly recommended
to setup ssh-keys.

Two sample inventory files are provided, *all-in-one*, and *multinode*. The
"all-in-one" inventory defaults to use the Ansible "local" connection type,
which removes the need to setup ssh keys in order to get started quickly.

More information on the Ansible inventory file can be found [here][].

[here]: https://docs.ansible.com/intro_inventory.html

Deploying
---------

You must add the etc/kolla directory to /etc/kolla on your deployment host.
Inside of this directory you must configure a minimum number of parameters which
are listed below.

You can adjust all variables for your environment in the files:
"/etc/kolla/globals.yml" and "/etc/kolla/passwords.yml"

    kolla_external_address: "openstack.example.com"
    kolla_internal_address: "10.10.10.254"

The kolla_*_address variables can both be the same. When we implement the
keepalived and haproxy containers in Ansible this will be a VIP, until then you
should config this with the ip address of one of the nodes running the services.

    network_interface: "eth0"

The network_interface is what will be given to neutron to use. It should not
have an ip on the interface.



For All-In-One deploys, you can run the following commands. These will setup all
of the containers on your localhost. These commands will be wrapped in the kolla
script in the future.

    cd ./kolla/ansible
    ansible-playbook -i inventory/all-in-one -e @/etc/kolla/defaults.yml -e @/etc/kolla/globals.yml -e @/etc/kolla/passwords.yml site.yml

To run the playbooks for only a particular service, you can use Ansible tags.
Multiple tags may be specified, and order is still determined by the playbooks.

    cd ./kolla/ansible
    ansible-playbook -i inventory/all-in-one -e @/etc/kolla/defaults.yml -e @/etc/kolla/globals.yml -e @/etc/kolla/passwords.yml site.yml --tags message-broker
    ansible-playbook -i inventory/all-in-one -e @/etc/kolla/defaults.yml -e @/etc/kolla/globals.yml -e @/etc/kolla/passwords.yml site.yml --tags message-broker,database


Further Reading
---------------

Ansible playbook documentation can be found [here][].

[here]: http://docs.ansible.com/playbooks.html
