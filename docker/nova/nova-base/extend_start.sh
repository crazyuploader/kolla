#!/bin/bash

if [[ ! -d "/var/log/kolla/nova" ]]; then
    mkdir -p /var/log/kolla/nova
fi
if [[ $(stat -c %a /var/log/kolla/nova) != "755" ]]; then
    chmod 755 /var/log/kolla/nova
fi

python -c 'import libvirt;print(libvirt);'
python -c 'import libvirt;dir(libvirt);'
if [[ -f /usr/lib/python2.7/site-packages/libvirt.py ]]; then
    cat /usr/lib/python2.7/site-packages/libvirt.py
    ls -alh /usr/lib/python2.7/site-packages/
    sudo rm -rf /usr/lib/python2.7/site-packages/libvirt.pyc
else
    echo 'do not found the libvirt file'
fi

source /usr/local/bin/kolla_nova_extend_start
