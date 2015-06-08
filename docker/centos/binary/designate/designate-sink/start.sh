#!/bin/bash
set -e

. /opt/kolla/kolla-common.sh
. /opt/kolla/config-designate.sh

CONF=/etc/designate/designate.conf

configure_nova_handler() {
    local DOMAIN_ID=$1

    crudini --set $CONF handler:nova_fixed domain_id $DOMAIN_ID
    crudini --set $CONF handler:nova_fixed notification_topics "notifications"
    crudini --set $CONF handler:nova_fixed control_exchange "nova"
    crudini --set $CONF handler:nova_fixed format "'%(octet0)s-%(octet1)s-%(octet2)s-%(octet3)s.%(domain)s'"
    crudini --set $CONF handler:nova_fixed format "'%(hostname)s.%(domain)s'"
}

configure_neutron_handler() {
    local DOMAIN_ID=$1

    crudini --set $CONF handler:neutron_floatingip domain_id $DOMAIN_ID
    crudini --set $CONF handler:neutron_floatingip notification_topics "notifications"
    crudini --set $CONF handler:neutron_floatingip control_exchange "neutron"
    crudini --set $CONF handler:neutron_floatingip format "'%(octet0)s-%(octet1)s-%(octet2)s-%(octet3)s.%(domain)s'"
    crudini --set $CONF handler:neutron_floatingip format "'%(hostname)s.%(domain)s'"
}

check_required_vars DESIGNATE_API_SERVICE_HOST DESIGNATE_API_SERVICE_PORT \
                    DESIGNATE_SINK_SERVER_NAME

check_for_os_service_endpoint designate DESIGNATE_API_SERVICE_HOST DESIGNATE_API_SERVICE_PORT || exit $?

if [ -z $DESIGNATE_SINK_NOVA_DOMAIN_NAME && -z $DESIGNATE_SINK_NEUTRON_DOMAIN_NAME ]; then
    echo "Please specify either Nova or Neutron domain name for Designate Sink"
    exit 1
fi

designate server-create --name ${DESIGNATE_SINK_SERVER_NAME}
if [ $? != 0 ]; then
    echo "Creating server failed" 1>&2
    exit 1
fi

if [ -n $DESIGNATE_SINK_NOVA_DOMAIN_NAME ]; then
    NOVA_DOMAIN_ID=$(get_or_create_domain $DESIGNATE_SINK_NOVA_DOMAIN_NAME)
    configure_nova_handler $NOVA_DOMAIN_ID
    HANDLERS="nova_fixed"
fi

if [ -n $DESIGNATE_SINK_NEUTRON_DOMAIN_NAME ]; then
    NEUTRON_DOMAIN_ID=$(get_or_create_domain $DESIGNATE_SINK_NEUTRON_DOMAIN_NAME)
    configure_neutron_handler $NEUTRON_DOMAIN_ID
    [ -n $HANDLERS ] && HANDLERS+=","
    HANDLERS+="neutron_floatingip"
fi

crudini --set $CONF service:sink enabled_notification_handlers $HANDLERS

exec /usr/bin/designate-sink
