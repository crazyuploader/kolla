#!/bin/bash

mkdir -p /var/www/html/reports
mkdir -p /var/log/kolla/rally

if [[ $(stat -c %a /var/log/kolla/rally) != "755" ]]; then
    chmod 755 /var/log/kolla/rally
fi

htpasswd -nbs ${RALLY_REPORTS_ADMIN} ${RALLY_REPORTS_PASS} > /etc/apache2/.htpasswd

if [[ "${KOLLA_BASE_DISTRO}" =~ debian|ubuntu ]]; then
    USER="www-data"
    GROUP="rally"
else
    USER="apache"
    GROUP="rally"
fi

chown ${USER}:${GROUP} /var/www/html/reports
chmod 0770 /var/www/html/reports

. /usr/local/bin/kolla_httpd_setup
