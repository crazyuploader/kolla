#!/bin/bash

CURRENT_CONFIG_HASH=$(sha1sum /etc/haproxy/haproxy.cfg | cut -f1 -d' ')
NEW_CONFIG_HASH=$(sha1sum /opt/kolla/haproxy/haproxy.cfg | cut -f1 -d' ')
CMD='/usr/sbin/haproxy'
ARGS="-f /etc/haproxy/haproxy.cfg -p /run/haproxy.pid"

if [[ $CURRENT_CONFIG_HASH != $NEW_CONFIG_HASH ]]; then
    changed="changed"
    source /opt/kolla/config-external.sh
    $CMD $ARGS -sf $(cat /run/haproxy.pid)
fi

echo $changed
