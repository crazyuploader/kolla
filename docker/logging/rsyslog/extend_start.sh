#!/bin/bash

if [[ -e "/var/lib/kolla/log" ]]; then
    rm -rf /var/lib/kolla/log
fi
