#!/bin/sh

set -e

. /opt/kolla/config-nova-network.sh

cfg=/etc/nova/nova.conf

# configure logging
crudini --set $cfg DEFAULT log_file "${NOVA_NETWORK_LOG_FILE}"

# Start nova-network
exec /usr/bin/nova-network
