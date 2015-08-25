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

import argparse
import json
import os
from pwd import getpwnam
import shutil
import sys


def argParser():
    parser = argparse.ArgumentParser(description='Map configs to their'
                                     'proper location.')
    # TODO(rhallisey): If config.json is copyied to /opt/kolla/
    # then this won't be needed.
    parser.add_argument('--service',
                        help='OpenStack service to configure.',
                        type=str)
    parser.add_argument('--cmd',
                        help='Command to run the desired OpenStack service.',
                        type=str,
                        default=None)

    return vars(parser.parse_args())


def copy_configurations():
    args = argParser()
    service = args['service']
    cmd = args['cmd']

    with open('/opt/kolla/' + service + '/config.json') as config_file:
        config = json.load(config_file)

    for data in config:
        # Make sure all the proper config dirs are in place
        try:
            os.makedirs(os.path.dirname(data['dest']))
            print('INFO: Creating directory "%s" because it was not found.'
                  % os.path.dirname(data['dest']))
        except OSError:
            print('INFO: Config destination "%s" has the proper '
                  'directories in place.' % os.path.dirname(data['dest']))

        # Copy over the config file
        try:
            shutil.copy(data['source'], data['dest'])
            print('INFO: Copying config file "%s" to "%s".'
                  % (data['source'], data['dest']))

            if cmd is not None:
                cmd = cmd + " --config-file " + data['dest']
        except IOError:
            print('WARNING: Skipping config "%s" '
                  'because it was not mounted at "%s".'
                  % (data['dest'], data['source']))

        # Check for user and group id in the environment
        try:
            uid = getpwnam(data['owner']).pw_uid
        except KeyError:
            print('ERROR: The user "%s" doesn\'t exist'
                  % data['owner'])
        try:
            gid = getpwnam(data['owner']).pw_gid
        except KeyError:
            print('ERROR: The group "%s" doesn\'t exist'
                  % data['owner'])

        # Give config file proper perms
        try:
            os.chown(data['dest'], uid, gid)
        except OSError:
            print("ERROR: Couldn't chown file %s because of"
                  "os error %s." % data['dest'])
            sys.exit(1)
        try:
            os.chmod(data['dest'], int(data['perm']))
        except OSError as e:
            print("ERROR: Couldn't chown file %s because of"
                  "os error %s." % (data['dest'], e))
            sys.exit(1)

    f = open('/start_cmd', 'w+')
    if cmd is not None:
        f.write(cmd)
    f.close()


def execute_config_strategy():
    try:
        config = os.environ.get("KOLLA_CONFIG_STRATEGY")
    except KeyError:
        print("ERROR: KOLLA_CONFIG_STRATEGY is not set properly.")
        sys.exit(1)

    if config == "CONFIG_INTERNAL":
        print("ERROR: Config internal no longer exists in Kolla.")
        sys.exit(1)
    elif config == "CONFIG_EXTERNAL_COPY_ALWAYS":
        copy_configurations()
    elif config == "CONFIG_EXTERNAL_COPY_ONCE":
        if os.path.exists('/configured'):
            print("INFO: This container has already been configured; "
                  "Refusing to copy new configs.")
            sys.exit(0)
        else:
            f = open('/configured', 'w+')
            f.close()
        copy_configurations()

    else:
        print("ERROR: KOLLA_CONFIG_STRATEGY is not set properly.")
        sys.exit(1)


def main():
    execute_config_strategy()
    return 0


if __name__ == "__main__":
    sys.exit(main())
