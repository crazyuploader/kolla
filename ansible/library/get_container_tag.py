#!/usr/bin/python

# Copyright 2015 Intel corporation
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

DOCUMENTATION = '''
---
module: get_container_tag
short_description: Various utils for container tag parsing
description:
     - This module will allow you to retrieve or compare tags of containers
options:
  name:
    description:
      - name of container
    required: True
    type: str
author: Michal Jastrzebski
'''

EXAMPLES = '''
Retrieve tag of container foo:

- hosts: container_hosts
  tasks:
    - name: Get container tag
      get_container_tag:
        name: "my_cool_container"
      register:
        my_cool_container_tag
'''

import docker


def docker_client():
    docker_kwargs = docker.utils.kwargs_from_env()
    return docker.Client(version='auto', **docker_kwargs)


def main():
    module = AnsibleModule(
        argument_spec=dict(
            name=dict(required=True, type='str'),
        )
    )

    try:
        name = module.params.pop('name')
        dc = docker_client()
        container = [
            cont for cont in dc.containers() if "/" + name in cont['Names']
        ][0]
        tag = container['Image'].split(':')[1]
        module.exit_json(tag=tag)
    except Exception as e:
        module.exit_json(failed=True, msg=repr(e))


# import module snippets
from ansible.module_utils.basic import *
if __name__ == '__main__':
    main()
