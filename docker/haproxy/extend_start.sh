#!/bin/bash

# Set datagram receiving queue length to 128 for haproxy's socket
sysctl net.unix.max_dgram_qlen=128

# We are intentionally not using exec so we can reload the haproxy config later
echo "Running command: '${CMD}'"
$CMD

# TODO(SamYaple): This has the potential for a race condition triggered by a
#                 config reload that could cause the container to exit
retry=0
while [ $retry -lt 3 ]; do
    if [ ! -e "/proc/$(cat /run/haproxy.pid)" ]; then
        retry=$((retry+1))
        sleep 2
        continue
    fi
    retry=0
    sleep 5
done

# Based on the above loop this point should never be reached
exit 1
