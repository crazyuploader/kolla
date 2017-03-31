#!/bin/bash

if [[ ! -d "/var/log/kolla/nginx" ]]; then
    mkdir -p /var/log/kolla/nginx
fi
if [[ $(stat -c %a /var/log/kolla/nginx) != "755" ]]; then
    chmod 755 /var/log/kolla/nginx
fi
