#!/bin/bash
set -e

. /opt/kolla/kolla-common.sh
. /opt/kolla/config-designate.sh

CONF=/etc/designate/designate.conf

get_or_create_domain() {
    DOMAIN_ID=$(designate domain-list | awk '/$1/ { print $2; }')
    if [ $DOMAIN_ID == "" ]; then
        DOMAIN_ID=$(designate domain-create --name $1 | \
            awk '/id/ { print $4; }')
    fi
    echo DOMAIN_ID
}

configure_nova_handler() {
    crudini --set $CONF handler:nova_fixed domain_id $1
    crudini --set $CONF handler:nova_fixed notification_topics "notifications"
    crudini --set $CONF handler:nova_fixed control_exchange "'nova'"
    crudini --set $CONF handler:nova_fixed format \
        "'%(octet0)s-%(octet1)s-%(octet2)s-%(octet3)s.%(domain)s'"
    crudini --set $CONF handler:nova_fixed format \
        "'%(hostname)s.%(domain)s'"
}

configure_neutron_handler() {
    crudini --set $CONF handler:neutron_floatingip domain_id $1
    crudini --set $CONF handler:neutron_floatingip notification_topics \
        "notifications"
    crudini --set $CONF handler:neutron_floatingip control_exchange \
        "'neutron'"
    crudini --set $CONF handler:neutron_floatingip format \
        "'%(octet0)s-%(octet1)s-%(octet2)s-%(octet3)s.%(domain)s'"
    crudini --set $CONF handler:neutron_floatingip format \
        "'%(hostname)s.%(domain)s'"
}

check_required_vars DESIGNATE_API_SERVICE_HOST DESIGNATE_API_SERVICE_PORT \
                    DESIGNATE_SINK_NOVA_ENABLED \
                    DESIGNATE_SINK_NEUTRON_ENABLED

check_for_os_service_endpoint designate DESIGNATE_API_SERVICE_HOST \
    DESIGNATE_API_SERVICE_PORT || exit $?

designate server-create --name ${DESIGNATE_SINK_SERVER_NAME}

if [ "$DESIGNATE_SINK_NOVA_ENABLED" == true && \
        "$DESIGNATE_SINK_NEUTRON_ENABLED" == true ]; then
    NOVA_DOMAIN_ID=$(get_or_create_domain $DESIGNATE_SINK_NOVA_DOMAIN_NAME)
    NEUTRON_DOMAIN_ID=$(get_or_create_domain \
        $DESIGNATE_SINK_NEUTRON_DOMAIN_NAME)
    crudini --set $CONF service:sink enabled_notification_handlers \
        "nova_fixed, neutron_floatingip"
    configure_nova_handler $NOVA_DOMAIN_ID
    configure_neutron_handler $NEUTRON_DOMAIN_ID
elif [ "$DESIGNATE_SINK_NOVA_ENABLED" == true ]; then
    NOVA_DOMAIN_ID=$(get_or_create_domain $DESIGNATE_SINK_NOVA_DOMAIN_NAME)
    crudini --set $CONF service:sink enabled_notification_handlers \
        "nova_fixed"
    configure_nova_handler $NOVA_DOMAIN_ID
elif [ "$DESIGNATE_SINK_NEUTRON_ENABLED" == true ]; then
    NEUTRON_DOMAIN_ID=$(get_or_create_domain \
        $DESIGNATE_SINK_NEUTRON_DOMAIN_NAME)
    crudini --set $CONF service:sink enabled_notification_handlers \
        "neutron_floatingip"
    configure_neutron_handler $NEUTRON_DOMAIN_ID
fi

exec /usr/bin/designate-sink
