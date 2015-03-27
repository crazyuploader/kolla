#!/bin/sh

set -e

modprobe ebtables

. /opt/kolla/config-nova-network.sh

# Start nova-network
exec /usr/bin/nova-network
