#!/bin/bash

exec sudo --chown swift:swift find /srv/node/ -maxdepth 1 -type d -execdir chown swift:swift {} \;
