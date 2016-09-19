#!/bin/bash

if [[ ! -d "/var/lib/cloudkitty/states/" ]]; then
    mkdir -p /var/lib/cloudkitty/states/
fi

if [[ $(stat -c %a /var/lib/cloudkitty/states/) != "755" ]]; then
    chmod 755 /var/lib/cloudkitty/states/
fi

if [[ $(stat -c %U /var/lib/cloudkitty/states/) != "cloudkitty" ]]; then
    chown -R cloudkitty: /var/lib/cloudkitty/states/
fi
