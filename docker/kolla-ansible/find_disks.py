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
     - This will return a list of all devices with either GPT partition label
       or filesystem label of the name specified.
options:
  dev_type:
    description:
      - Device type to look into, either "partition" or "disk"
    required: True
    choices: [ "partition", "disk" ]
    type: str
  label_name:
    description:
      - Label name of either GPT partition or filesystem
    required: True
    type: str
  match_mode:
    description:
      - Label match mode, either strict or prefix
    default: 'strict'
    required: False
    choices: [ "strict", "prefix" ]
    type: str
  partition_name:
    description:
      - Partition name
        This option is deprecated. Use 'dev_type' and 'label_name'
    required: False
    type: str
author: Sam Yaple
'''

EXAMPLES = '''
- hosts: ceph-osd
  tasks:
    - name: Return all valid formated devices with the name KOLLA_CEPH_OSD
      find_disks:
          dev_type: 'partition' label_name: 'KOLLA_CEPH_OSD'
      register: osds

- hosts: swift-object-server
  tasks:
    - name: Return all valid devices with the name KOLLA_SWIFT
      find_disks:
          dev_type: 'disk' label_name: 'KOLLA_SWIFT'
      register: swift_disks

- hosts: swift-object-server
  tasks:
    - name: Return all valid devices with wildcard name 'swift_d*'
      find_disks:
          dev_type: 'disk' label_name: 'swift_d*'
      register: swift_disks
'''

import json
import pyudev


def main():
    argument_spec = dict(
        dev_type=dict(required=True, choices=['partition', 'disk']),
        label_name=dict(required=True, type='str'),
        match_mode=dict(required=False, choices=['strict', 'prefix'],
                        default='strict'),
        partition_name=dict(required=False, type='str')
    )
    module = AnsibleModule(argument_spec)
    if module.params.get('partition_name'):
        dev_type = 'partition'
        label_name = module.params.get('partition_name')
    else:
        dev_type = module.params.get('dev_type')
        label_name = module.params.get('label_name')

    match_mode = module.params.get('match_mode')

    def is_dev_label_matched(dev, name):
        if dev_type == 'partition':
            dev_label = dev.get('ID_PART_ENTRY_NAME', '')
        else:
            dev_label = dev.get('ID_FS_LABEL', '')

        if match_mode == 'strict':
            return dev_label == name
        elif match_mode == 'prefix':
            return dev_label.startswith(name)
        else:
            return False

    try:
        ret = list()
        ct = pyudev.Context()
        for dev in ct.list_devices(subsystem='block', DEVTYPE=dev_type):
            if is_dev_label_matched(dev, label_name):
                fs_uuid = dev.get('ID_FS_UUID', '')
                fs_label = dev.get('ID_FS_LABEL', '')
                if dev_type == 'partition':
                    device_node = dev.find_parent('block').device_node
                else:
                    device_node = dev.device_node
                ret.append({'device': device_node,
                            'fs_uuid': fs_uuid,
                            'fs_label': fs_label})
        module.exit_json(disks=json.dumps(ret))
    except Exception as e:
        module.exit_json(failed=True, msg=repr(e))

# import module snippets
from ansible.module_utils.basic import *  # noqa
if __name__ == '__main__':
    main()
