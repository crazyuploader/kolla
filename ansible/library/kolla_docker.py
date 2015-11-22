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
module: kolla_docker
short_description: Module for controling Docker
description:
     - A module targeting at controling Docker as used by Kolla.
options:
  example:
    description:
      - example
    required: True
    type: bool
author: Sam Yaple
'''

EXAMPLES = '''
- hosts: kolla_docker
  tasks:
    - name: Start container
      kolla_docker:
          example: False
'''

import os
import sys

import docker


class DockerWorker():

    def __init__(self, module):
        self.module = module
        self.params = self.module.params
        self.changed = False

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

    def check_image(self):
        find_image = ':'.join(self.parse_image())
        for image in self.dc.images():
            for image_name in image['RepoTags']:
                if image_name == find_image:
                    return image

        return None

    def check_volume(self):
        for vol in self.dc.volumes()['Volumes']:
            if vol['Name'] == self.params.get('name'):
                return vol

        return None

    def check_container(self):
        find_name = '/{}'.format(self.params.get('name'))
        for cont in self.dc.containers(all=True):
            for name in cont['Names']:
                if name == find_name:
                    return cont

        return None

    def check_container_differs(self):
        container = self.check_container()
        if not container:
            return True

        return False

    def parse_image(self):
        full_image = self.params.get('image')

        if '/' in full_image:
            registry, image = full_image.split('/', 1)
        else:
            image = full_image

        if ':' not in image:
            return image, 'latest'
        else:
            return full_image.rsplit(':', 1)

    def build_host_config(self):
        options = {
            'privileged': self.params.get('privileged'),
            'pid_mode': self.params.get('pid_mode'),
            'network_mode': 'host',
        }

        if self.params.get('restart_policy'):
            options['restart_policy'] = {
                'Name': self.params.get('restart_policy'),
                'MaximumRetryCount': self.params.get('restart_retries')
            }

        return self.dc.create_host_config(**options)

    def pull_image(self):
        #self.dc.login(
        #    username=self.params.get('username'),
        #    password=self.params.get('password'),
        #    registry=self.params.get('registry'),
        #    email=self.params.get('email')
        #)
        image, tag = self.parse_image()

        status = [json.loads(line.strip()) for line in self.dc.pull(
                    repository=image, tag=tag, stream=True)]

        if "Downloaded newer image for" in status[-1].get('status'):
            self.changed = True
        elif "Image is up to date for" in status[-1].get('status'):
            # No new layer was pulled, no change
            pass
        else:
            self.module.fail_json(msg="Invalid status returned from pull",
                                  changed=True,
                                  failed=True)

    def remove_container(self):
        if self.check_container():
            self.changed = True
            self.dc.remove_container(container=self.params.get('name'),
                                     force=True)

    def start_container(self):
        # Early exit for no change
        if self.check_container() and not self.check_container_differs():
            return
        else:
            self.remove_container()

        if not self.check_image():
            self.pull_image()

        self.changed = True

        host_config = self.build_host_config()
        self.dc.create_container(image=self.params.get('image'),
                                 name=self.params.get('name'),
                                 host_config=host_config)
        self.dc.start(container=self.params.get('name'))

    def create_volume(self):
       if not self.check_volume():
           self.changed = True
           self.dc.create_volume(name=self.params.get('name'), driver='local')

    def remove_volume(self):
       if self.check_volume():
           self.changed = True
           self.dc.remove_volume(name=self.params.get('name'))

def generate_module():
    argument_spec = dict(
        common=dict(required=False, type='dict', default=dict()),
        action=dict(requried=True, type='str', choices=['start_container',
                                                        'create_volume',
                                                        'pull_image',
                                                        'remove_container',
                                                        'remove_volume',
                                                        'start_container']),
        api_version=dict(required=False, type='str', default='auto'),
        name=dict(required=True, type='str'),
        image=dict(required=True, type='str'),
        privileged=dict(required=False, type='bool', default=False),
        tls_verify=dict(required=False, type='bool', default=False),
        tls_cert=dict(required=False, type='str'),
        tls_key=dict(required=False, type='str'),
        tls_cacert=dict(required=False, type='str'),
    )
    required_together=[
        ['tls_cert', 'tls_key']
    ]
    return AnsibleModule(
        argument_spec=argument_spec,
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
        getattr(dw, module.params.get('action'))()
        module.exit_json(changed=dw.changed)
    except Exception as e:
        module.exit_json(failed=True, changed=True, msg=repr(e))

# import module snippets
from ansible.module_utils.basic import *  # noqa
if __name__ == '__main__':
    main()
