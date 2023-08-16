#!/bin/bash

# Give processes executed with the "kolla" group the permission to create files
# and sub-directories in the /var/log/kolla directory.
#
# Also set the setgid permission on the /var/log/kolla directory so that new
# files and sub-directories in that directory inherit its group id ("kolla").

USERGROUP="ovn-bgp-agent:kolla"
OVNBGPAGENT="ovn-bgp-agent"

if [ ! -d /var/log/kolla/ovn-bgp-agent ]; then
    mkdir -p /var/log/kolla/ovn-bgp-agent
fi
if [[ $(stat -c %U:%G /var/log/kolla/ovn-bgp-agent) != "${USERGROUP}" ]]; then
    sudo chown ${USERGROUP} /var/log/kolla/ovn-bgp-agent
fi
if [[ $(stat -c %a /var/log/kolla/ovn-bgp-agent) != "2775" ]]; then
    sudo chmod 2775 /var/log/kolla/ovn-bgp-agent
fi
if [[ (-d /var/lib/${OVNBGPAGENT}) && ($(stat -c %U:%G /var/lib/${OVNBGPAGENT}) != "${USERGROUP}") ]]; then
    sudo chown ${USERGROUP} /var/lib/${OVNBGPAGENT}
fi
