#!/bin/bash

set -o xtrace

sudo yum install -y parted

sudo parted /dev/sda print all

ls

find / -type f

exit 1
