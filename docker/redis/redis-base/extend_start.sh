#!/bin/bash

if [[ ! -d "/var/log/kolla/redis" ]]; then
    mkdir -p /var/log/kolla/redis
fi

if [[ $(stat -c %a /var/log/kolla/redis) != "755" ]]; then
    chmod 755 /var/log/kolla/redis
fi

# The CONFIG REWRITE command rewrites the redis.conf
# file the server was started with, applying the minimal
# changes needed to make it reflect the configuration
# currently used by the server, which may be different
# compared to the original one because of the use of
# the CONFIG SET command.
#
# https://redis.io/commands/config-rewrite/
#
# Because of above behaviour it's needed to
# hack kolla's CMD.
#
# Without this hack
# /usr/local/bin/kolla_set_configs --check
# is always reporting changed.
#
# Therefore redis containers are always restarted
# even if configuration is not changed from
# kolla-ansible side.

CONFIG_PATH=$(echo ${CMD} | sed -e 's|\(.*\)\(/etc/redis/.*conf\)\(.*\)|\2|g')

ORIG_CONFIG_PATH="${CONFIG_PATH}"
REDIS_GENERATED_CONFIG_PATH=$(echo $CONFIG_PATH | sed -e 's/\(.*\)\(\.conf\)/\1-regenerated-by-config-rewrite\2/g')

cp ${ORIG_CONFIG_PATH} ${REDIS_GENERATED_CONFIG_PATH}

NEW_CMD=$(echo ${CMD} | sed -e "s|${ORIG_CONFIG_PATH}|${REDIS_GENERATED_CONFIG_PATH}|g")

CMD="${NEW_CMD}"
