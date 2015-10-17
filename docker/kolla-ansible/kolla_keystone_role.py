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
            domain=dict(required=False, type='str'),
            project=dict(required=False, type='str'),
            user=dict(required=True, type='str')
        )
    )

    try:
        name = module.params.pop('name')
        domain = module.params.pop('domain')
        project = module.params.pop('project')
        user = module.params.pop('user')

        assert (domain and not project) or (not domain and project)

        config = os_client_config.OpenStackConfig()
        cloud_config = config.get_one_cloud(**module.params)
        session = cloud_config.get_session()
        ks = ks_client.Client(session=session)

        role = next((r for r in ks.roles.list() if r.name == name), None)

        if role is None:
            role = ks.roles.create(name)

        if domain:
            ks.roles.grant(role, user=user, domain=domain)
        else:
            ks.roles.grant(role, user=user, project=project)

        module.exit_json(changed=True)
    except Exception as e:
        module.exit_json(failed=True, changed=True, msg=e)


# import module snippets
from ansible.module_utils.basic import *
from ansible.module_utils.openstack import *


if __name__ == '__main__':
    main()
