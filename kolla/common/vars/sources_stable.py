# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

SOURCES_STABLE = {
    'openstack-base': {
        'type': 'url',
        'location': ('${tarballs_base}/requirements/'
                     'requirements-${openstack_release}.tar.gz')},
    'almanach-base': {
        'type': 'url',
        'location': ('${tarballs_base}/almanach/'
                     'almanach-${openstack_release}.tar.gz')},
    'aodh-base': {
        'type': 'url',
        'location': ('${tarballs_base}/aodh/'
                     'aodh-${openstack_release}.tar.gz')},
    'barbican-base': {
        'type': 'url',
        'location': ('${tarballs_base}/barbican/'
                     'barbican-${openstack_release}.tar.gz')},
    'bifrost-base': {
        'type': 'url',
        'location': ('${tarballs_base}/bifrost/'
                     'bifrost-${openstack_release}.tar.gz')},
    'blazar-base': {
        'type': 'url',
        'location': ('${tarballs_base}/blazar/'
                     'blazar-${openstack_release}.tar.gz')},
    'ceilometer-base': {
        'type': 'url',
        'location': ('${tarballs_base}/ceilometer/'
                     'ceilometer-${openstack_release}.tar.gz')},
    'ceilometer-base-plugin-panko': {
        'type': 'url',
        'location': ('${tarballs_base}/panko/'
                     'panko-${openstack_release}.tar.gz')},
    'cinder-base': {
        'type': 'url',
        'location': ('${tarballs_base}/cinder/'
                     'cinder-${openstack_release}.tar.gz')},
    'congress-base': {
        'type': 'url',
        'location': ('${tarballs_base}/congress/'
                     'congress-${openstack_release}.tar.gz')},
    'cloudkitty-base': {
        'type': 'url',
        'location': ('${tarballs_base}/cloudkitty/'
                     'cloudkitty-${openstack_release}.tar.gz')},
    'cyborg-base': {
        'type': 'url',
        'location': ('${tarballs_base}/cyborg/'
                     'cyborg-${openstack_release}.tar.gz')},
    'designate-base': {
        'type': 'url',
        'location': ('${tarballs_base}/designate/'
                     'designate-${openstack_release}.tar.gz')},
    'dragonflow-base': {
        'type': 'url',
        'location': ('${tarballs_base}/dragonflow/'
                     'dragonflow-${openstack_release}.tar.gz')},
    'ec2-api': {
        'type': 'url',
        'location': ('${tarballs_base}/ec2-api/'
                     'ec2-api-${openstack_release}.tar.gz')},
    'freezer-api': {
        'type': 'url',
        'location': ('${tarballs_base}/freezer-api/'
                     'freezer-api-${openstack_release}.tar.gz')},
    'freezer-base': {
        'type': 'url',
        'location': ('${tarballs_base}/freezer/'
                     'freezer-${openstack_release}.tar.gz')},
    'glance-base': {
        'type': 'url',
        'location': ('${tarballs_base}/glance/'
                     'glance-${openstack_release}.tar.gz')},
    'gnocchi-base': {
        'type': 'git',
        'reference': '${openstack_release}',
        'location': ('https://github.com/gnocchixyz/'
                     'gnocchi.git')},
    'heat-base': {
        'type': 'url',
        'location': ('${tarballs_base}/heat/'
                     'heat-${openstack_release}.tar.gz')},
    'horizon': {
        'type': 'url',
        'location': ('${tarballs_base}/horizon/'
                     'horizon-${openstack_release}.tar.gz')},
    'horizon-plugin-blazar-dashboard': {
        'type': 'url',
        'location': ('${tarballs_base}/blazar-dashboard/'
                     'blazar-dashboard-${openstack_release}.tar.gz')},
    'horizon-plugin-congress-dashboard': {
        'type': 'url',
        'location': ('${tarballs_base}/congress-dashboard/'
                     'congress-dashboard-${openstack_release}.tar.gz')},
    'horizon-plugin-cloudkitty-dashboard': {
        'type': 'url',
        'location': ('${tarballs_base}/cloudkitty-dashboard/'
                     'cloudkitty-dashboard-${openstack_release}.tar.gz')},
    'horizon-plugin-designate-dashboard': {
        'type': 'url',
        'location': ('${tarballs_base}/designate-dashboard/'
                     'designate-dashboard-${openstack_release}.tar.gz')},
    'horizon-plugin-fwaas-dashboard': {
        'type': 'url',
        'location': ('${tarballs_base}/neutron-fwaas-dashboard/'
                     'neutron-fwaas-dashboard-${openstack_release}.tar.gz')},
    'horizon-plugin-freezer-web-ui': {
        'type': 'url',
        'location': ('${tarballs_base}/freezer-web-ui/'
                     'freezer-web-ui-${openstack_release}.tar.gz')},
    'horizon-plugin-heat-dashboard': {
        'type': 'url',
        'location': ('${tarballs_base}/heat-dashboard/'
                     'heat-dashboard-${openstack_release}.tar.gz')},
    'horizon-plugin-ironic-ui': {
        'type': 'url',
        'location': ('${tarballs_base}/ironic-ui/'
                     'ironic-ui-${openstack_release}.tar.gz')},
    'horizon-plugin-karbor-dashboard': {
        'type': 'url',
        'location': ('${tarballs_base}/karbor-dashboard/'
                     'karbor-dashboard-${openstack_release}.tar.gz')},
    'horizon-plugin-magnum-ui': {
        'type': 'url',
        'location': ('${tarballs_base}/magnum-ui/'
                     'magnum-ui-${openstack_release}.tar.gz')},
    'horizon-plugin-manila-ui': {
        'type': 'url',
        'location': ('${tarballs_base}/manila-ui/'
                     'manila-ui-${openstack_release}.tar.gz')},
    'horizon-plugin-masakari-dashboard': {
        'type': 'url',
        'location': ('${tarballs_base}/masakari-dashboard/'
                     'masakari-dashboard-${openstack_release}.tar.gz')},
    'horizon-plugin-mistral-dashboard': {
        'type': 'url',
        'location': ('${tarballs_base}/mistral-dashboard/'
                     'mistral-dashboard-${openstack_release}.tar.gz')},
    'horizon-plugin-monasca-ui': {
        'type': 'url',
        'location': ('${tarballs_base}/monasca-ui/'
                     'monasca-ui-${openstack_release}.tar.gz')},
    'horizon-plugin-murano-dashboard': {
        'type': 'url',
        'location': ('${tarballs_base}/murano-dashboard/'
                     'murano-dashboard-${openstack_release}.tar.gz')},
    'horizon-plugin-neutron-vpnaas-dashboard': {
        'type': 'url',
        'location': ('${tarballs_base}/neutron-vpnaas-dashboard/'
                     'neutron-vpnaas-dashboard-${openstack_release}.tar.gz')},
    'horizon-plugin-octavia-dashboard': {
        'type': 'url',
        'location': ('${tarballs_base}/octavia-dashboard/'
                     'octavia-dashboard-${openstack_release}.tar.gz')},
    'horizon-plugin-qinling-dashboard': {
        'type': 'url',
        'location': ('${tarballs_base}/qinling-dashboard/'
                     'qinling-dashboard-${openstack_release}.tar.gz')},
    'horizon-plugin-sahara-dashboard': {
        'type': 'url',
        'location': ('${tarballs_base}/sahara-dashboard/'
                     'sahara-dashboard-${openstack_release}.tar.gz')},
    'horizon-plugin-searchlight-ui': {
        'type': 'url',
        'location': ('${tarballs_base}/searchlight-ui/'
                     'searchlight-ui-${openstack_release}.tar.gz')},
    'horizon-plugin-senlin-dashboard': {
        'type': 'url',
        'location': ('${tarballs_base}/senlin-dashboard/'
                     'senlin-dashboard-${openstack_release}.tar.gz')},
    'horizon-plugin-solum-dashboard': {
        'type': 'url',
        'location': ('${tarballs_base}/solum-dashboard/'
                     'solum-dashboard-${openstack_release}.tar.gz')},
    'horizon-plugin-tacker-dashboard': {
        'type': 'url',
        'location': ('${tarballs_base}/tacker-horizon/'
                     'tacker-horizon-${openstack_release}.tar.gz')},
    'horizon-plugin-trove-dashboard': {
        'type': 'url',
        'location': ('${tarballs_base}/trove-dashboard/'
                     'trove-dashboard-${openstack_release}.tar.gz')},
    'horizon-plugin-vitrage-dashboard': {
        'type': 'url',
        'location': ('${tarballs_base}/vitrage-dashboard/'
                     'vitrage-dashboard-${openstack_release}.tar.gz')},
    'horizon-plugin-watcher-dashboard': {
        'type': 'url',
        'location': ('${tarballs_base}/watcher-dashboard/'
                     'watcher-dashboard-${openstack_release}.tar.gz')},
    'horizon-plugin-zaqar-ui': {
        'type': 'url',
        'location': ('${tarballs_base}/zaqar-ui/'
                     'zaqar-ui-${openstack_release}.tar.gz')},
    'horizon-plugin-zun-ui': {
        'type': 'url',
        'location': ('${tarballs_base}/zun-ui/'
                     'zun-ui-${openstack_release}.tar.gz')},
    'ironic-base': {
        'type': 'url',
        'location': ('${tarballs_base}/ironic/'
                     'ironic-${openstack_release}.tar.gz')},
    'ironic-inspector': {
        'type': 'url',
        'location': ('${tarballs_base}/ironic-inspector/'
                     'ironic-inspector-${openstack_release}.tar.gz')},
    'karbor-base': {
        'type': 'url',
        'location': ('${tarballs_base}/karbor/'
                     'karbor-${openstack_release}.tar.gz')},
    'keystone-base': {
        'type': 'url',
        'location': ('${tarballs_base}/keystone/'
                     'keystone-${openstack_release}.tar.gz')},
    'kuryr-base': {
        'type': 'url',
        'location': ('${tarballs_base}/kuryr/'
                     'kuryr-${openstack_release}.tar.gz')},
    'kuryr-libnetwork': {
        'type': 'url',
        'location': ('${tarballs_base}/kuryr-libnetwork/'
                     'kuryr-libnetwork-${openstack_release}.tar.gz')},
    'magnum-base': {
        'type': 'url',
        'location': ('${tarballs_base}/magnum/'
                     'magnum-${openstack_release}.tar.gz')},
    'manila-base': {
        'type': 'url',
        'location': ('${tarballs_base}/manila/'
                     'manila-${openstack_release}.tar.gz')},
    'masakari-base': {
        'type': 'url',
        'location': ('${tarballs_base}/masakari/'
                     'masakari-${openstack_release}.tar.gz')},
    'masakari-monitors': {
        'type': 'url',
        'location': ('${tarballs_base}/masakari-monitors/'
                     'masakari-monitors-${openstack_release}.tar.gz')},
    'mistral-base': {
        'type': 'url',
        'location': ('${tarballs_base}/mistral/'
                     'mistral-${openstack_release}.tar.gz')},
    'mistral-base-plugin-tacker': {
        'type': 'url',
        'location': ('${tarballs_base}/tacker/'
                     'tacker-${openstack_release}.tar.gz')},
    'monasca-agent': {
        'type': 'url',
        'location': ('${tarballs_base}/monasca-agent/'
                     'monasca-agent-${openstack_release}.tar.gz')},
    'monasca-api': {
        'type': 'url',
        'location': ('${tarballs_base}/monasca-api/'
                     'monasca-api-${openstack_release}.tar.gz')},
    'monasca-log-api': {
        'type': 'url',
        'location': ('${tarballs_base}/monasca-log-api/'
                     'monasca-log-api-${openstack_release}.tar.gz')},
    'monasca-notification': {
        'type': 'url',
        'location': ('${tarballs_base}/monasca-notification/'
                     'monasca-notification-${openstack_release}.tar.gz')},
    'monasca-persister': {
        'type': 'url',
        'location': ('${tarballs_base}/monasca-persister/'
                     'monasca-persister-${openstack_release}.tar.gz')},
    'monasca-statsd': {
        'type': 'url',
        'location': ('${tarballs_base}/monasca-statsd/'
                     'monasca-statsd-${openstack_release}.tar.gz')},
    # FIXME(dszumski): Use openstack tar when infra is fixed
    'monasca-thresh': {
        'type': 'url',
        'location': ('https://github.com/openstack/monasca-thresh/archive/'
                     '${openstack_release}.tar.gz')},
    'monasca-thresh-additions-monasca-common': {
        'type': 'url',
        'location': ('${tarballs_base}/monasca-common/'
                     'monasca-common-${openstack_release}.tar.gz')},
    'murano-base': {
        'type': 'url',
        'location': ('${tarballs_base}/murano/'
                     'murano-${openstack_release}.tar.gz')},
    'neutron-base': {
        'type': 'url',
        'location': ('${tarballs_base}/neutron/'
                     'neutron-${openstack_release}.tar.gz')},
    'neutron-base-plugin-neutron-fwaas': {
        'type': 'url',
        'location': ('${tarballs_base}/neutron-fwaas/'
                     'neutron-fwaas-${openstack_release}.tar.gz')},
    'neutron-base-plugin-networking-ansible': {
        'type': 'url',
        'location': ('${tarballs_base}/networking-ansible/'
                     'networking-ansible-${openstack_release}.tar.gz')},
    'neutron-base-plugin-networking-baremetal': {
        'type': 'url',
        'location': ('${tarballs_base}/networking-baremetal/'
                     'networking-baremetal-${openstack_release}.tar.gz')},
    'neutron-base-plugin-networking-generic-switch': {
        'type': 'url',
        'location': ('${tarballs_base}/networking-generic-switch/'
                     'networking-generic-switch-${openstack_release}.tar.gz')},
    'neutron-base-plugin-networking-sfc': {
        'type': 'url',
        'location': ('${tarballs_base}/networking-sfc/'
                     'networking-sfc-${openstack_release}.tar.gz')},
    'neutron-base-plugin-vmware-nsx': {
        'type': 'url',
        'location': ('${tarballs_base}/vmware-nsx/'
                     'vmware-nsx-${openstack_release}.tar.gz')},
    'neutron-base-plugin-vpnaas-agent': {
        'type': 'url',
        'location': ('${tarballs_base}/neutron-vpnaas/'
                     'neutron-vpnaas-${openstack_release}.tar.gz')},
    'neutron-bgp-dragent': {
        'type': 'url',
        'location': ('${tarballs_base}/neutron-dynamic-routing/'
                     'neutron-dynamic-routing-${openstack_release}.tar.gz')},
    'neutron-server-opendaylight-plugin-networking-odl': {
        'type': 'url',
        'location': ('${tarballs_base}/networking-odl/'
                     'networking-odl-${openstack_release}.tar.gz')},
    'neutron-server-opendaylight-plugin-networking-bgpvpn': {
        'type': 'url',
        'location': ('${tarballs_base}/networking-bgpvpn/'
                     'networking-bgpvpn-${openstack_release}.tar.gz')},
    'neutron-server-opendaylight-plugin-networking-l2gw': {
        'type': 'url',
        'location': ('${tarballs_base}/networking-l2gw/'
                     'networking-l2gw-${openstack_release}.tar.gz')},
    'neutron-server-opendaylight-plugin-networking-sfc': {
        'type': 'url',
        'location': ('${tarballs_base}/networking-sfc/'
                     'networking-sfc-${openstack_release}.tar.gz')},
    'neutron-server-plugin-neutron-dynamic-routing': {
        'type': 'url',
        'location': ('${tarballs_base}/neutron-dynamic-routing/'
                     'neutron-dynamic-routing-${openstack_release}.tar.gz')},
    'neutron-server-plugin-vmware-nsxlib': {
        'type': 'url',
        'location': ('${tarballs_base}/vmware-nsxlib/'
                     'vmware-nsxlib-${openstack_release}.tar.gz')},
    'neutron-vpnaas-agent': {
        'type': 'url',
        'location': ('${tarballs_base}/neutron-vpnaas/'
                     'neutron-vpnaas-${openstack_release}.tar.gz')},
    'neutron-server-ovn-plugin-networking-ovn': {
        'type': 'url',
        'location': ('${tarballs_base}/networking-ovn/'
                     'networking-ovn-${openstack_release}.tar.gz')},
    'neutron-metadata-agent-ovn-plugin-networking-ovn': {
        'type': 'url',
        'location': ('${tarballs_base}/networking-ovn/'
                     'networking-ovn-${openstack_release}.tar.gz')},
    'nova-base': {
        'type': 'url',
        'location': ('${tarballs_base}/nova/'
                     'nova-${openstack_release}.tar.gz')},
    'nova-base-plugin-blazar': {
        'type': 'url',
        'location': ('${tarballs_base}/blazar-nova/'
                     'blazar-nova-${openstack_release}.tar.gz')},
    'nova-base-plugin-mksproxy': {
        'type': 'url',
        'location': ('${tarballs_base}/nova-mksproxy/'
                     'nova-mksproxy-${openstack_release}.tar.gz')},
    'novajoin-base': {
        'type': 'url',
        'location': ('${tarballs_base}/novajoin/'
                     'novajoin-${openstack_release}.tar.gz')},
    'octavia-base': {
        'type': 'url',
        'location': ('${tarballs_base}/octavia/'
                     'octavia-${openstack_release}.tar.gz')},
    'panko-base': {
        'type': 'url',
        'location': ('${tarballs_base}/panko/'
                     'panko-${openstack_release}.tar.gz')},
    'placement-base': {
        'type': 'url',
        'location': ('${tarballs_base}/placement/'
                     'placement-${openstack_release}.tar.gz')},
    'qinling-base': {
        'type': 'url',
        'location': ('${tarballs_base}/qinling/'
                     'qinling-${openstack_release}.tar.gz')},
    'tempest-plugin-tempest-conf': {
        'type': 'url',
        'location': ('${tarballs_base}/python-tempestconf/'
                     'python-tempestconf-${openstack_release}.tar.gz')},
    'tempest-plugin-barbican': {
        'type': 'url',
        'location': ('${tarballs_base}/barbican-tempest-plugin/'
                     'barbican-tempest-plugin-${openstack_release}.tar.gz')},
    'tempest-plugin-blazar': {
        'type': 'url',
        'location': ('${tarballs_base}/blazar-tempest-plugin/'
                     'blazar-tempest-plugin-${openstack_release}.tar.gz')},
    'tempest-plugin-cinder': {
        'type': 'url',
        'location': ('${tarballs_base}/cinder-tempest-plugin/'
                     'cinder-tempest-plugin-${openstack_release}.tar.gz')},
    'tempest-plugin-congress': {
        'type': 'url',
        'location': ('${tarballs_base}/congress-tempest-plugin/'
                     'congress-tempest-plugin-${openstack_release}.tar.gz')},
    'tempest-plugin-ec2api': {
        'type': 'url',
        'location': ('${tarballs_base}/ec2api-tempest-plugin/'
                     'ec2api-tempest-plugin-${openstack_release}.tar.gz')},
    'tempest-plugin-heat': {
        'type': 'url',
        'location': ('${tarballs_base}/heat-tempest-plugin/'
                     'heat-tempest-plugin-${openstack_release}.tar.gz')},
    'tempest-plugin-ironic': {
        'type': 'url',
        'location': ('${tarballs_base}/ironic-tempest-plugin/'
                     'ironic-tempest-plugin-${openstack_release}.tar.gz')},
    'tempest-plugin-keystone': {
        'type': 'url',
        'location': ('${tarballs_base}/keystone-tempest-plugin/'
                     'keystone-tempest-plugin-${openstack_release}.tar.gz')},
    'tempest-plugin-magnum': {
        'type': 'url',
        'location': ('${tarballs_base}/magnum-tempest-plugin/'
                     'magnum-tempest-plugin-${openstack_release}.tar.gz')},
    'tempest-plugin-manila': {
        'type': 'url',
        'location': ('${tarballs_base}/manila-tempest-plugin/'
                     'manila-tempest-plugin-${openstack_release}.tar.gz')},
    'tempest-plugin-mistral': {
        'type': 'url',
        'location': ('${tarballs_base}/mistral-tempest-plugin/'
                     'mistral-tempest-plugin-${openstack_release}.tar.gz')},
    'tempest-plugin-monasca': {
        'type': 'url',
        'location': ('${tarballs_base}/monasca-tempest-plugin/'
                     'monasca-tempest-plugin-${openstack_release}.tar.gz')},
    'tempest-plugin-murano': {
        'type': 'url',
        'location': ('${tarballs_base}/murano-tempest-plugin/'
                     'murano-tempest-plugin-${openstack_release}.tar.gz')},
    'tempest-plugin-neutron': {
        'type': 'url',
        'location': ('${tarballs_base}/neutron-tempest-plugin/'
                     'neutron-tempest-plugin-${openstack_release}.tar.gz')},
    'tempest-plugin-patrole': {
        'type': 'url',
        'location': ('${tarballs_base}/patrole/'
                     'patrole-${openstack_release}.tar.gz')},
    'tempest-plugin-telemetry': {
        'type': 'url',
        'location': ('${tarballs_base}/telemetry-tempest-plugin/'
                     'telemetry-tempest-plugin-${openstack_release}.tar.gz')},
    'tempest-plugin-tripleo-common': {
        'type': 'url',
        'location': ('${tarballs_base}/tripleo-common-tempest-plugin/'
                     'tripleo-common-tempest-plugin-'
                     '${openstack_release}.tar.gz')},
    'tempest-plugin-trove': {
        'type': 'url',
        'location': ('${tarballs_base}/trove-tempest-plugin/'
                     'trove-tempest-plugin-${openstack_release}.tar.gz')},
    'tempest-plugin-vitrage': {
        'type': 'url',
        'location': ('${tarballs_base}/vitrage-tempest-plugin/'
                     'vitrage-tempest-plugin-${openstack_release}.tar.gz')},
    'tempest-plugin-watcher': {
        'type': 'url',
        'location': ('${tarballs_base}/watcher-tempest-plugin/'
                     'watcher-tempest-plugin-${openstack_release}.tar.gz')},
    'tempest-plugin-zaqar': {
        'type': 'url',
        'location': ('${tarballs_base}/zaqar-tempest-plugin/'
                     'zaqar-tempest-plugin-${openstack_release}.tar.gz')},
    'rally': {
        'type': 'url',
        'location': ('${tarballs_base}/rally/'
                     'rally-${openstack_release}.tar.gz')},
    'sahara-base': {
        'type': 'url',
        'location': ('${tarballs_base}/sahara/'
                     'sahara-${openstack_release}.tar.gz')},
    'sahara-base-plugin-ambari': {
        'type': 'url',
        'location': ('${tarballs_base}/sahara-plugin-ambari/'
                     'sahara-plugin-ambari-${openstack_release}.tar.gz')},
    'sahara-base-plugin-cdh': {
        'type': 'url',
        'location': ('${tarballs_base}/sahara-plugin-cdh/'
                     'sahara-plugin-cdh-${openstack_release}.tar.gz')},
    'sahara-base-plugin-mapr': {
        'type': 'url',
        'location': ('${tarballs_base}/sahara-plugin-mapr/'
                     'sahara-plugin-mapr-${openstack_release}.tar.gz')},
    'sahara-base-plugin-spark': {
        'type': 'url',
        'location': ('${tarballs_base}/sahara-plugin-spark/'
                     'sahara-plugin-spark-${openstack_release}.tar.gz')},
    'sahara-base-plugin-storm': {
        'type': 'url',
        'location': ('${tarballs_base}/sahara-plugin-storm/'
                     'sahara-plugin-storm-${openstack_release}.tar.gz')},
    'sahara-base-plugin-vanilla': {
        'type': 'url',
        'location': ('${tarballs_base}/sahara-plugin-vanilla/'
                     'sahara-plugin-vanilla-${openstack_release}.tar.gz')},
    'searchlight-base': {
        'type': 'url',
        'location': ('${tarballs_base}/searchlight/'
                     'searchlight-${openstack_release}.tar.gz')},
    'senlin-base': {
        'type': 'url',
        'location': ('${tarballs_base}/senlin/'
                     'senlin-${openstack_release}.tar.gz')},
    'solum-base': {
        'type': 'url',
        'location': ('${tarballs_base}/solum/'
                     'solum-${openstack_release}.tar.gz')},
    'swift-base': {
        'type': 'url',
        'location': ('${tarballs_base}/swift/'
                     'swift-${openstack_release}.tar.gz')},
    'tacker-base': {
        'type': 'url',
        'location': ('${tarballs_base}/tacker/'
                     'tacker-${openstack_release}.tar.gz')},
    'tacker-base-plugin-networking-sfc': {
        'type': 'url',
        'location': ('${tarballs_base}/networking-sfc/'
                     'networking-sfc-${openstack_release}.tar.gz')},
    'tempest': {
        'type': 'url',
        'location': ('${tarballs_base}/tempest/'
                     'tempest-${openstack_release}.tar.gz')},
    'tripleoclient': {
        'type': 'url',
        'location': ('${tarballs_base}/python-tripleoclient/'
                     'tripleoclient-${openstack_release}.tar.gz')},
    'trove-base': {
        'type': 'url',
        'location': ('${tarballs_base}/trove/'
                     'trove-${openstack_release}.tar.gz')},
    'vitrage-base': {
        'type': 'url',
        'location': ('${tarballs_base}/vitrage/'
                     'vitrage-${openstack_release}.tar.gz')},
    'vmtp': {
        'type': 'url',
        'location': ('${tarballs_base}/vmtp/'
                     'vmtp-${openstack_release}.tar.gz')},
    'watcher-base': {
        'type': 'url',
        'location': ('${tarballs_base}/watcher/'
                     'watcher-${openstack_release}.tar.gz')},
    'zaqar-base': {
        'type': 'url',
        'location': ('${tarballs_base}/zaqar/'
                     'zaqar-${openstack_release}.tar.gz')},
    'zun-base': {
        'type': 'url',
        'location': ('${tarballs_base}/zun/'
                     'zun-${openstack_release}.tar.gz')}
}
