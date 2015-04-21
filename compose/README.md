Docker compose
==============

These scripts and docker compose files can be used to stand up a simple
installation of openstack.  Running the 'tools/genenv' script creates an
'openstack.env' suitable for running on a single host system as well as an
'openrc' to allow access to the installation.

Once you have run that you can either manually start the containers using the
'docker-compose' command or try the 'tools/kolla start' script which tries to
start them all in a reasonable order, waiting at key points for services to
become available.  Once stood up you can issue the typical openstack commands
to use the installation:

```
# source openrc
#
# Download and create the Glance cirros test image:
# curl -L -O http://download.cirros-cloud.net/0.3.3/cirros-0.3.3-x86_64-disk.img
# glance image-create --name cirros --is-public=true --disk-format=qcow2 --container-format=bare < cirros-0.3.3-x86_64-disk.img
#
# If using neutron networking (i.e. NETWORK_MANAGER=neutron)
# Note: Replace <$PARAMETER> parameters with settings applicable to your environment.
# neutron net-create public --router:external True --provider:physical_network physnet1 --provider:network_type flat
# neutron subnet-create --name public-subnet --disable-dhcp --allocation-pool start=<$FLOATING_IP_START>,end=<$FLOATING_IP_STOP> public <$FLOATING_IP_NETWORK>/<$FLOATING_IP_NETMASK> --gateway <$FLOATING_IP_NET_GATEWAY>
# neutron net-create tenant-network --provider:network_type vxlan --provider:segmentation_id 10
# neutron subnet-create tenant-network --name tenant-subnet --gateway <$TENANT_NET_GATEWAY> <$TENANT_NETWORK>/<$TENANT_NETMASK>
# neutron router-create tenant-router
# neutron router-interface-add tenant-router tenant-subnet
# neutron router-gateway-set tenant-router public
#
# Create security group rules for icmp and ssh
# neutron security-group-rule-create default --direction ingress --ethertype IPv4 --protocol icmp --remote-ip-prefix 0.0.0.0/0
# neutron security-group-rule-create default --direction ingress --ethertype IPv4 --protocol tcp --port-range-min 22 --port-range-max 22 --remote-ip-prefix 0.0.0.0/0
#
# Boot your Nova instance. You can obtain <$TENANT_NETWORK_ID> from the neutron net-list command
# nova boot --flavor m1.tiny --image cirros --nic net-id=<$TENANT_NETWORK_ID>
#
# If using nova networking (i.e. NETWORK_MANAGER=nova)
# nova network-create vmnet --fixed-range-v4=10.0.0.0/24 --bridge=br100 --multi-host=T
# nova secgroup-add-rule default tcp 22 22 0.0.0.0/0
# nova secgroup-add-rule default icmp -1 -1 0.0.0.0/0
#
# nova keypair-add mykey > mykey.pem
# chmod 600 mykey.pem
# nova boot --flavor m1.medium --key_name mykey --image puffy_clouds instance_name
# ssh -i mykey.pem cirros@<ip>
```
