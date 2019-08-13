#!/bin/bash

. ${HEALTHCHECK_SCRIPTS:-/usr/local/bin}/healthcheck_common.sh

healthcheck_curl http://${bind_host}:${bind_port}/api/config.json
