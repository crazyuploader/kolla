#!/bin/bash

set -e

. /opt/kolla/kolla-common.sh
. /opt/kolla/config-cinder.sh

echo "Starting Cinder"
exec /usr/bin/cinder-all
