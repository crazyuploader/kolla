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
import logging
import os
from pwd import getpwnam
import shutil
import sys


logging.basicConfig()
LOG = logging.getLogger(__name__)
LOG.setLevel(logging.INFO)


def json_key_validation(config_files):
    valid_keys = ['source', 'dest', 'owner', 'perm', 'is_arg']
    for data in config_files:
        key_not_found = ''
        if 'source' not in data:
            key_not_found = 'source '
        if 'dest' not in data:
            key_not_found = key_not_found + 'dest '
        if 'owner' not in data:
            key_not_found = key_not_found + 'owner '
        if 'perm' not in data:
            key_not_found = key_not_found + 'perm '
        if 'is_arg' not in data:
            key_not_found = key_not_found + 'is_arg '
        if key_not_found is not '':
            LOG.error('JSON data "%s" is missing keys "%s"'
                      % (data, key_not_found))
            sys.exit(1)

        for key in data.keys():
            if key not in valid_keys:
                LOG.error('Unexpected JSON key "%s". This value is currently '
                          'not supported.' % key)
                sys.exit(1)


# The command option will be built up and written to '/command_options'
# which will be added to the end of $CMD in start.sh as $ARGS
def write_command_options(args):
    f = open('/command_options', 'w+')
    f.write(args)
    f.close()


def copy_configurations():
    service = os.environ.get("SERVICE")
    args = ''
    template_dir = '/opt/kolla'

    # If JSON file is empty don't move any configs
    LOG.info('Loading config json file "%s%s/config.json'
             % (template_dir, service))
    try:
        with open(os.path.join(template_dir, service, '/config.json')) as conf:
            config = json.load(conf)
    except ValueError:
        LOG.warning('Empty config json file present.  There are no config '
                    'files being moved.')
        write_command_options(args)
        sys.exit(0)

    json_key_validation(config)

    for data in config:
        # Make sure all the proper config dirs are in place
        LOG.info('Checking if parent directories for "%s" exist.'
                 % os.path.dirname(data.get('dest')))

        path = os.path.split(data.get('dest'))
        if os.path.exists(path[0]):
            LOG.info('Config destination "%s" has the proper directories '
                     'in place.' % os.path.dirname(data.get('dest')))
        else:
            os.makedirs(os.path.dirname(data.get('dest')))
            LOG.info('Creating directory "%s" because it was not found.'
                     % os.path.dirname(data.get('dest')))

        # Copy over the config file
        LOG.info('Checking if there is a config file mounted in "%s".'
                 % (data.get('source')))
        if os.path.exists(data.get('source')):
            shutil.copy(data.get('source'), data.get('dest'))
            LOG.info('Config file found. Copying config file "%s" to "%s".'
                     % (data.get('source'), data.get('dest')))

            # Build up start args
            if data.get('is_arg'):
                args = args + " --config-file " + data.get('dest')
        else:
            LOG.warning('Skipping config "%s" because it was not '
                        'mounted at the expected location: "%s".\n %s'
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

    write_command_options(args)


def execute_config_strategy():
    try:
        config_strategy = os.environ.get("KOLLA_CONFIG_STRATEGY")
    except KeyError:
        LOG.error("KOLLA_CONFIG_STRATEGY is not set properly.")
        sys.exit(1)

    if config_strategy == "COPY_ALWAYS":
        copy_configurations()
    elif config_strategy == "COPY_ONCE":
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
