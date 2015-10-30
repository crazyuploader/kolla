#!/bin/bash

# check if we have iscsi initiator name
if [[ ! -f /etc/iscsi/initiatorname.iscsi ]]; then
    echo "Generating new iSCSI initiator name"
    echo InitiatorName=$(/sbin/iscsi-iname) > /etc/iscsi/initiatorname.iscsi
fi
