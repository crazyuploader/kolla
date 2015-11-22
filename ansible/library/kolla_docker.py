#!/usr/bin/python

# Copyright 2015 Sam Yaple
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

# This module has been relicensed from the source below:
# https://github.com/SamYaple/yaodu/blob/master/ansible/library/ceph_osd_list

DOCUMENTATION = '''
---
module: find_disks
short_description: Return list of devices containing a specfied label
description:
     - This will return a list of all devices with a GPT partition label with
       the name specified.
options:
  partition_name:
    description:
      - Partition name
    required: True
    type: bool
author: Sam Yaple
'''

EXAMPLES = '''
- hosts: ceph-osd
  tasks:
    - name: Return all valid formated devices with the name KOLLA_CEPH_OSD
      ceph_osd_list:
          partition_name: 'KOLLA_CEPH_OSD'
      register: osds
'''

import os
import sys

import docker


#for c in dc.containers(all=True, trunc=False):
#    inspect = dc.inspect_container(c['Id'])
#    pprint(inspect)
#    break

class DockerWorker():

    def __init__(self, module):
        self.module = module
        self.params = self.module.params

        # TLS not fully implemented
        #tls_config = self.generate_tls()

        version = self.params.get('api_version')

        self.dc = docker.Client(version=version)

    def generate_tls(self):
        tls = {'verify': self.params.get('tls_verify')}
        tls_cert = self.params.get('tls_cert'),
        tls_key = self.params.get('tls_key'),
        tls_cacert = self.params.get('tls_cacert')

        if tls['verify']:
            if tlscert:
                self.check_file(tls['tls_cert'])
                self.check_file(tls['tls_key'])
                tls['client_cert'] = (tls_cert, tls_key)
            if tlscacert:
                self.check_file(tls['tls_cacert'])
                tls['verify'] = tls_cacert

        return docker.tls.TLSConfig(**tls)

    def check_file(self, path):
        if not os.path.isfile(path):
            self.module.exit_json(
                failed=True,
                msg='There is no file at "{}"'.format(path)
            )
        if not os.access(path, os.R_OK):
            self.module.exit_json(
                failed=True,
                msg='Permission denied for file at "{}"'.format(path)
            )

def generate_module():
    arguement_spec = dict(
        common = dict(required=False, type='dict'),
        api_version = dict(required=False, type='str', default='auto'),
        tls_verify = dict(required=False, type='bool', default=False),
        tls_cert = dict(required=False, type='str'),
        tls_key = dict(required=False, type='str'),
        tls_cacert = dict(required=False, type='str'),
    )
    required_together=[
        ['tls_cert', 'tls_key']
    ]
    return AnsibleModule(
        arguement_spec,
        required_together=required_together
    )

def generate_nested_module():
    module = generate_module()
    # We update the module params to unnest the common dict
    module.params.update(module.params.get('common'))
    # Remove the now-unnested common dict
    del module.params['common']

    # Override ARGS to ensure new args are used
    global MODULE_ARGS
    global MODULE_COMPLEX_ARGS
    MODULE_ARGS = ''
    MODULE_COMPLEX_ARGS = json.dumps(module.params)

    # Reprocess the args now that the common dict has been unnested
    return generate_module()

def main():
    module = generate_nested_module()

    try:
        dw = DockerWorker(module)
        containers = dw.dc.containers()
        module.exit_json(containers=containers)
    except Exception as e:
        module.exit_json(failed=True, msg=repr(e))

# import module snippets
from ansible.module_utils.basic import *
if __name__ == '__main__':
    main()
