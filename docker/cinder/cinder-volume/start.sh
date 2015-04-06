#!/bin/bash

set -e

. /opt/kolla/kolla-common.sh
. /opt/kolla/config-cinder.sh

: ${ISCSI_HELPER:="tgtadm"}
: ${VOLUME_GROUP:="cinder-volumes"}

check_required_vars 
fail_unless_db VOLUME_API_LISTEN ISCSI_IP_ADDRESS

#-----Cinder.conf setup-----

# osapi
crudini --set /etc/cinder/cinder.conf \
	DEFAULT \
        osapi_volume_listen \
	"${VOLUME_API_LISTEN}"

# iscsi
crudini --set /etc/cinder/cinder.conf \
	DEFAULT \
	iscsi_ip_address \
	"${ISCSI_IP_ADDRESS}"
crudini --set /etc/cinder/cinder.conf \
	DEFAULT \
    	iscsi_helper \
        "${ISCSI_HELPER}"

# volume_group
crudini --set /etc/cinder/cinder.conf \
	DEFAULT \
	volume_group \
    	"${VOLUME_GROUP}"
