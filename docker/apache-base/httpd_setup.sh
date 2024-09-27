#!/bin/bash

# This script performs setup necessary to run the Apache httpd web server.

if [[ "$(whoami)" == 'root' ]]; then
     if [[ -e /etc/debian_version ]]; then
         rm -rf /var/run/apache2/* /tmp/apache*
     elif [[ -e /etc/redhat-release ]]; then
         rm -rf /var/run/httpd/* /tmp/httpd*
     fi
fi
