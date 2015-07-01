#!/bin/bash
# Copy a possibly existing configuration file from the bindmount.

CONFSOURCE="/opt/kolla/glance/glance-registry/glance-registry.conf"
CONFTARGET="/etc/glance/glance-registry.conf"
OWNER="glance"

if [[ -f "$CONFSOURCE" ]]; then
    cp $CONFSOURCE $CONFTARGET
    chown ${OWNER}: $CONFTARGET
    chmod 0644 $CONFTARGET
fi

