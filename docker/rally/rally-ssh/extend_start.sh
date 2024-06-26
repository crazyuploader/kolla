#!/bin/bash

mkdir -p /var/lib/rally/.ssh

if [[ $(stat -c %U:%G /var/lib/rally/.ssh) != "rally:rally" ]]; then
    chown rally: /var/lib/rally/.ssh
fi

SSH_HOST_KEY_TYPES=( "rsa" "dsa" "ecdsa" "ed25519" )

for key_type in ${SSH_HOST_KEY_TYPES[@]}; do
    KEY_PATH=/etc/ssh/ssh_host_${key_type}_key
    if [[ ! -f "${KEY_PATH}" ]]; then
        ssh-keygen -q -t ${key_type} -f ${KEY_PATH} -N ""
    fi
done
