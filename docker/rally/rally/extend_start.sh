#!/bin/bash

mkdir -p /var/lib/rally/.ssh

if [[ $(stat -c %U:%G /var/lib/rally/.ssh) != "rally:rally" ]]; then
    chown rally: /var/lib/rally/.ssh
fi

if [[ ! -d "/var/log/kolla/rally" ]]; then
    mkdir -p /var/log/kolla/rally
fi
if [[ $(stat -c %a /var/log/kolla/rally) != "755" ]]; then
    chmod 755 /var/log/kolla/rally
fi

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    rally db ensure
    exit 0
fi

# Migrate database and exit if KOLLA_UPGRADE variable is set. This catches all cases
# of the KOLLA_UPGRADE variable being set, including empty.
if [[ "${!KOLLA_UPGRADE[@]}" ]]; then
    rally db upgrade
    exit 0
fi

RALLY_SYNCED="/var/lib/rally/.rally/synced"

if [ -e "/etc/rally/deployment.yaml" ]; then
    if /usr/sbin/ip a | egrep -q "${KOLLA_INTERNAL_VIP}|${KOLLA_EXTERNAL_VIP}" || [ "$(echo "${RALLY_SSH_HOSTS}" | wc -w)" -eq 1 ]; then
        if ! rally deployment list | grep -q "kolla"; then
            echo "[i] Creating deployment kolla."
            rally deployment create --filename /etc/rally/deployment.yaml --name kolla
        else
            echo "[i] Deployment kolla already created."
        fi
        if ! rally verify list-verifiers | grep -q "tempest-verifier"; then
            echo "[i] Creating tempest verifier."
            rally verify create-verifier --source /tempest --type tempest --name tempest-verifier
            while true; do
                STATUS=$(rally verify list-verifiers | grep 'tempest-verifier' | awk -F '|' '{print $8}' | sed -e 's/[[:blank:]]//g')
            
                if [ "$STATUS" == "installed" ]; then
                    echo "[i] Verifier is installed."
                    break
                else
                    echo "[i] Verifier is still installing..."
                    sleep 5
                fi
            done
        else
            echo "[i] Tempest verifier already created."
        fi
        for host in ${RALLY_SSH_HOSTS}; do
            if /usr/sbin/ip a | egrep -q "${host}"; then
                continue
            fi
            rsync -a -e "ssh -p ${RALLY_SSH_PORT} -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o IdentityFile=/var/lib/rally/.ssh/id_rsa" /var/lib/rally/.rally/ rally@${host}:/var/lib/rally/.rally/ --delete >/dev/null 2>&1
            ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o IdentityFile=/var/lib/rally/.ssh/id_rsa -p ${RALLY_SSH_PORT} rally@${host} "touch ${RALLY_SYNCED}"
        done
        touch ${RALLY_SYNCED}
    fi
fi

while [ ! -f "${RALLY_SYNCED}" ]; do
    sleep 5  # Wait for 5 seconds before checking again
done

if [ -e /etc/rally/tempest-verifier.conf ]; then
    rally verify configure-verifier --extend /etc/rally/tempest-verifier.conf
    if [ -e /etc/rally/tempest-verifier-network.conf ]; then
        rally verify configure-verifier --extend /etc/rally/tempest-verifier-network.conf
    fi
fi
