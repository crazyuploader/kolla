#!/bin/bash

set -e

. /opt/kolla/kolla-common.sh

check_required_vars RABBITMQ_USER RABBITMQ_PASS RABBITMQ_NODENAME

# TODO: replace with generic kolla-common function with a timeout
# should watch for development https://github.com/docker/docker/issues/7445
while ! exec 6<>/dev/tcp/rabbitmq/$RABBITMQ_MGMT_PORT; do
    echo "$(date) - waiting to connect to rabbitmq:$RABBITMQ_MGMT_PORT"
    sleep 3
done

nodestring=$(curl -u $RABBITMQ_USER:$RABBITMQ_PASS http://rabbitmq:$RABBITMQ_MGMT_PORT/api/overview | jq -r '.node')
node=$(echo $nodestring | cut -d @ -f 1)

if [ "$node" != "$RABBITMQ_NODENAME" ]; then
    exit 1
fi
