#!/bin/sh

set -e

echo "Starting guests."
/usr/libexec/libvirt-guests.sh start

echo "Starting virtlockd."
/usr/sbin/virtlockd &

sleep 3

echo "Starting libvirtd."
/usr/sbin/libvirtd
