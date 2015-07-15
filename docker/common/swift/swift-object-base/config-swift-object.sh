#!/bin/bash

. /opt/kolla/kolla-common.sh

check_required_vars \
    SWIFT_DIR \
    SWIFT_OBJECT_SVC_BIND_IP \
    SWIFT_OBJECT_SVC_BIND_PORT \
    SWIFT_OBJECT_SVC_DEVICES \
    SWIFT_OBJECT_SVC_MOUNT_CHECK \
    SWIFT_OBJECT_SVC_PIPELINE \
    SWIFT_USER

cfg=/etc/swift/object-server.conf

crudini --set $cfg DEFAULT bind_ip "${SWIFT_OBJECT_SVC_BIND_IP}"
crudini --set $cfg DEFAULT bind_port "${SWIFT_OBJECT_SVC_BIND_PORT}"
crudini --set $cfg DEFAULT user "${SWIFT_USER}"
crudini --set $cfg DEFAULT swift_dir "${SWIFT_DIR}"
crudini --set $cfg DEFAULT devices "${SWIFT_OBJECT_SVC_DEVICES}"
crudini --set $cfg DEFAULT mount_check "${SWIFT_OBJECT_SVC_MOUNT_CHECK}"

crudini --set $cfg pipeline:main pipeline "${SWIFT_OBJECT_SVC_PIPELINE}"

#NOTE(pbourke): some services require a section in the conf, even if empty
crudini --set $cfg object-expirer ""

# Create swift user and group if they don't exist
id -u swift &>/dev/null || useradd --user-group swift

# Ensure proper ownership of the mount point directory structure
chown -R swift:swift /srv/node

# TODO(pbourke): does this need to be on a data vol?
mkdir -p /var/cache/swift
chown -R swift:swift /var/cache/swift

# Generate object-ring
python /opt/kolla/build-swift-ring.py SWIFT_OBJECT_SVC_RING_CONF

# Generate container-ring
python /opt/kolla/build-swift-ring.py SWIFT_CONTAINER_SVC_RING_CONF
