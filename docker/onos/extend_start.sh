#!/bin/bash

# Create log directory, with appropriate permissions
if [[ ! -d "/var/log/kolla/onos" ]]; then
    mkdir -p /var/log/kolla/onos
fi
if [[ $(stat -c %a /var/log/kolla/onos) != "755" ]]; then
    chmod 755 /var/log/kolla/onos
fi
