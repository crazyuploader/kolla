#!/bin/bash

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    ${OPENSTACK_PREFIX}/heat-manage db_sync
    ${OPENSTACK_PREFIX}/openstack domain create heat_user_domain
    ${OPENSTACK_PREFIX}/openstack user create --domain heat_user_domain heat_domain_admin --password ${HEAT_DOMAIN_ADMIN_PASSWORD}
    ${OPENSTACK_PREFIX}/openstack role add --domain heat_user_domain --user heat_domain_admin admin
    exit 0
fi
