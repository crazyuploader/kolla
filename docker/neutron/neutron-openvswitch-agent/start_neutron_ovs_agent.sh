#!/bin/bash

orchestration=$1

if [ ! -e $orchestration ]; then
# NOTE: (sbezverk) This part is executed only by kubernetes deployment,
# it modifies ml2_conf.ini with correct ip address of compute node where
# neutron-openvswitch-agent runs.
    ip=$(hostname -i)
    sed -i 's|^ovsdb_connection.*=.*|ovsdb_connection=tcp:'$ip':6640|g' /etc/neutron/plugins/ml2/ml2_conf.ini
    sed -i 's|^local_ip.*=.*|local_ip='$ip'|g' /etc/neutron/plugins/ml2/ml2_conf.ini
    neutron-openvswitch-agent --config-file /etc/neutron/neutron.conf --config-file /etc/neutron/plugins/ml2/ml2_conf.ini
else
# NOTE: (sbezverk) This part is executed only by kolla-ansible deployment.
    neutron-openvswitch-agent --config-file /etc/neutron/neutron.conf --config-file /etc/neutron/plugins/ml2/ml2_conf.ini
fi
