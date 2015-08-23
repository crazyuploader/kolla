#!/bin/bash
SOURCE="/opt/kolla/horizon/local_settings"
TARGET="/usr/local/lib/python2.7/dist-packages/openstack_dashboard/local/local_settings.py"
OWNER="www-data"

if [[ -f "$SOURCE" ]]; then
    cp $SOURCE $TARGET
    chown ${OWNER}: $TARGET
    chmod 0644 $TARGET
fi

if [[ "${KOLLA_BASE_DISTRO}" == "ubuntu" || \
        "${KOLLA_BASE_DISTRO}" == "debian" ]]; then
    SOURCE="/opt/kolla/horizon/openstack-dashboard.conf"
    TARGET="/etc/apache2/sites-enabled/openstack-dashboard.conf"
else
    SOURCE="/opt/kolla/keystone/wsgi-keystone.conf"
    TARGET="/etc/httpd/sites.d/wsgi-keystone.conf"
fi

if [[ -f "$SOURCE" ]]; then
    cp $SOURCE $TARGET
    chown ${OWNER}: $TARGET
    chmod 0644 $TARGET
fi
