#!/bin/bash
set -e
. /opt/kolla/kolla-common.sh

cfg=/etc/nova/nova.conf

check_required_vars PUBLIC_IP NOVA_VNCPROXY_SERVICE_HOST NOVA_VNCPROXY_PORT

# Listen on all interfaces on port $NOVA_VNCPROXY_PORT for incoming novnc
# requests.
# The base_url is given to clients to connect to, like Horizon, so this could
# very well be fancy DNS name.
echo Configuring VNC...
crudini --set $cfg DEFAULT vnc_enabled "True"
crudini --set $cfg DEFAULT novncproxy_host "${NOVA_VNCPROXY_SERVICE_HOST}"
crudini --set $cfg DEFAULT novncproxy_port "${NOVA_VNCPROXY_PORT}"
crudini --set $cfg DEFAULT novncproxy_base_url "http://${PUBLIC_IP}:${NOVA_VNCPROXY_PORT}/vnc_auto.html"

echo Starting nova-novncproxy
exec /usr/bin/nova-novncproxy
