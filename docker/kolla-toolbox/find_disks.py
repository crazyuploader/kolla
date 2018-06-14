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
short_description: Return list of devices containing a specfied name or label
description:
     - This will return a list of all devices with either GPT partition name
       or filesystem label of the name specified.
options:
  match_mode:
    description:
      - Label match mode, either strict or prefix
    default: 'strict'
    required: False
    choices: [ "strict", "prefix" ]
    type: str
  name:
    description:
      - Partition name or filesystem label
    required: True
    type: str
    aliases: [ 'partition_name' ]
  use_udev:
    description:
      - When True, use Linux udev to read disk info such as partition labels,
        uuid, etc.  Some older host operating systems have issues using udev to
        get the info this module needs. Set to False to fall back to more low
        level commands such as blkid to retrieve this information. Most users
        should not need to change this.
    default: True
    required: False
    type: bool
author: Sam Yaple
'''

EXAMPLES = '''
- hosts: ceph-osd
  tasks:
    - name: Return all valid formated devices with the name KOLLA_CEPH_OSD
      find_disks:
          name: 'KOLLA_CEPH_OSD'
      register: osds

- hosts: swift-object-server
  tasks:
    - name: Return all valid devices with the name KOLLA_SWIFT
      find_disks:
          name: 'KOLLA_SWIFT'
      register: swift_disks

- hosts: swift-object-server
  tasks:
    - name: Return all valid devices with wildcard name 'swift_d*'
      find_disks:
          name: 'swift_d' match_mode: 'prefix'
      register: swift_disks
'''

import json
import pyudev
import re
import subprocess  # nosec


PREFERRED_DEVICE_LINK_ORDER = [
    '/dev/disk/by-uuid',
    '/dev/disk/by-partuuid',
    '/dev/disk/by-parttypeuuid',
    '/dev/disk/by-label',
    '/dev/disk/by-partlabel'
]


def get_id_part_entry_name(dev, use_udev):
    if use_udev:
        dev_name = dev.get('ID_PART_ENTRY_NAME', '')
    else:
        part = re.sub(r'.*[^\d]', '', dev.device_node)
        parent = dev.find_parent('block').device_node
        # NOTE(Mech422): Need to use -i as -p truncates the partition name
        out = subprocess.Popen(['/usr/sbin/sgdisk', '-i', part,  # nosec
                                parent],
                               stdout=subprocess.PIPE).communicate()
        match = re.search(r'Partition name: \'(\w+)\'', out[0])
        if match:
            dev_name = match.group(1)
        else:
            dev_name = ''
    return dev_name


def get_id_fs_uuid(dev, use_udev):
    if use_udev:
        id_fs_uuid = dev.get('ID_FS_UUID', '')
    else:
        out = subprocess.Popen(['/usr/sbin/blkid', '-o', 'export',  # nosec
                                dev.device_node],
                               stdout=subprocess.PIPE).communicate()
        match = re.search(r'\nUUID=([\w-]+)', out[0])
        if match:
            id_fs_uuid = match.group(1)
        else:
            id_fs_uuid = ''
    return id_fs_uuid


def is_dev_matched_by_name(dev, name, mode, use_udev):
    if dev.get('DEVTYPE', '') == 'partition':
        dev_name = get_id_part_entry_name(dev, use_udev)
    else:
        dev_name = dev.get('ID_FS_LABEL', '')

    if mode == 'strict':
        return dev_name == name
    elif mode == 'prefix':
        return dev_name.startswith(name)
    else:
        return False


def find_disk(ct, name, match_mode, use_udev):
    for dev in ct.list_devices(subsystem='block'):
        if is_dev_matched_by_name(dev, name, match_mode, use_udev):
            yield dev


def get_device_link(dev):
    for preferred_link in PREFERRED_DEVICE_LINK_ORDER:
        for link in dev.device_links:
            if link.startswith(preferred_link):
                return link
    return dev.device_node


def get_dev_by_partition(ct, name, use_udev, partition):
    for dev in find_disk(ct, name, 'prefix', use_udev):
        if dev.device_node == partition:
            return dev


def get_ceph_partition(ct, use_udev, part_prefix, part_name='',
                       use_entire=False, osd_dev=None):
    part_info = dict()
    part_dev = None
    if part_prefix == 'osd':
        part_dev = osd_dev
    elif part_prefix == 'bs_blk' and use_entire:
        part_dev = osd_dev
    elif part_prefix == 'journal' and use_entire:
        part_dev = osd_dev
    else:
        for ceph_dev in find_disk(ct, part_name, 'strict', use_udev):
            part_dev = ceph_dev
            break

    if not part_dev:
        return part_info

    if use_entire:
        part_info[part_prefix + '_partition'] = part_dev.device_node[:-1] + '2'
        part_info[part_prefix + '_device'] = \
            part_dev.find_parent('block').device_node
        part_info[part_prefix + '_partition_num'] = 2
    else:
        if part_prefix == 'journal':
            part_info[part_prefix + '_partition'] = get_device_link(part_dev)
        else:
            part_info[part_prefix + '_partition'] = part_dev.device_node
        part_info[part_prefix + '_device'] = \
            part_dev.find_parent('block').device_node
        part_info[part_prefix + '_partition_num'] = \
            re.sub(r'.*[^\d]', '', part_dev.device_node)
    return part_info


def is_ceph_osd_partition(part_name, store_type):
    if store_type == 'bluestore':
        if part_name.endswith("_B") or part_name.endswith("_W") \
                or part_name.endswith("_D"):
            return False
    elif store_type == 'filestore' and part_name.endswith("_J"):
        return False
    return True


def is_bs_osd_use_entire(ct, osd_dev, name, use_udev, osd_name):
    if is_dev_matched_by_name(osd_dev, name, 'strict', use_udev):
        return True

    block_name = osd_name + '_B'
    for block in find_disk(ct, block_name, 'strict', use_udev):
        if block:
            return False
    return True


def is_bs_partition_valid(ct, name, use_udev, part_prefix, part_info):
    if not part_info:
        return False

    if int(part_info[part_prefix + '_partition_num']) == 1:
        return True

    # Check the first partition is osd and whether the entire disk is used
    first_part = part_info[part_prefix + '_partition'][:-1] + '1'
    first_dev = get_dev_by_partition(ct, name, use_udev, first_part)
    if not first_dev:
        return True

    first_name = get_id_part_entry_name(first_dev, use_udev)
    if is_ceph_osd_partition(first_name, 'bluestore') and \
            is_bs_osd_use_entire(ct, first_dev, name, use_udev, first_name):
        return False
    return True


def get_ceph_bluestore_info(ct, osd_dev, name, use_udev, kwargs, osd_name):
    block_prefix = 'bs_blk'
    block_name = osd_name + '_B'
    if is_bs_osd_use_entire(ct, osd_dev, name, use_udev, osd_name):
        # NOTE(WangWei): If partition label is 'KOLLA_CEPH_OSD_BOOTSTRAP_BS',
        # or 'KOLLA_CEPH_OSD_BOOTSTRAP_BS_xxx' and no block partition was
        # found, then kolla will automatically initialize the entire disk,
        # please make sure the osd_partition_num is 1.
        if int(kwargs['osd_partition_num']) != 1:
            return
        block_info = get_ceph_partition(ct, use_udev, block_prefix,
                                        use_entire=True, osd_dev=osd_dev)
        kwargs.update(block_info)
        kwargs['use_entire_disk'] = True
    else:
        block_info = get_ceph_partition(ct, use_udev, block_prefix,
                                        block_name)
        # NOTE(WangWei): If there is another osd on the disk where block is
        # located, and the "use_entire_disk" of osd is true, then the block
        # information is invalid.
        if not is_bs_partition_valid(ct, name, use_udev, block_prefix,
                                     block_info):
            return
        kwargs.update(block_info)
        kwargs['use_entire_disk'] = False

    if is_dev_matched_by_name(osd_dev, name, 'strict', use_udev):
        exist_osd_suffix = False
    else:
        exist_osd_suffix = True

    # NOTE(WangWei):It only look for wal and db disk information when user
    # use the suffix, for example, 'KOLLA_CEPH_OSD_BOOTSTRAP_BS_FOO1'.
    if exist_osd_suffix:
        wal_prefix = 'bs_wal'
        wal_name = osd_name + '_W'
        wal_info = get_ceph_partition(ct, use_udev, wal_prefix, wal_name)
        if is_bs_partition_valid(ct, name, use_udev, wal_prefix, wal_info):
            kwargs.update(wal_info)

        db_prefix = 'bs_db'
        db_name = osd_name + '_D'
        db_info = get_ceph_partition(ct, use_udev, db_prefix, db_name)
        if is_bs_partition_valid(ct, name, use_udev, db_prefix, db_info):
            kwargs.update(db_info)
    return True


def get_ceph_disk_info(ct, dev, name, use_udev, kwargs):
    osd_name = get_id_part_entry_name(dev, use_udev)
    if '_BS' in name:
        kwargs['store_type'] = 'bluestore'
    elif '_BS' not in name and '_BS' not in osd_name:
        kwargs['store_type'] = 'filestore'
    else:
        return

    if not is_ceph_osd_partition(osd_name, kwargs['store_type']):
        return

    osd_prefix = 'osd'
    osd_info = get_ceph_partition(ct, use_udev, osd_prefix, osd_dev=dev)
    kwargs.update(osd_info)

    if kwargs['store_type'] == 'bluestore':
        if not get_ceph_bluestore_info(ct, dev, name, use_udev, kwargs,
                                       osd_name):
            return
    else:
        journal_prefix = 'journal'
        journal_name = osd_name + '_J'
        if is_dev_matched_by_name(dev, name, 'strict', use_udev):
            # NOTE(jeffrey4l): this is only used for bootstrap osd stage and
            # there is no journal partion at all. So it is OK to use
            # device_node directly.
            kwargs['use_entire_disk'] = True
            journal_info = get_ceph_partition(ct, use_udev, journal_prefix,
                                              use_entire=True, osd_dev=dev)
            kwargs.update(journal_info)
        else:
            kwargs['use_entire_disk'] = False
            journal_info = get_ceph_partition(ct, use_udev, journal_prefix,
                                              journal_name)
            if not journal_info:
                # NOTE(SamYaple): Journal not found, not returning info
                return
            kwargs.update(journal_info)
    return True


def extract_disk_info(ct, dev, name, use_udev):
    if not dev:
        return
    kwargs = dict()
    kwargs['fs_uuid'] = get_id_fs_uuid(dev, use_udev)
    kwargs['fs_label'] = dev.get('ID_FS_LABEL', '')
    if dev.get('DEVTYPE', '') == 'partition':
        if "CEPH" in name:
            if not get_ceph_disk_info(ct, dev, name, use_udev, kwargs):
                return
        else:
            kwargs['device'] = dev.find_parent('block').device_node
            kwargs['partition'] = dev.device_node
            kwargs['partition_num'] = \
                re.sub(r'.*[^\d]', '', dev.device_node)
    else:
        kwargs['device'] = dev.device_node
    yield kwargs


def main():
    argument_spec = dict(
        match_mode=dict(required=False, choices=['strict', 'prefix'],
                        default='strict'),
        name=dict(aliases=['partition_name'], required=True, type='str'),
        use_udev=dict(required=False, default=True, type='bool')
    )
    module = AnsibleModule(argument_spec)
    match_mode = module.params.get('match_mode')
    name = module.params.get('name')
    use_udev = module.params.get('use_udev')

    try:
        ret = list()
        ct = pyudev.Context()
        for dev in find_disk(ct, name, match_mode, use_udev):
            for info in extract_disk_info(ct, dev, name, use_udev):
                if info:
                    ret.append(info)

        module.exit_json(disks=json.dumps(ret))
    except Exception as e:
        module.exit_json(failed=True, msg=repr(e))

# import module snippets
from ansible.module_utils.basic import *  # noqa
if __name__ == '__main__':
    main()
