#!/bin/bash

set -o xtrace

sudo yum install -y parted

sudo /usr/sbin/parted /dev/sda print all

pwd

exit 1
