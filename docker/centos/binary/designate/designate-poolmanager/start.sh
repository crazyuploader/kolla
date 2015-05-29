#!/bin/bash
set -e

. /opt/kolla/kolla-common.sh
. /opt/kolla/config-designate.sh

check_required_vars DESIGNATE_MASTERNS DESIGNATE_BACKEND DESIGNATE_SLAVENS \
                    DESIGNATE_MDNS_PORT DESIGNATE_DNS_PORT

CONF=/etc/designate/designate.conf

if [ "${DESIGNATE_BACKEND}" == "bind9" ]
then
    TYPE="bind9"
    OPTIONS="rndc_host: ${DESIGNATE_SLAVENS}, rndc_key: /etc/rndc.key, rndc_conf_path: /etc/rndc.conf"
else
    echo Unsupported backend: ${DESIGNATE_BACKEND}
    exit
fi

# Semi-hardcoded random id's for the default pool since upstream doesn't yet
# support otherwise.
POOLID=$(uuidgen)
TARGETS=$(uuidgen)
NSS=$(uuidgen)

crudini --set $CONF service:pool_manager workers "1"
crudini --set $CONF service:pool_manager enable_recovery_timer "False"
crudini --set $CONF service:pool_manager periodic_recovery_interval "120"
crudini --set $CONF service:pool_manager enable_sync_timer "True"
crudini --set $CONF service:pool_manager periodic_sync_interval "1800"
crudini --set $CONF service:pool_manager poll_max_retries "10"
crudini --set $CONF service:pool_manager poll_delay "5"
crudini --set $CONF service:pool_manager poll_retry_interval "15"
crudini --set $CONF service:pool_manager pool_id "$POOLID"
crudini --set $CONF service:pool_manager cache_driver "noop"

# TODO: use this to use memcached
#crudini --set $CONF service:pool_manager cache_driver memcache
#crudini --set $CONF service:pool_manager memcached_servers ${MEMCACHED_HOST}

crudini --set $CONF pool:$POOLID nameservers "$NSS"
crudini --set $CONF pool:$POOLID targets "$TARGETS"

crudini --set $CONF pool_target:$TARGETS type "$TYPE"
crudini --set $CONF pool_target:$TARGETS options "$OPTIONS"
# This is the mdns container, which is the master nameserver.
crudini --set $CONF pool_target:$TARGETS masters "${DESIGNATE_MASTERNS}:${DESIGNATE_MDNS_PORT}"

crudini --set $CONF pool_nameserver:$NSS host "${DESIGNATE_MASTERNS}"
crudini --set $CONF pool_nameserver:$NSS port "${DESIGNATE_DNS_PORT}"

exec /usr/bin/designate-pool-manager
