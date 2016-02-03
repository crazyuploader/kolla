#!/bin/bash

# keepalived cannot be configured to write its logs to a Socket file
# that is not /dev/log
ln -sf /var/lib/kolla/heka/log /dev/log

modprobe ip_vs

# Workaround for bug #1485079
if [ -f /run/keepalived.pid ]; then
    rm /run/keepalived.pid
fi
