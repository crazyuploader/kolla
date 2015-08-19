#!/bin/bash

echo \$ModLoad imudp >> /etc/rsyslog.conf
echo \$UDPServerRun 514 >> /etc/rsyslog.conf

rsyslogd

tail -f /dev/null