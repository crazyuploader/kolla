#!/usr/bin/python

#    Copyright 2015 Mirantis, Inc.
#
#    Licensed under the Apache License, Version 2.0 (the "License"); you may
#    not use this file except in compliance with the License. You may obtain
#    a copy of the License at
#
#         http://www.apache.org/licenses/LICENSE-2.0
#
#    Unless required by applicable law or agreed to in writing, software
#    distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
#    WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. See the
#    License for the specific language governing permissions and limitations
#    under the License.

from keystoneclient.v3 import client as ks_client
import os_client_config


def main():
    module = AnsibleModule(
        argument_spec=openstack_full_argument_spec(
            name=dict(required=True, type='str'),
            password=dict(required=True, type='str'),
            domain=dict(required=True, type='str')
        )
    )

    try:
        name = module.params.pop('name')
        password = module.params.pop('password')
        domain = module.params.pop('domain')

        config = os_client_config.OpenStackConfig()
        cloud_config = config.get_one_cloud(**module.params)
        session = cloud_config.get_session()
        ks = ks_client.Client(session=session)

        user = next((u for u in ks.users.list() if u.name == name), None)

        if user is None:
            ks.users.create(name, domain=domain, password=password)
            module.exit_json(changed=True)

        module.exit_json(changed=False)
    except Exception as e:
        module.exit_json(failed=True, changed=True, msg=e)


# import module snippets
from ansible.module_utils.basic import *
from ansible.module_utils.openstack import *


if __name__ == '__main__':
    main()
