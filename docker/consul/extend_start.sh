#!/bin/bash

# Create log directory, with appropriate permissions
if [[ ! -d "/var/log/kolla/consul" ]]; then
    mkdir -p /var/log/kolla/consul
fi
if [[ $(stat -c %a /var/log/kolla/consul) != "755" ]]; then
    chmod 755 /var/log/kolla/consul
fi

if [[ $(stat -c %U /var/lib/consul/) != "consul" ]]; then
    sudo chown consul: /var/lib/consul/
fi
