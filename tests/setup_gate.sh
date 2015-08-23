#!/bin/bash

set -o xtrace

export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

sudo parted /dev/xvda print all

pwd

mount

exit 1
