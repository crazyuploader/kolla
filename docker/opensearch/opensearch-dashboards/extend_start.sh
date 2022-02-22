#!/bin/bash

if [[ ! -d "/var/log/kolla/opensearch" ]]; then
    mkdir -p /var/log/kolla/opensearch
fi
if [[ $(stat -c %a /var/log/kolla/opensearch) != "755" ]]; then
    chmod 755 /var/log/kolla/opensearch
fi

if [[ "${OPENSEARCH_DASHBOARDS_SECURITY_PLUGIN:-True}" == "False" ]]; then
    echo "Listing OpenSearch Dashboards plugins"
    /usr/share/opensearch-dashboards/bin/opensearch-dashboards-plugin list
    echo "Disabling OpenSearch Dashboards securityDashboards plugin"
    /usr/share/opensearch-dashboards/bin/opensearch-dashboards-plugin remove securityDashboards
fi
