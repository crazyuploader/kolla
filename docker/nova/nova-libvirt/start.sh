#!/bin/bash
set -o errexit

# Loading common functions.
source /opt/kolla/kolla-common.sh

# Execute config strategy
set_configs

# Generate run command
python /opt/kolla/set_configs.py
CMD=$(cat /command_options)

# TODO(SamYaple): Tweak libvirt.conf rather than change permissions.
# Fix permissions for libvirt
if [[ -c /dev/kvm ]]; then
    chmod 660 /dev/kvm
    chown root:kvm /dev/kvm
fi

echo "Running command: ${CMD}"
exec $CMD
