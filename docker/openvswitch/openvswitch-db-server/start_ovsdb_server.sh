#!/bin/bash

# NOTE: (sbezverk) ovsdb_ip variable gets initialized only when this script
# gets called by kolla. Kubernetes does not use IP address for communication
# it uses named socket instead.

ovsdb_ip=$1

# NOTE: (sbezverk) The reason for introducing this script is to be able
# to launch ovsdb-server process with a small deplay required for kubernetes
# This delay will mitigate a bug encountered while launching ovsdb container
# using daemonset or replication controller.

if [[ $ovsdb_ip == '' ]]; then
# NOTE: (sbezverk) sleep 1 will be executed only in kubernetes environment
# to give a chance to daemonset to initialize containers properly.
    sleep 1
    /usr/sbin/ovsdb-server /etc/openvswitch/conf.db -vconsole:emer -vsyslog:err -vfile:info --remote=punix:/run/openvswitch/db.sock --log-file=/var/log/kolla/openvswitch/ovsdb-server.log
else
    /usr/sbin/ovsdb-server /etc/openvswitch/conf.db -vconsole:emer -vsyslog:err -vfile:info --remote=punix:/run/openvswitch/db.sock --remote=ptcp:6640:$ovsdb_ip --log-file=/var/log/kolla/openvswitch/ovsdb-server.log
fi
