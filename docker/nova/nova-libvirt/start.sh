#!/bin/bash
set -o errexit

CMD="/usr/sbin/libvirtd"
export SERVICE=libvirt

# Loading common functions.
source /opt/kolla/kolla-common.sh

# Execute config strategy
set_configs

python /opt/kolla/set_configs.py
ARGS=$(cat /command_options)

# TODO(SamYaple): Tweak libvirt.conf rather than change permissions.
# Fix permissions for libvirt
if [[ -c /dev/kvm ]]; then
    chmod 660 /dev/kvm
    chown root:kvm /dev/kvm
fi

echo "Running command: ${CMD} ${ARGS}"
exec $CMD $ARGS
