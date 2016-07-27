#!/usr/bin/python

# Copyright 2016 Mathias Ewald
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

# This file is a barebones file needed to file a gap until Ansible 2.0. No
# error checking, no deletions, no updates. Idempotent creation only.

# If you look closely, you will see we arent _really_ using the shade module
# we just use it to slightly abstract the authentication model. As patches land
# in upstream shade we will be able to use more of the shade module. Until then
# if we want to be 'stable' we really need to be using it as a passthrough

import json
import requests


def main():
    module = AnsibleModule(
        argument_spec=dict(
            influxdb_host=dict(required=True),
        )
    )
  
    host = module.params['influxdb_host']
  
    json_doc = {
        "name":      "influxdb",
        "type":      "influxdb",
        "url":       "http://" + host + ":8086",
        "access":    "proxy",
        "isDefault": True,
        "database":  "telegraf",
        "user":      "n/a",
        "password":  "n/a"
    }
  
    url = "http://admin:admin@" + host + ":3000/api/datasources"
    data = json.dumps(json_doc)
  
    headers = {'Content-Type': 'application/json'}
    response = requests.post(url, data=data, headers=headers)
    body = json.loads(response.text)
  
    module.exit_json(
        changed=(response.status_code == 200),
        message=body['message']
    )

from ansible.module_utils.basic import *  # noqa
if __name__ == '__main__':
    main()

