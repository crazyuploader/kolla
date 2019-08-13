#!/bin/bash

. ${HEALTHCHECK_SCRIPTS:-/usr/local/bin}/halthcheck_common.sh

multipathd show status
exit $?
