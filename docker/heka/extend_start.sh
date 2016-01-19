#!/bin/bash

# Give processes executed with the "kolla" group the permission create files
# and sub-directories in the /var/log directory.
#
# Set the setgid permission on the /var/log directory so that new files and
# sub-directories in that directory inherit its group id.
sudo chown -R heka:kolla /var/log
sudo chmod -R 2775 /var/log

# Give hekad the permission to create the "log" Unix mnt-devet file in the
# /mnt-dev directory.
sudo chown heka:kolla /mnt-dev

# hekad will create the /mnt-dev/log Unix mnt-devet file, so make sure
# it's not present or hekad will fail
if [[ -e "/mnt-dev/log" ]]; then
    rm -rf /mnt-dev/log
fi
