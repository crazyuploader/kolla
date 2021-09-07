#!/bin/bash

if [[ ! -f "/var/log/kolla/ansible.log" ]]; then
    touch /var/log/kolla/placement/placement-api.log
fi

if [[ $(stat -c %U:%G /var/log/kolla/placement) != "ansible:kolla" ]]; then
    chown -R ansible:kolla /var/log/kolla/ansible.log
fi

if [[ $(stat -c %a /var/log/kolla/ansible.log) != "644" ]]; then
    chmod 644 /var/log/kolla/ansible.log
fi