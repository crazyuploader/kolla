#!/bin/bash

set -o xtrace
set -o errexit

sudo yum install -y parted fdisk

sudo fdisk -l

sudo parted /dev/sda print all

exit 1
