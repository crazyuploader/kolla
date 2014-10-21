#!/bin/sh

set -e

. /opt/kolla/config-nova.sh

/usr/sbin/brctl addbr br100

# This is a dummy interface
ip link add flat0 type veth peer name flat1

exec /usr/bin/nova-network
