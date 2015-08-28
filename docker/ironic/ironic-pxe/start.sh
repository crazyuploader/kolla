#!/bin/bash
set -o errexit

CMD="/usr/sbin/in.tftpd"
ARGS="--verbose --foreground --user root --address 0.0.0.0:69 --map-file /tftpboot/map-file /tftpboot"

exec $CMD $ARGS
