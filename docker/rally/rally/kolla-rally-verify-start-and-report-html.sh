#!/bin/bash

args="$@"

rm -rf /tmp/run
rm -rf /tmp/report.html

RALLY_SYNCED="/var/lib/rally/.rally/synced"

while [ ! -f "${RALLY_SYNCED}" ]; do
    sleep 5  # Wait for 5 seconds before checking again
done

rally $args > /tmp/run 2>&1
RESULT=${?}
VERIFY_UUID=$(grep 'UUID=' /tmp/run | sed -e 's/\(.*UUID=\)\(.*\)\().*\)/\2/g' | tail -n 1)

rally verify report --uuid ${VERIFY_UUID} --type html --to /tmp/report.html > /dev/null 2>&1

if /usr/sbin/ip a | egrep -q "${KOLLA_INTERNAL_VIP}/|${KOLLA_EXTERNAL_VIP}/" || [ "$(echo "${RALLY_SSH_HOSTS}" | wc -w)" -eq 1 ]; then
    for host in ${RALLY_SSH_HOSTS}; do
        if /usr/sbin/ip a | egrep -q "${host}/"; then
            cp /tmp/report.html /var/www/html/reports/${VERIFY_UUID}.html
            chown www-data:rally /var/www/html/reports/${VERIFY_UUID}.html
            continue
        fi
        rsync -a -e "ssh -p ${RALLY_SSH_PORT} -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o IdentityFile=/var/lib/rally/.ssh/id_rsa" /var/www/html/reports/${VERIFY_UUID}.html rally@${host}:/var/www/html/reports/${VERIFY_UUID}.html >/dev/null 2>&1
    done
fi

cat /tmp/report.html

exit ${RESULT}
