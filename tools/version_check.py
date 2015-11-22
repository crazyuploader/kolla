#!/usr/bin/env python

import re

from bs4 import BeautifulSoup as bs
import requests


MAP = {
    'ceilometer': 5,
    'cinder': 7,
    'designate': 1,
    'glance': 11,
    'gnocchi': 1,
    'heat': 5,
    'horizon': 8,
    'ironic': 4,
    'keystone': 8,
    'magnum': 1,
    'murano': 1,
    'neutron': 7,
    'nova': 12,
    'swift': 2,
    'zaqar': 1
}

tarballs = 'http://tarballs.openstack.org'

for project in sorted(MAP):
    series = MAP[project]
    base = '{}/{}'.format(tarballs, project)
    r = requests.get(base)
    s = bs(r.text, 'html.parser')

    winner = tuple()
    for link in s.find_all('a'):
        version = link.get('href')
        if (version.endswith('.tar.gz') and
            version.startswith('{}-{}'.format(project, series))):
            split = '{}-|.tar.gz'.format(project)
            candidate = tuple(re.split(split, version)[1].split('.'))

            # We favor the shorter tuple here so 1.0.0 will win over 1.0.0.0b1
            if len(candidate) < len(winner):
                winner = candidate
            else:
                winner = max(candidate, winner)

    if winner == tuple():
        print('Could not find version for {}'.format(project))
        continue

    path = '{}/{}-{}.tag.gz'.format(base, project, '.'.join(winner))
    print('Latest {}:\r\t\t\t{}'.format(project, path))
