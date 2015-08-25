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
import logging
import os
from pwd import getpwnam
import shutil
import sys


logging.basicConfig()
LOG = logging.getLogger(__name__)
LOG.setLevel(logging.INFO)


def arg_parser():
    parser = argparse.ArgumentParser(description='Map configs to their'
                                     'proper location.')
    # TODO(rhallisey): If config.json is copied to /opt/kolla/
    # then this won't be needed.
    parser.add_argument('--service',
                        help='OpenStack service to configure.',
                        type=str)

    return vars(parser.parse_args())


def write_command_options(cmd):
    f = open('/command_options', 'w+')
    f.write(cmd)
    f.close()


def copy_configurations():
    args = arg_parser()
    service = args['service']
    cmd = ''

    # If JSON file is empty don't move any configs
    LOG.info('Loading config json file "/opt/kolla/%s/config.json'
             % service)
    try:
        with open('/opt/kolla/' + service + '/config.json') as config_file:
            config = json.load(config_file)
    except ValueError:
        LOG.warning('Empty config json file present.  There are no config '
              'files being moved.')
        write_command_options(cmd)
        sys.exit(0)

    for data in config:
        # Make sure all the proper config dirs are in place
        LOG.info('Checking if parent directories for "%s" exist.'
              % os.path.dirname(data.get('dest')))
        try:
            os.makedirs(os.path.dirname(data.get('dest')))
            LOG.info('Creating directory "%s" because it was not found.'
                  % os.path.dirname(data.get('dest')))
        except OSError:
            LOG.info('Config destination "%s" has the proper '
                  'directories in place.' % os.path.dirname(data.get('dest')))

        # Copy over the config file
        LOG.info('Checking if there is a config file mounted in "%s".'
              % (data.get('source')))
        try:
            shutil.copy(data.get('source'), data.get('dest'))
            LOG.info('Config file found. Copying config file "%s" to "%s".'
                  % (data.get('source'), data.get('dest')))

            # Build up start cmd
            if data.get('is_arg'):
                cmd = cmd + " --config-file " + data.get('dest')
        except IOError:
            LOG.warning('Skipping config "%s" because it was not '
                  'mounted at the expected location: "%s".'
                  % (data.get('dest', data.get('source'))))

        # Check for user and group id in the environment
        try:
            uid = getpwnam(data.get('owner')).pw_uid
        except KeyError:
            LOG.error('The user "%s" doesn\'t exist'
                  % data.get('owner'))
            sys.exit(1)
        try:
            gid = getpwnam(data.get('owner')).pw_gid
        except KeyError:
            LOG.error('The group "%s" doesn\'t exist'
                  % data.get('owner'))
            sys.exit(1)

        # Give config file proper perms
        try:
            os.chown(data.get('dest'), uid, gid)
        except OSError as e:
            LOG.error("Couldn't chown file %s because of"
                  "os error %s." % (data.get('dest'), e))
            sys.exit(1)
        try:
            os.chmod(data.get('dest'), int(data.get('perm')))
        except OSError as e:
            LOG.error("Couldn't chown file %s because of"
                  "os error %s." % (data.get('dest'), e))
            sys.exit(1)

    write_command_options(cmd)


def execute_config_strategy():
    try:
        config_strategy = os.environ.get("KOLLA_CONFIG_STRATEGY")
    except KeyError:
        LOG.error("KOLLA_CONFIG_STRATEGY is not set properly.")
        sys.exit(1)

    # TODO(rhalisey): pull out CONFIG_INTERNAL and change
    # CONFIG_EXTERNAL vars
    if config_strategy == "CONFIG_INTERNAL":
        LOG.error("Config internal no longer exists in Kolla.")
        sys.exit(1)
    elif config_strategy == "CONFIG_EXTERNAL_COPY_ALWAYS":
        copy_configurations()
    elif config_strategy == "CONFIG_EXTERNAL_COPY_ONCE":
        if os.path.exists('/configured'):
            LOG.info("This container has already been configured; "
                  "Refusing to copy new configs.")
            sys.exit(0)
        else:
            copy_configurations()
            f = open('/configured', 'w+')
            f.close()

    else:
        LOG.error("KOLLA_CONFIG_STRATEGY is not set properly.")
        sys.exit(1)


def main():
    execute_config_strategy()
    return 0


if __name__ == "__main__":
    sys.exit(main())
