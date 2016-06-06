#!/bin/bash

set -e
set -o pipefail

TRUSTEE_DOMAIN_ADMIN_PASSWORD=$1
export OS_PROJECT_DOMAIN_ID=default
export OS_USER_DOMAIN_ID=default
export OS_PROJECT_NAME=admin
export OS_TENANT_NAME=admin
export OS_USERNAME=admin
export OS_PASSWORD=$2
export OS_AUTH_URL=$3
export OS_IDENTITY_API_VERSION=3
ROLE_PATH=$4

if [[ $(openstack domain list | grep magnum) ]]; then
    echo "Magnum domain exists"
else
    TRUSTEE_DOMAIN_ID=$(
        openstack domain create magnum \
            --description "Owns users and projects created by magnum" \
            -f value -c id
    )
    TRUSTEE_DOMAIN_ADMIN_ID=$(
        openstack user create trustee_domain_admin \
            --password $TRUSTEE_DOMAIN_ADMIN_PASSWORD \
            --domain=${TRUSTEE_DOMAIN_ID} \
            --or-show \
            -f value -c id
    )
    openstack --os-identity-api-version 3 role add \
        --user $TRUSTEE_DOMAIN_ADMIN_ID --domain $TRUSTEE_DOMAIN_ID \
        admin

    # Update fields under the [trust] section in magnum.conf.j2

    sudo sed -i "s/trustee_domain_admin_password\s*=.*/trustee_domain_admin_password = $TRUSTEE_DOMAIN_ADMIN_PASSWORD/" \
        $ROLE_PATH/templates/magnum.conf.j2

    sudo sed -i "s/trustee_domain_admin_id\s*=.*/trustee_domain_admin_id = $TRUSTEE_DOMAIN_ADMIN_ID/" \
        $ROLE_PATH/templates/magnum.conf.j2

    sudo sed -i "s/trustee_domain_id\s*=.*/trustee_domain_id = $TRUSTEE_DOMAIN_ID/" \
        $ROLE_PATH/templates/magnum.conf.j2
fi

unset OS_PROJECT_DOMAIN_ID
unset OS_USER_DOMAIN_ID
unset OS_PROJECT_NAME
unset OS_TENANT_NAME
unset OS_USERNAME
unset OS_PASSWORD
unset OS_AUTH_URL
unset OS_IDENTITY_API_VERSION

echo "Trustee domain and user created for magnum"

set +e
set +o pipefail
