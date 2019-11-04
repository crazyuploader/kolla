#!/bin/bash

# This will return 0 when it successfully connects to the haproxy daemon via the socket
# Failures return 1

echo -n | socat unix-connect:/var/lib/kolla/haproxy/haproxy.sock stdio > /dev/null
