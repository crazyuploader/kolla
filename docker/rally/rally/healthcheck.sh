#!/bin/bash

deployment_status=$(rally deployment list | grep 'kolla' | awk -F '|' '{print $5}' | sed -e 's/[[:space:]]*//g')
verifier_status=$(rally verify list-verifiers | grep 'tempest-verifier' | awk -F '|' '{print $8}' | sed -e 's/[[:space:]]*//g')

if [[ "${deployment_status}" == "deploy->finished" && "${verifier_status}" == "installed" ]]; then
    if [ -e /var/lib/rally/.rally/synced ]; then
        exit 0
    else
        exit 1
    fi
else
    exit 1
fi
