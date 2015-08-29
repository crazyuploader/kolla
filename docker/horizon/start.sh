#!/bin/bash

set -o errexit

# Loading common functions
source /opt/kolla/kolla-common.sh

if [[ "${KOLLA_BASE_DISTRO}" == "ubuntu" || \
        "${KOLLA_BASE_DISTRO}" == "debian" ]]; then
    CMD="/usr/sbin/apache2"
    ARGS="-DFOREGROUND"

    # Loading Apache2 ENV variables
    source /etc/apache2/envvars
else
    CMD="/usr/sbin/httpd"
    ARGS="-DFOREGROUND"
fi

# Execute config strategy
set_configs

# This step is required because of:
# https://bugzilla.redhat.com/show_bug.cgi?id=1220070
# Running this in the Dockerfile didn't fix the HTTP/500 as a result of the
# missing compress action.
if [[ "${KOLLA_INSTALL_TYPE}" == "binary" ]]; then
    /usr/bin/python /usr/share/openstack-dashboard/manage.py compress --force || :
elif [[ "${KOLLA_INSTALL_TYPE}" == "source" ]]; then
    /usr/bin/python /horizon/manage.py compress --force || :
fi

exec $CMD $ARGS
