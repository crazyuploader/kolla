#!/bin/bash

mkdir -p /var/www/html/reports
mkdir -p /var/log/kolla/rally

if [[ $(stat -c %a /var/log/kolla/rally) != "755" ]]; then
    chmod 755 /var/log/kolla/rally
fi


if [[ "${KOLLA_BASE_DISTRO}" =~ debian|ubuntu ]]; then
    USER="www-data"
    GROUP="rally"
    htpasswd -nbs ${RALLY_REPORTS_ADMIN} ${RALLY_REPORTS_PASS} > /etc/apache2/.htpasswd
else
    USER="apache"
    GROUP="rally"
    htpasswd -nbs ${RALLY_REPORTS_ADMIN} ${RALLY_REPORTS_PASS} > /etc/httpd/.htpasswd
    sed -i 's/^\([^#]\)/#\1/' /etc/httpd/conf.d/welcome.conf
fi

chown ${USER}:${GROUP} /var/www/html/reports
chmod 0770 /var/www/html/reports

. /usr/local/bin/kolla_httpd_setup
