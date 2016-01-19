#!/bin/bash

# Give processes executed with the "kolla" group the permission
# create files and sub-directories in the /var/log directory.
#
# Set the setgid permission on the /var/log directory so that
# new files and sub-directories in that directory inherit its
# group id.
sudo chown -R heka:kolla /var/log
sudo chmod -R 2775 /var/log

# Give hekad the permission to create the "log" Unix socket file
# in the /dev directory.
sudo chown heka:kolla /sock

# hekad will create the /sock/log Unix socket file, so make sure
# it's not present or hekad will fail
if [[ -e "/sock/log" ]]; then
    rm -rf /sock/log
fi
