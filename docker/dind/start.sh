#!/bin/bash

set -o errexit
set -o nounset

# External processes will be occuring and we must wait for then.
while [[ ! -e "/kolla_dind_ready" ]]; do
    sleep 1
done

docker daemon -s btrfs 2>&1 > docker.log &
docker_pid=$!

mkdir /var/run/sshd
/usr/sbin/sshd -D 2>&1 > sshd.log &
sshd_pid=$!

mkdir -p /root/.ssh/
echo "${SSH_PUB}" > /root/.ssh/authorized_keys

# Wait until child processes exit (they should never exit)
wait
