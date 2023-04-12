#!/usr/bin/env python3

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

import requests
import sys

github_projects = {
    "containernetworking/plugins",
    "etcd-io/etcd",
    "google/cadvisor",
    "google/mtail",
    "greenpau/ovn_exporter",
    "openstack-exporter/openstack-exporter",
    "prometheus/alertmanager",
    "prometheus/blackbox_exporter",
    "prometheus-community/elasticsearch_exporter",
    "prometheus/haproxy_exporter",
    "prometheus/memcached_exporter",
    "prometheus-msteams/prometheus-msteams",
    "prometheus/mysqld_exporter",
    "prometheus/node_exporter",
    "prometheus/prometheus"
}

for project in github_projects:
    response = requests.get(f"https://api.github.com/repos/{project}/"
                            f"releases/latest", timeout=60)

    try:
        if "/" in response.json()["name"]:
            print("/")
            version = response.json()["name"].split("/")[0]
        else:
            version = response.json()["name"]
        print(f"{project} has {response.json()['name']} version")

    # rate limit probably
    except KeyError:
        print(response.json()["message"])
        sys.exit(-1)
