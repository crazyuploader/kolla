#!/bin/bash

ERLANG_COOKIE_PATH="/var/lib/rabbitmq/.erlang.cookie"

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    sudo chown -R rabbitmq: ${ERLANG_COOKIE_PATH}
    if [[ ! -f ${ERLANG_COOKIE_PATH} ]]; then
        echo "${RABBITMQ_CLUSTER_COOKIE}" > ${ERLANG_COOKIE_PATH}
    fi
    chmod 400 ${ERLANG_COOKIE_PATH}
    exit 0
fi
