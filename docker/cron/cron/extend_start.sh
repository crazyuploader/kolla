#!/bin/bash

echo "@${KOLLA_LOGROTATE_SCHEDULE} /usr/sbin/logrotate /etc/logrotate.conf" > ~/crontab
