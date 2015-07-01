#!/bin/bash
# TODO (harmw): I'll modify all this someday so we don't have the same bits and
# pieces copy/pasted in multiple containers.

CONFS="/opt/kolla/glance/glance-registry"
TARGET="/etc/glance"
OWNER="glance"

for cfg in $CONFS/*; do
    [ ! -f $cfg ] && continue
    name=$(basename $cfg)
    cp $cfg $TARGET/$name
    chown ${OWNER}: $TARGET/$name
    chmod 0644 $TARGET/$name
done
