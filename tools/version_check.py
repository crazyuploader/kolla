#!/usr/bin/env python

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

import collections
import os
import re
import sys

from bs4 import BeautifulSoup as bs
from pkg_resources import parse_version
import requests
import six


MAJOR_VERSIONS_MAP = collections.OrderedDict([
    ('ceilometer', 5),
    ('cinder', 7),
    ('designate', 1),
    ('glance', 11),
    ('gnocchi', 1),
    ('heat', 5),
    ('horizon', 8),
    ('ironic', 4),
    ('keystone', 8),
    ('magnum', 1),
    ('murano', 1),
    ('neutron', 7),
    ('nova', 12),
    ('swift', 2),
    ('zaqar', 1)
])

TARBALLS_BASE_URL = 'http://tarballs.openstack.org'
VERSIONS = dict()


def fail(msg):
    print(msg)
    sys.exit(-1)


def find_base_dir():
    script_path = os.path.dirname(os.path.realpath(sys.argv[0]))
    return os.path.realpath(os.path.join(script_path, '..'))


def find_config_file(filename):
    global_conf_path = os.path.join('/etc/kolla', filename)
    local_conf_path = os.path.join(find_base_dir(), 'etc', 'kolla', filename)

    if os.access(global_conf_path, os.R_OK):
        return global_conf_path
    elif os.access(local_conf_path, os.R_OK):
        return local_conf_path
    else:
        fail('Failed to find readable config file at {} or {}'.format(
            global_conf_path, local_conf_path))


def retrieve_upstream_versions():
    upstream_versions = dict()
    for project in MAJOR_VERSIONS_MAP:
        winner = None
        series = MAJOR_VERSIONS_MAP[project]
        base = '{}/{}'.format(TARBALLS_BASE_URL, project)
        r = requests.get(base)
        s = bs(r.text, 'html.parser')

        for link in s.find_all('a'):
            version = link.get('href')
            if (version.endswith('.tar.gz') and
                    version.startswith('{}-{}'.format(project, series))):
                split = '{}-|.tar.gz'.format(project)
                candidate = re.split(split, version)[1]
                if not winner or more_recent(candidate, winner):
                    winner = candidate

        if not winner:
            print('Could not find version for {}'.format(project))
            continue

        upstream_versions[project] = winner

    VERSIONS['upstream'] = upstream_versions


def retrieve_local_versions(config):
    local_versions = dict()
    for project in MAJOR_VERSIONS_MAP:
        series = MAJOR_VERSIONS_MAP[project]
        for project_section in [match.group(0) for match in
                                (re.search('^{}(?:-base)?$'.format(project),
                                           section) for section in
                                 config.sections()) if match]:
            archive = config.get(project_section, 'location').split('/')[-1]
            if (archive.endswith('.tar.gz') and
                    archive.startswith('{}-{}'.format(project, series))):
                split = '{}-|.tar.gz'.format(project)
                local_versions[project] = re.split(split, archive)[1]

    VERSIONS['local'] = local_versions


def more_recent(candidate, reference):
    return parse_version(candidate) > parse_version(reference)


def diff_link(project, old_ref, new_ref):
    return "https://github.com/openstack/{}/compare/{}...{}".format(
        project, old_ref, new_ref)


def compare_versions():
    for project in VERSIONS['upstream']:
        if project in VERSIONS['local']:
            upstream_version = VERSIONS['upstream'][project]
            local_version = VERSIONS['local'][project]
            if more_recent(upstream_version, local_version):
                print("{} has newer version {} > {}, see diff at {}".format(
                    project, upstream_version, local_version,
                    diff_link(project, local_version, upstream_version)))


def main():
    config = six.moves.configparser.SafeConfigParser()
    config.read(find_config_file('kolla-build.conf'))

    retrieve_upstream_versions()
    retrieve_local_versions(config)

    compare_versions()

if __name__ == '__main__':
    main()
