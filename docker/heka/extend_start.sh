#!/bin/bash

# Give processes executed with the "kolla" group the permission to create files
# and sub-directories in the /var/log directory.
#
# Also set the setgid permission on the /var/log directory so that new files
# and sub-directories in that directory inherit its group id ("kolla").

if [[ $(stat -c %U:%G /var/log) != "heka:kolla" ]]; then
    sudo chown heka:kolla /var/log
fi
if [[ $(stat -c %a /var/log) != "2775" ]]; then
    sudo chmod 2775 /var/log
fi

# /var/cache/hekad is what the Heka daemon will use for persistent storage
# through process restarts, so make "heka" the user of that directory.
if [[ $(stat -c %U:%G /var/cache/hekad) != "heka:heka" ]]; then
    sudo chown heka: /var/cache/hekad
fi

# Give hekad the permission to create the "log" Unix socket file in the
# /host-dev directory.
if [[ $(stat -c %U:%G /host-dev) != "heka:kolla" ]]; then
    sudo chown heka:kolla /host-dev
fi

# The Heka daemon will create the /host-dev/log Unix socket file, so make sure
# it's not present or the Heka daemon will fail when starting.
if [[ -e "/host-dev/log" ]]; then
    rm -rf /host-dev/log
fi
