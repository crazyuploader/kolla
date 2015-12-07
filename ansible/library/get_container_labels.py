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
module: get_container_labels
short_description: Various utils for container or image label parsing
description:
     - This module will allow you to retrieve labels of containers or images
options:
  name:
    description:
      - name of container or image tag
    required: True
    type: str
  type:
    description:
      - value be "container" or "image"
    required: True
    type: str
author: Michal Jastrzebski
'''

EXAMPLES = '''
Retrieve label of container foo:

- hosts: container_hosts
  tasks:
    - name: Get container label
      get_container_labels:
        name: "my_cool_container"
        type: "container"
      register:
        my_cool_container_labels
'''

import docker


def docker_client():
    docker_kwargs = docker.utils.kwargs_from_env()
    return docker.Client(version='auto', **docker_kwargs)


def main():
    module = AnsibleModule(
        argument_spec=dict(
            name=dict(required=True, type='str'),
            type=dict(required=True, type='str', choices=[
                "image", "container"
            ]),
        )
    )

    try:
        name = module.params.pop('name')
        dc = docker_client()
        if module.params.pop('type') == "container":
            container = [
                cont for cont in dc.containers() if "/" + name in cont['Names']
            ][0]
            image = container['Image']
        else:
            image = [
                img for img in dc.images() if name in img['RepoTags']
            ][0]['Id']
        labels = dc.inspect_image(image)["ContainerConfig"]["Labels"]
        module.exit_json(labels=labels)
    except IndexError as e:
        module.exit_json(failed=True, msg="Name not found {}".format(name))
    except Exception as e:
        module.exit_json(failed=True, msg=repr(e))


# import module snippets
from ansible.module_utils.basic import *
if __name__ == '__main__':
    main()
