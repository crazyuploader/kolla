#!/usr/bin/python

# This file is a barebones file needed to file a gap until Ansible 2.0. No error
# checking, no deletions, no updates. Idempotent creation only.

import shade

def main():
    module = AnsibleModule(
        argument_spec = openstack_full_argument_spec(
            project = dict(required=True, type='str')
            role = dict(required=True, type='str'),
            user = dict(required=True, type='str'),
        )
    )

    try:
        project_name = module.params.pop('project')
        role_name = module.params.pop('role')
        user_name = module.params.pop('user')

        changed = False

        cloud = shade.operator_cloud(**module.params)

        project = cloud.get_project(name=project_name)
        role = cloud.get_role(name=role_name)
        user = cloud.get_user(name=user_name)

        if project is None:
            changed = True
            cloud.create_project(name=project_name)

        if role is None:
            changed = True
            cloud.create_role(name=role_name)

        if user is None:
            changed = True
            cloud.create_user(name=user_name, password=password, project=project_name)
            cloud.grant_role(role_name_or_id=role_name, user_name_or_id=user_name, project_name_or_id=project_name)

        module.exit_json(changed=changed)
    except Exception as e:
        module.exit_json(failed=True, changed=True, msg=e)

# import module snippets
from ansible.module_utils.basic import *
from ansible.module_utils.openstack import *
if __name__ == '__main__':
    main()
