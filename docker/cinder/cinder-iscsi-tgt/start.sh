#!/bin/bash

set -e

DESC="target framework daemon"
NAME=tgtd
DAEMON=/usr/sbin/${NAME}

TGTD_CONFIG=/etc/tgt/targets.conf

echo "include /etc/cinder/volumes/*" >> $TGTD_CONFIG

# Start tgtd first.
echo "Starting tgtd $DESC"
exec $DAEMON -f
