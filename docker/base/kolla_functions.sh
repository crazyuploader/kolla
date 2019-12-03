#!/bin/bash

# NOTE(pbourke): httpd will not clean up after itself in some cases which
# results in the container not being able to restart. (bug #1489676, 1557036)
kolla_apache_cleanup () {
    if [[ "${KOLLA_BASE_DISTRO}" =~ debian|ubuntu ]]; then
        # Loading Apache2 ENV variables
        . /etc/apache2/envvars
        install -d /var/run/apache2/
        rm -rf /var/run/apache2/*
    else
        rm -rf /var/run/httpd/* /run/httpd/* /tmp/httpd*
    fi
}

#Update httpd logs symlink
kolla_apache_logs_symlink () {
    LOGDIR=$1
    if [[ "${KOLLA_BASE_DISTRO}" =~ debian|ubuntu ]]; then
        sudo rm -f /etc/apache2/logs && sudo ln -sf /var/log/kolla/${LOGDIR} /etc/apache2/logs
    else
        sudo rm -f /etc/httpd/logs && sudo ln -sf /var/log/kolla/${LOGDIR} /etc/httpd/logs
    fi
}
