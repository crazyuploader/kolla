#!/bin/bash

# This script performs setup necessary to run the Apache httpd web server.

if [[ "$(whoami)" == 'root' ]]; then
    if [[ -e /etc/debian_version ]]; then
        rm -rf /var/run/apache2/* /tmp/apache*
        # TODO (kevko): Remove after migration to rootless will be done
        . /etc/apache2/envvars
    elif [[ -e /etc/redhat-release ]]; then
        rm -rf /var/run/httpd/* /tmp/httpd*
        # TODO (kevko): Remove after migration to rootless will be done
        rm -f /tmp/dhparams.pem
        /usr/libexec/httpd-ssl-gencerts
    fi
fi
