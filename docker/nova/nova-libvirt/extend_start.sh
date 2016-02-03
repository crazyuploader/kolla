#!/bin/bash

# TODO(SamYaple): Tweak libvirt.conf rather than change permissions.
# Fix permissions for libvirt
# Do not remove unless CentOS has been validated
if [[ -c /dev/kvm ]]; then
    chmod 660 /dev/kvm
    chown root:kvm /dev/kvm
fi

if [[ ! -e "/var/log/nova" ]]; then
    mkdir -p /var/log/nova
fi
if [[ $(stat -c %a /var/log/nova) != "755" ]]; then
    chmod 755 /var/log/nova
fi
