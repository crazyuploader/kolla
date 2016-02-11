#!/bin/bash

if [[ -e "/run/kolla/log" ]]; then
    rm -rf /run/kolla/log
fi
