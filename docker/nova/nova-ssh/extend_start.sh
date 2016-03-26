#!/bin/bash

if [[ ! -L /dev/log ]]; then
    ln -sf /var/lib/kolla/heka/log /dev/log
fi

SSH_HOST_KEY_TYPES=("rsa" "dsa" "ecdsa" "ed25519")
SSH_HOST_KEY_NAMES=("ssh_host_rsa_key"
                    "ssh_host_dsa_key"
                    "ssh_host_ecdsa_key"
                    "ssh_host_ed25519_key")

for ((i=0;i<${#SSH_HOST_KEY_TYPES[@]};++i)); do
    if [[ ! -f "/etc/ssh/${SSH_HOST_KEY_NAMES[i]}" ]]; then
        ssh-keygen -q -t ${SSH_HOST_KEY_TYPES[i]} -f /etc/ssh/${SSH_HOST_KEY_NAMES[i]} -N ""
    fi

done
