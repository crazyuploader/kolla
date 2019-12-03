#!/bin/bash

#Update httpd logs symlink
if [[ "${KOLLA_BASE_DISTRO}" =~ debian|ubuntu ]]; then
    rm -f /etc/apache2/logs && ln -sf /var/log/kolla/$1 /etc/apache2/logs
else
    rm -f /etc/httpd/logs && ln -sf /var/log/kolla/$1 /etc/httpd/logs
fi
