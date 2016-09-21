#!/usr/bin/env bash

. openrc
. params

openstack stack create -t main.yaml \
    --parameter count_compute=$COUNT_COMPUTE \
    --parameter count_control=$COUNT_CONTROL \
    --parameter count_network=$COUNT_NETWORK \
    --parameter count_storage=$COUNT_STORAGE \
    --parameter image="$IMAGE" \
    --parameter instance_type="$FLAVOR" \
    --parameter key_name="$KEYNAME" \
    --parameter public_net="$NETWORK" \
    --parameter router="$ROUTER" \
    --environment environment.yaml \
    $NAME
