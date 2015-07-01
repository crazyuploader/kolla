#!/bin/bash
# Copy a possibly existing configuration file from the bindmount.

CONFSOURCE="/opt/kolla/glance/glance-api/glance-api.conf"
CONFTARGET="/etc/glance/glance-api.conf"
OWNER="glance"

if [[ -f "$CONFSOURCE" ]]; then
    cp $CONFSOURCE $CONFTARGET
    chown ${OWNER}: $CONFTARGET
    chmod 0644 $CONFTARGET
fi

