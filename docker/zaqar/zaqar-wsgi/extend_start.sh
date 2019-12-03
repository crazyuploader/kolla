#!/bin/bash

. /usr/local/bin/kolla_functions

# Assume the service runs on top of Apache when user is root
if [[ "$(whoami)" == 'root' ]]; then
    kolla_apache_cleanup
fi

kolla_apache_logs_symlink zaqar
