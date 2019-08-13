#!/bin/bash

. ${HEALTHCHECK_SCRIPTS:-/usr/local/bin}/healthcheck_common.sh

check_url=$(get_url_from_vhost /etc/httpd/conf.d/10-heat_api_cfn_wsgi.conf)
healthcheck_curl ${check_url}
