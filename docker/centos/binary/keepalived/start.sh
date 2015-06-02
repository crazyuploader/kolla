#!/bin/bash

KEEPALIVED_PRIORITY=1
MY_HOSTNAME=`hostname`
for i in $(echo $KEEPALIVED_HOST_PRIORITIES | tr "," "\n")
do
    HOST_PRIORITY=(${i//:/ })
    if [ "$MY_HOSTNAME" == "${HOST_PRIORITY[0]}" ]
    then
         KEEPALIVED_PRIORITY=${HOST_PRIORITY[1]}
    fi
done

sed -i '
    s|@PUBLIC_INTERFACE@|'"$PUBLIC_INTERFACE"'|g
    s|@PUBLIC_IP@|'"$PUBLIC_IP"'|g
    s|@KEEPALIVED_PRIORITY@|'"$KEEPALIVED_PRIORITY"'|g
' /etc/keepalived/keepalived.conf

exec /usr/sbin/keepalived -ndl -p /run/keepalived.pid
