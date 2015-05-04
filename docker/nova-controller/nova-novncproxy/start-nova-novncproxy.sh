#!/bin/bash
set -e

echo Configuring VNC...
crudini --set $cfg DEFAULT vnc_enabled True
crudini --set $cfg DEFAULT novncproxy_host 0.0.0.0
crudini --set $cfg DEFAULT novncproxy_port 6080
crudini --set $cfg DEFAULT novncproxy_base_url http://${PUBLIC_IP}:6080/vnc_auto.html

echo Starting nova-novncproxy
exec /usr/bin/nova-novncproxy
