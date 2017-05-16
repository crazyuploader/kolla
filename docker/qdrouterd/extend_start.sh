#!/bin/bash

# Create log directory, with appropriate permissions
if [[ ! -d "/var/log/kolla/qdrouterd" ]]; then
    mkdir -p /var/log/kolla/qdrouterd
fi
if [[ $(stat -c %a /var/log/kolla/qdrouterd) != "755" ]]; then
    chmod 755 /var/log/kolla/qdrouterd
fi
