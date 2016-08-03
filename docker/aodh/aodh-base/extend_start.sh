#!/bin/bash
echo "in base cmad"
if [[ ! -d "/var/log/kolla/aodh" ]]; then
   mkdir -p /var/log/kolla/aodh
   echo "1"
fi
if [[ $(stat -c %a /var/log/kolla/aodh) != "755" ]]; then
   chmod 755 /var/log/kolla/aodh
   echo "2"
fi

source /usr/local/bin/kolla_aodh_extend_start
