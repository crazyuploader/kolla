#!/bin/bash

set -o xtrace

sudo parted /dev/sda print all

exit 1
