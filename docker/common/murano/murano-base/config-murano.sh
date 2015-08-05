#!/bin/bash

set -e

. /opt/kolla/kolla-common.sh

check_required_vars \
    ADMIN_TENANT_NAME \
    KEYSTONE_API_VERSION \
    KEYSTONE_AUTH_PROTOCOL \
    KEYSTONE_PUBLIC_SERVICE_HOST \
    KEYSTONE_PUBLIC_SERVICE_PORT \
    MARIADB_SERVICE_HOST \
    MURANO_DB_NAME \
    MURANO_DB_PASSWORD \
    MURANO_DB_USER \
    MURANO_HOST_IP \
    MURANO_KEYSTONE_PASSWORD \
    MURANO_KEYSTONE_USER \
    MURANO_SERVICE_PORT \
    MURANO_SERVICE_PROTOCOL \
    RABBIT_PASSWORD \
    RABBITMQ_SERVICE_HOST \
    RABBITMQ_USER \
    VERBOSE_LOGGING

cfg=/etc/murano/murano.conf

# Ref https://murano.readthedocs.org/en/stable-kilo/install/index.html
crudini --set $cfg DEFAULT verbose ${VERBOSE_LOGGING}
crudini --set $cfg DEFAULT rabbit_host ${RABBITMQ_SERVICE_HOST}
crudini --set $cfg DEFAULT rabbit_userid ${RABBITMQ_USER}
crudini --set $cfg DEFAULT rabbit_password ${RABBIT_PASSWORD}
crudini --set $cfg DEFAULT rabbit_virtual_host /
crudini --set $cfg DEFAULT notification_driver messagingv2

crudini --set $cfg database backend mysql
crudini --set $cfg database connection \
    "mysql://${MURANO_DB_USER}:${MURANO_DB_PASSWORD}@${MARIADB_SERVICE_HOST}/${MURANO_DB_NAME}"

crudini --set $cfg keystone auth_url \
    "${KEYSTONE_AUTH_PROTOCOL}://${KEYSTONE_PUBLIC_SERVICE_HOST}:${KEYSTONE_PUBLIC_SERVICE_PORT}/${KEYSTONE_API_VERSION}"

crudini --set $cfg keystone_authtoken auth_uri \
    "${KEYSTONE_AUTH_PROTOCOL}://${KEYSTONE_PUBLIC_SERVICE_HOST}:${KEYSTONE_PUBLIC_SERVICE_PORT}/${KEYSTONE_API_VERSION}"
crudini --set $cfg keystone_authtoken auth_host ${KEYSTONE_PUBLIC_SERVICE_HOST}
crudini --set $cfg keystone_authtoken auth_port ${KEYSTONE_PUBLIC_SERVICE_PORT}
crudini --set $cfg keystone_authtoken auth_protocol ${KEYSTONE_AUTH_PROTOCOL}
crudini --set $cfg keystone_authtoken admin_tenant_name ${ADMIN_TENANT_NAME}
crudini --set $cfg keystone_authtoken admin_user ${MURANO_KEYSTONE_USER}
crudini --set $cfg keystone_authtoken admin_password ${MURANO_KEYSTONE_PASSWORD}

crudini --set $cfg murano url ${MURANO_SERVICE_PROTOCOL}://${MURANO_HOST_IP}:${MURANO_SERVICE_PORT}

crudini --set $cfg rabbitmq host ${RABBITMQ_SERVICE_HOST}
crudini --set $cfg rabbitmq login ${RABBITMQ_USER}
crudini --set $cfg rabbitmq password  ${RABBIT_PASSWORD}
crudini --set $cfg rabbitmq virtual_host /
