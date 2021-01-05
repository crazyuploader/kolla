#!/bin/bash

proxysql \
	--reload \
        --exit-on-error \
        --idle-threads \
        --no-version-check \
	-f -D /var/lib/proxysql -c /etc/proxysql.cnf
