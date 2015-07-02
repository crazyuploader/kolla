#!/bin/bash
set -o errexit

CMD="/usr/bin/neutron-metadata-agent"
ARGS="--config-file /etc/neutron/metadata_agent.ini --config-dir /etc/neutron"

# Some hackery to take care of this fat container, all processes expect
# /opt/kolla/config-something but that does not exist. Try to make sure it
# does when all agents are started at the same time. Introduce a random sleep
# for that reason.
# While all this is sub-optimal, it should do for now.
sleep 2.$(($RANDOM % 10))s
while [ -f /symlinking ]; do
    echo Wait for one of the other agents to finish configuration.
    sleep 1.$(($RANDOM % 10))s
done
touch /symlinking
ln -sf /opt/kolla/neutron-metadata-agent/config-internal.sh /opt/kolla/config-internal.sh
ln -sf /opt/kolla/neutron-metadata-agent/config-external.sh /opt/kolla/config-external.sh
rm /symlinking

# Loading common functions.
source /opt/kolla/kolla-common.sh

# Config-internal script exec out of this function, it does not return here.
set_configs

exec $CMD $ARGS
