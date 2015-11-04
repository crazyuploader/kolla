#!/bin/bash

set -o errexit

non_root_subvolumes=( $(btrfs su li -a /var/lib/docker | grep 'var/lib' | sed -e 's|<FS_TREE>|/var/lib|g' | awk '!/docker$/ {print $(NF)}') )
for subvolume in ${non_root_subvolumes[@]}; do
    btrfs subvolume del ${subvolume}
done

root_subvolumes=( $(btrfs su li -a /var/lib/docker | grep 'var/lib' | sed -e 's|<FS_TREE>|/var/lib|g' | awk '{print $(NF)}') )
for subvolume in ${root_subvolumes[@]}; do
    btrfs subvolume del ${subvolume}
done
