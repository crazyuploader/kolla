#!/usr/bin/env python

# Copyright 2015 Paul Bourke
#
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

"""
This script is a simple wrapper used to create and rebalance Swift ring files.

It takes a single argument which should be an environment variable containing
info about the ring in JSON format.

Example of a ring conf:
  {
    "ring_config": {
      "name": "/etc/swift/account.builder",
      "part_power": 10,
      "replicas": 3,
      "min_part_hours": 1
    },
    "hosts": [
      {
        "ip": "192.168.0.2:6002",
        "device": "sdb1",
        "weight": "1"
      },
      ...
    ]
  }
"""

import json
import os
import subprocess
import sys


def run_cmd(cmd):
    print(' '.join(cmd))
    subprocess.call(cmd)

if len(sys.argv) < 2:
    print('Usage: {} RING_JSON_ENV_VAR'.format(sys.argv[0]))
    sys.exit(1)

ring_json = os.environ.get(sys.argv[1])
if not ring_json:
    print('ERROR: {} is empty'.format(sys.argv[1]))
    sys.exit(1)

ring_conf = json.loads(ring_json)

run_cmd(['/usr/bin/swift-ring-builder',
         ring_conf['ring_config']['name'],
         'create',
         str(ring_conf['ring_config']['part_power']),
         str(ring_conf['ring_config']['replicas']),
         str(ring_conf['ring_config']['min_part_hours'])])

for count, host in enumerate(ring_conf['hosts']):
    run_cmd(['/usr/bin/swift-ring-builder',
             ring_conf['ring_config']['name'],
             'add',
             'z{}-{}/{}'.format(count, host['ip'], host['device']),
             str(host['weight'])])

run_cmd(['/usr/bin/swift-ring-builder',
         ring_conf['ring_config']['name'],
         'rebalance'])
