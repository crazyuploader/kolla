#!/bin/bash

set -o xtrace
set -o errexit

export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

# TODO(SamYaple): This check could be much better, but should work for now
if [[ $(hostname | grep rax) ]]; then
    export DEV="xvde"
else
    echo "Assuming this is an hpcloud box"
    export DEV="vdb"
fi

# Just for mandre :)
if [[ ! -f /etc/sudoers.d/jenkins ]]; then
    echo "jenkins ALL=(:docker) NOPASSWD: ALL" | sudo tee /etc/sudoers.d/jenkins
fi

# This creates a logs directory for the devstack logs publisher
mkdir logs
# We symlink the logs dir to a known location
ln -s $(pwd)/logs /tmp/logs

ip a

for file in $(ls /etc/nodepool/); do
    cat /etc/nodepool/$file
done

for ip in $(cat /etc/nodepool/sub_nodes_private); do
    ssh $ip ip a
done

sudo -H pip install "ansible<2"

ansible all -m setup
