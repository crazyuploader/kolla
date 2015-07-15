#!/bin/bash

set -e

CMD="/usr/bin/swift-account-server"
ARGS="/etc/swift/account-server.conf --verbose"

. /opt/kolla/config-swift.sh

check_required_vars \
    SWIFT_ACCOUNT_SVC_BIND_IP \
    SWIFT_ACCOUNT_SVC_BIND_PORT \
    SWIFT_USER \
    SWIFT_DIR \
    SWIFT_ACCOUNT_SVC_DEVICES \
    SWIFT_ACCOUNT_SVC_MOUNT_CHECK

cfg=/etc/swift/account-server.conf

# [DEFAULT]
crudini --set $cfg DEFAULT bind_ip "${SWIFT_ACCOUNT_SVC_BIND_IP}"
crudini --set $cfg DEFAULT bind_port "${SWIFT_ACCOUNT_SVC_BIND_PORT}"
crudini --set $cfg DEFAULT user "${SWIFT_USER}"
crudini --set $cfg DEFAULT swift_dir "${SWIFT_DIR}"
crudini --set $cfg DEFAULT devices "${SWIFT_ACCOUNT_SVC_DEVICES}"
crudini --set $cfg DEFAULT mount_check "${SWIFT_ACCOUNT_SVC_MOUNT_CHECK}"

# Create swift user and group if they don't exist
id -u swift &>/dev/null || useradd --user-group swift

# Ensure proper ownership of the mount point directory structure
chown -R swift:swift /srv/node

# TODO(pbourke): the final arg here is the env variable that the script will read. Add named args to
# build-swift-ring to make this more obvious.
python /opt/kolla/build-swift-ring.py SWIFT_ACCOUNT_SVC_RING_CONF

exec $CMD $ARGS
