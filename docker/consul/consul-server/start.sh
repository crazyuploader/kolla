#!/bin/bash
set -o errexit

# Loading common functions.
source /opt/kolla/kolla-common.sh

echo "Running command: ${CMD}"
exec $CMD
