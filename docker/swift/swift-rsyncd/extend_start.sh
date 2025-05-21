#!/bin/bash

if [ -d /srv/node ]; then
    sudo find /srv/node/ -maxdepth 1 -type d -exec chown swift:swift {} \;
fi