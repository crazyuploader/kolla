#!/bin/bash

set -o errexit

check_required_vars OVS_LOG_FILE \
                    OVS_UNIXSOCK_DIR \
                    OVS_UNIXSOCK

modprobe openvswitch

mkdir -p "${OVS_UNIXSOCK_DIR}"

exec ovs-vswitchd unix:"${OVS_UNIXSOCK}" -vconsole:emer -vsyslog:err -vfile:info --mlockall --log-file="${OVS_LOG_FILE}"

