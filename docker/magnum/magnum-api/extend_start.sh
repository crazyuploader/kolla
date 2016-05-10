#!/bin/bash

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    magnum-db-manage upgrade
    CURRENT_MAGNUM_DOMAIN_NAME=$(openstack domain list | grep magnum | awk '{print $4}')

    if [[ "magnum" != "$CURRENT_MAGNUM_DOMAIN_NAME" ]]; then
        openstack domain create magnum --description "Owns users and projects created by magnum"
        openstack user create trustee_domain_admin --password ${MAGNUM_DOMAIN_ADMIN_PASSWORD} --domain magnum
        openstack role add --user trustee_domain_admin --domain magnum admin
    fi
    exit 0
fi
