#!/bin/bash

# Workaround for bug #1485079
if [ -f /run/keepalived.pid ]; then
    rm /run/keepalived.pid
fi

# Workaround for bug #1907543
if [ -f /var/run/checkers.pid ]; then
    rm /var/run/checkers.pid
fi
