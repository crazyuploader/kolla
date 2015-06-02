#!/bin/bash

. /opt/kolla/kolla-common.sh

check_required_vars KEEPALIVED_HOST_PRIORITIES PUBLIC_IP PUBLIC_INTERFACE

MY_HOSTNAME=`hostname`

for i in ${KEEPALIVED_HOST_PRIORITIES//,/ }; do
    HOST_PRIORITY=(${i//:/ })
    if [ "$MY_HOSTNAME" == "${HOST_PRIORITY[0]}" ]; then
        KEEPALIVED_PRIORITY=${HOST_PRIORITY[1]}
    fi
done

sed -i '
    s|@PUBLIC_INTERFACE@|'$PUBLIC_INTERFACE'|g
    s|@PUBLIC_IP@|'$PUBLIC_IP'|g
    s|@KEEPALIVED_PRIORITY@|'$KEEPALIVED_PRIORITY'|g
' /etc/keepalived/keepalived.conf

exec /usr/sbin/keepalived -nld -p /run/keepalived.pid
