#!/bin/bash
set -o errexit

CMD='/usr/sbin/haproxy'
# Parameters:
# -db for non-daemon execution and logging to stdout
# -p pidfile to specify pidfile and allow hot reconfiguration
# loop which generates -f file.conf for each file in /etc/haproxy and /etc/haproxy/conf.d
ARGS="-f /etc/haproxy/haproxy.cfg -p /run/haproxy.pid"

# Loading common functions.
source /opt/kolla/kolla-common.sh

# Config-internal script exec out of this function, it does not return here.
set_configs

# We are intentially not using exec so we can reload the haproxy config later
$CMD $ARGS

# TODO(SamYaple): This has the potential for a race condition I believe.
while [[ -e "/proc/$(cat /run/haproxy.pid)" ]]; do
    sleep 5
done
