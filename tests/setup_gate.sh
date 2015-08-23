#!/bin/bash

set -o xtrace
set -o errexit

fdisk -l

parted /dev/sda print all

exit 1
