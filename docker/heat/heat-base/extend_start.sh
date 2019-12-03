#!/bin/bash

. /usr/local/bin/kolla_functions

if [[ ! -d "/var/log/kolla/heat" ]]; then
    mkdir -p /var/log/kolla/heat
fi
if [[ $(stat -c %a /var/log/kolla/heat) != "755" ]]; then
    chmod 755 /var/log/kolla/heat
fi

# Assume the service runs on top of Apache when user is root
if [[ "$(whoami)" == 'root' ]]; then
    kolla_apache_cleanup
fi

kolla_apache_logs_symlink heat

. /usr/local/bin/kolla_heat_extend_start
