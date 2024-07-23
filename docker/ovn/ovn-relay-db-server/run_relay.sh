#!/usr/bin/sh

cp /var/lib/kolla/config_files/config_relay-*.json /run/ovn
exec /usr/share/ovn/scripts/ovn-ctl $@
