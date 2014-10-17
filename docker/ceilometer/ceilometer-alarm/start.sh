#!/bin/sh

set -e

. /opt/kolla/kolla-common.sh
. /opt/kolla/config-ceilometer.sh


exec /usr/bin/openstack-ceilometer-alarm-evaluator
exec /usr/bin/openstack-ceilometer-alarm-notifier
