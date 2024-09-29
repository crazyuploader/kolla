#!/bin/bash

echo "@${KOLLA_LOGROTATE_SCHEDULE} /usr/sbin/logrotate -v /etc/logrotate.conf" > ~/crontab
