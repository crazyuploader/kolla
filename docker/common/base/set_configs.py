#!/usr/bin/env python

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

import json
import os
import shutil
import sys

CMD = "/usr/bin/neutron-openvswitch-agent"


def main():
    set_configs()
    return 0


def set_configs():

    global CMD

    try:
        config = os.environ.get("KOLLA_CONFIG_STRATEGY")
    except KeyError:
        print("KOLLA_CONFIG_STRATEGY is not set properly")
        sys.exit(1)

    if config == "CONFIG_INTERNAL":
        print("Config internal no longer exists in this project.")
        sys.exit(1)
    elif config == "CONFIG_EXTERNAL_COPY_ALWAYS":
        move_config()
    elif config == "CONFIG_EXTERNAL_COPY_ONCE":
        if os.path.exists('/configured'):
            print("INFO - This container has already been configured;"
                  "Refusing to copy new configs")
            sys.exit(0)
        else:
            os.system('touch /configured')
            move_config()

    else:
        print("KOLLA_CONFIG_STRATEGY is not set properly")
        sys.exit(1)


def move_config():

    global CMD

    with open('/opt/kolla/config.json') as config_file:
        config = json.load(config_file)

    for file in config:
        # TODO(rhallisey): Try out list format for JSON
        data = config[file]
        try:
            os.makedirs(os.path.dirname(data['dest']))
            print('"%s" directory not found, creating it...'
                  % os.path.dirname(data['dest']))
        except OSError:
            print('"%s" found' % os.path.dirname(data['dest']))

        try:
            shutil.copy(data['source'], data['dest'])
            print('COPYING config file "%s" to "%s"'
                  % (data['source'], data['dest']))

            CMD = CMD + " --config-file " + data['dest']
        except IOError:
            print('SKIPPING config "%s".  Since it was not mounted into "%s"'
                  % (data['dest'], data['source']))
        # TODO(rhallisey): need to find replacements here
        uid = shutil._get_uid(data['owner'])
        gid = shutil._get_gid(data['owner'])

        try:
            os.chown(data['dest'], uid, gid)
            os.chmod(data['dest'], int(data['perm']))
        except OSError:
            pass
    os.system('touch /start_cmd')
    f = open('/start_cmd', 'w')
    f.write(CMD)
    f.close()


if __name__ == "__main__":
    sys.exit(main())
