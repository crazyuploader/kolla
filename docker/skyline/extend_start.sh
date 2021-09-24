#!/bin/bash

if [[ "${!KOLLA_BOOTSTRAP[*]}" ]]; then
    cd /skyline/libs/skyline-apiserver/ || exit 0
    make db_sync
    exit 0
fi

nginx-generator -o /etc/nginx/nginx.conf
nginx
