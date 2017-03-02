#!/bin/bash

# Only update permissions if permissions need to be updated
if [[ -d "/var/lib/neutron/kolla" && $(stat -c %U:%G /var/lib/neutron/kolla) != "neutron:neutron" ]]; then
    sudo chown neutron: /var/lib/neutron/kolla
fi
