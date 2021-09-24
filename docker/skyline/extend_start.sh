#!/bin/bash

if [[ "${!KOLLA_BOOTSTRAP[*]}" ]]; then
    cd /skyline/libs/skyline-apiserver/ || exit 0
    make db_sync
    exit 0
fi

if [[ -n "${SSL_CERTFILE}" && -n "${SSL_KEYFILE}" ]]; then
    nginx-generator -o /etc/nginx/nginx.conf --ssl-certfile "${SSL_CERTFILE}" --ssl-keyfile "${SSL_KEYFILE}"
else
    nginx-generator -o /etc/nginx/nginx.conf
fi

nginx
