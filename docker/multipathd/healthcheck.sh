#!/bin/bash

. ${HEALTHCHECK_SCRIPTS:-/usr/local/bin}/healthcheck_common.sh

multipathd show status
exit $?
