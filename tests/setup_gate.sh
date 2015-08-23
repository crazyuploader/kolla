#!/bin/bash

set -o xtrace

export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

sudo parted /dev/xvda print all
sudo parted /dev/vda print all

pwd

mount

sudo vgs

sudo lvs

free -m

hostname

cat /etc/hostname

cat /etc/hosts

uname -a

exit 1
