#!/bin/bash

# Just create index.html so apache can return index.html and 200 OK
find /www/data/ -maxdepth 1 -mindepth 1 -type d -exec sh -c "echo 'healthy' > {}/index.html" \;

. /usr/local/bin/kolla_httpd_setup
