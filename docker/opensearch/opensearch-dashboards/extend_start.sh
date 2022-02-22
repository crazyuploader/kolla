#!/bin/bash

if [[ ! -d "/var/log/kolla/opensearch" ]]; then
    mkdir -p /var/log/kolla/opensearch
fi
if [[ $(stat -c %a /var/log/kolla/opensearch) != "755" ]]; then
    chmod 755 /var/log/kolla/opensearch
fi

echo "Enabled OpenSearch Dashboards plugins:"
/usr/share/opensearch-dashboards/bin/opensearch-dashboards-plugin list

if [[ "${OPENSEARCH_DASHBOARDS_SECURITY_PLUGIN}" == "False" ]]; then
    echo "Disabling OpenSearch Dashboards securityDashboards plugin"
    /usr/share/opensearch-dashboards/bin/opensearch-dashboards-plugin remove securityDashboards
fi
