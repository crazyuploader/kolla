#!/bin/bash

# Script to setup and start apache2

. /usr/local/bin/kolla_httpd_setup

/usr/sbin/apache2 -DFOREGROUND
