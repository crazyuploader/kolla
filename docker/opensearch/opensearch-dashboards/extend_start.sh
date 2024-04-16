#!/bin/bash

if [[ ! -d "/var/log/kolla/opensearch-dashboards" ]]; then
    mkdir -p /var/log/kolla/opensearch-dashboards
fi
if [[ $(stat -c %a /var/log/kolla/opensearch-dashboards) != "755" ]]; then
    chmod 755 /var/log/kolla/opensearch-dashboards
fi

export DASHBOARDS_HOME=/usr/share/opensearch-dashboards

PLUGIN_LIST=$($DASHBOARDS_HOME/bin/opensearch-dashboards-plugin list)
echo ${PLUGIN_LIST}

if [[ "${OPENSEARCH_DASHBOARDS_SECURITY_PLUGIN:-True}" == "False" ]]; then
    while [[ $($DASHBOARDS_HOME/bin/opensearch-dashboards-plugin list) =~ "securityDashboards" ]]; do
        $DASHBOARDS_HOME/bin/opensearch-dashboards-plugin remove securityDashboards
    done
fi

PLUGIN_LIST=$($DASHBOARDS_HOME/bin/opensearch-dashboards-plugin list)
echo ${PLUGIN_LIST}