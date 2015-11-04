#!/bin/bash

set -o errexit

dind_containers=( $(docker ps -a --no-trunc | awk '/kolla_*/ {print $1}') )
btrfs_subvolumes=( $(btrfs su li -a /var/lib/docker | sed -e 's|<FS_TREE>|/var/lib|g' | awk '!/docker$/ {print $(NF)}') )

for container in ${dind_containers[@]}; do
    btrfs subvolume snapshot /var/lib/docker /var/lib/docker/btrfs/subvolumes/${container}/var/lib/docker
    rmdir /var/lib/docker/btrfs/subvolumes/${container}/var/lib/docker/btrfs/subvolumes/*
    for subvolume in ${btrfs_subvolumes[@]}; do
        btrfs subvolume snapshot ${subvolume} /var/lib/docker/btrfs/subvolumes/${container}${subvolume}
    done
    touch /var/lib/docker/btrfs/subvolumes/${container}/kolla_dind_ready
done
