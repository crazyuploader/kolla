#!/bin/bash
set -e

. /opt/kolla/config-nova.sh

echo Starting nova-consoleauth
exec /usr/bin/nova-consoleauth
