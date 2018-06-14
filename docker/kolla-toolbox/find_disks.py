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


def get_id_part_entry_uuid(dev, use_udev):
    if use_udev:
        part_uuid = dev.get('ID_PART_ENTRY_UUID', '')
    else:
        out = subprocess.Popen(['/usr/sbin/blkid', '-o', 'export',  # nosec
                                dev.device_node],
                               stdout=subprocess.PIPE).communicate()
        match = re.search(r'\nPARTUUID=([\w-]+)', out[0])
        if match:
            part_uuid = match.group(1)
        else:
            part_uuid = ''
    return part_uuid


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


def get_ceph_disk_info(ct, dev, name, use_udev, kwargs):
    kwargs['osd_device'] = dev.find_parent('block').device_node
    kwargs['osd_partition'] = dev.device_node
    kwargs['osd_partition_num'] = \
        re.sub(r'.*[^\d]', '', dev.device_node)

    dev_name = get_id_part_entry_name(dev, use_udev)
    if "_BS" in name:
        kwargs['store_type'] = "bluestore"
    elif "_BS" not in name and "_BS" not in dev_name:
        kwargs['store_type'] = "filestore"
    else:
        return

    if kwargs['store_type'] == "bluestore":
        block_name = dev_name + '_B'
        if block_name.endswith("_B_B") or block_name.endswith("_D_B")\
                or block_name.endswith("_W_B"):
            return

        if is_dev_matched_by_name(dev, name, 'strict', use_udev):
            exist_osd_suffix = False
            if int(kwargs['osd_partition_num']) != '1':
                # NOTE(WangWei): If the partition label is KOLLA_CEPH_OSD_BOOT
                # STRAP_BS, then kolla will automatically initialize the
                # entire disk, please make sure the osd_partition_num is 1
                return
            kwargs['use_entire_disk'] = True
            kwargs['bs_blk_partition'] = dev.device_node[:-1] + '2'
            kwargs['bs_blk_device'] = kwargs['osd_device']
            kwargs['bs_blk_partition_num'] = 2
        else:
            exist_osd_suffix = True
            for block in find_disk(ct, block_name, 'strict', use_udev):
                kwargs['bs_blk_partition'] = block.device_node
                kwargs['bs_blk_device'] = \
                    block.find_parent('block').device_node
                kwargs['bs_blk_partition_num'] = \
                    re.sub(r'.*[^\d]', '', block.device_node)
                kwargs['bs_blk_partition_uuid'] = \
                    get_id_part_entry_uuid(block, use_udev)
                break
            if 'bs_blk_partition' not in kwargs:
                # NOTE(WangWei): If the partition label is KOLLA_CEPH_OSD_
                # BOOTSTRAP_BS_xxx and no block partition was found, then
                # kolla will automatically initialize the entire disk, so make
                # sure the osd_partition_num is 1.
                if int(kwargs['osd_partition_num']) != 1:
                    return
                else:
                    kwargs['use_entire_disk'] = True
                    kwargs['bs_blk_partition'] = dev.device_node[:-1] + '2'
                    kwargs['bs_blk_device'] = kwargs['osd_device']
                    kwargs['bs_blk_partition_num'] = 2
            else:
                kwargs['use_entire_disk'] = False
                kwargs['osd_partition_uuid'] = \
                    get_id_part_entry_uuid(dev, use_udev)

        # NOTE(WangWei):If the partition label is KOLLA_CEPH_OSD_BOOTSTRAP_BS
        # , it will assume that the wal and db devices are not used. It only
        # look for wal and db disk information if user use the suffix, for
        # example KOLLA_CEPH_OSD_BOOTSTRAP_BS_FOO1.
        if exist_osd_suffix:
            block_wal_name = get_id_part_entry_name(dev, use_udev) + '_W'
            for block_wal in find_disk(ct, block_wal_name, 'strict', use_udev):
                kwargs['bs_wal_partition'] = block_wal.device_node
                kwargs['bs_wal_device'] = \
                    block_wal.find_parent('block').device_node
                kwargs['bs_wal_partition_num'] = \
                    re.sub(r'.*[^\d]', '', block_wal.device_node)
                kwargs['bs_wal_partition_uuid'] = \
                    get_id_part_entry_uuid(block_wal, use_udev)
                break

            block_db_name = get_id_part_entry_name(dev, use_udev) + '_D'
            for block_db in find_disk(ct, block_db_name, 'strict', use_udev):
                kwargs['bs_db_partition'] = block_db.device_node
                kwargs['bs_db_device'] = \
                    block_db.find_parent('block').device_node
                kwargs['bs_db_partition_num'] = \
                    re.sub(r'.*[^\d]', '', block_db.device_node)
                kwargs['bs_db_partition_uuid'] = \
                    get_id_part_entry_uuid(block_db, use_udev)
                break

    else:
        if is_dev_matched_by_name(dev, name, 'strict', use_udev):
            kwargs['use_entire_disk'] = True
            # NOTE(jeffrey4l): this is only used for bootstrap osd stage and
            # there is no journal partion at all. So it is OK to use
            # device_node directly.
            kwargs['journal_partition'] = dev.device_node[:-1] + '2'
            kwargs['journal_device'] = kwargs['osd_device']
            kwargs['journal_num'] = 2
        else:
            kwargs['use_entire_disk'] = False
            journal_name = get_id_part_entry_name(dev, use_udev) + '_J'
            for journal in find_disk(ct, journal_name, 'strict', use_udev):
                kwargs['journal_partition'] = get_device_link(journal)
                kwargs['journal_device'] = \
                    journal.find_parent('block').device_node
                kwargs['journal_num'] = \
                    re.sub(r'.*[^\d]', '', journal.device_node)
                break
            if 'journal_partition' not in kwargs:
                # NOTE(SamYaple): Journal not found, not returning info
                return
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
