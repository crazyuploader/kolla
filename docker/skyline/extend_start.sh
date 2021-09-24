#!/bin/bash

if [[ ! -d "/var/log/kolla/skyline" ]]; then
    mkdir -p /var/log/kolla/skyline
fi
if [[ $(stat -c %a /var/log/kolla/skyline) != "755" ]]; then
    chmod 755 /var/log/kolla/skyline
fi

if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    alembic upgrade head
    exit 0
fi

if [[ -n "${SSL_CERTFILE}" && -n "${SSL_KEYFILE}" ]]; then
    nginx-generator -o /etc/nginx/nginx.conf --ssl-certfile "${SSL_CERTFILE}" --ssl-keyfile "${SSL_KEYFILE}"
else
    nginx-generator -o /etc/nginx/nginx.conf
fi

nginx
