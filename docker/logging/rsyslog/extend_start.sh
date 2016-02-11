#!/bin/bash

if [[ -e "/dev/log" ]]; then
    rm -rf /dev/log
fi

if [[ -e "/run/kolla/log" ]]; then
    rm -rf /run/kolla/log
fi
