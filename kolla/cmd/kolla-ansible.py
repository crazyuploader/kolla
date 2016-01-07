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
import os
import subprocess


try:
    from kolla.common import utils
except ImportError:
    import sys
    KOLLA_ROOT = os.path.abspath(os.path.join(
        os.path.dirname(os.path.realpath(__file__)), '../..'))
    if KOLLA_ROOT not in sys.path:
        sys.path.insert(0, KOLLA_ROOT)
    from kolla.common import utils


BASE_DIR = utils.find_base_dir(__file__)
DEFAULT_PLAYBOOK_PATH = os.path.join(BASE_DIR, 'ansible',
                                     'site.yml')
DEFAULT_INVENTORY_PATH = os.path.join(BASE_DIR, 'ansible',
                                      'inventory', 'all-in-one')


def set_playbook(playbook):
    def set_playbook_decorator(func):
        def inner(args):
            args.playbook = playbook
            return run_playbook(args)
        return inner
    return set_playbook_decorator


def run_playbook(args):
    cmd = ['ansible-playbook', '-i', args.inventory, '-e',
           '@/etc/kolla/globals.yml', '-e', '@/etc/kolla/passwords.yml',
           args.playbook, '-e', 'action={}'.format(args.action)]
    subprocess.check_call(cmd)


@set_playbook(os.path.join(BASE_DIR, 'ansible', 'prechecks.yml'))
def prechecks(args):
    run_playbook(args)


@set_playbook(os.path.join(BASE_DIR, 'ansible', 'post-deploy.yml'))
def post_deploy(args):
    run_playbook(args)


def add_parser(subparsers, action_name):
    deploy_parser = subparsers.add_parser(action_name)
    deploy_parser.set_defaults(action=action_name)

    deploy_parser.add_argument('-p', '--playbook', type=str,
                               default=DEFAULT_PLAYBOOK_PATH,
                               help='playbook')


def main():
    parser = argparse.ArgumentParser(description='kolla-ansible')

    parser.add_argument('-i', '--inventory', type=str,
                        default=DEFAULT_INVENTORY_PATH,
                        help='inventory path')

    subparsers = parser.add_subparsers()

    add_parser(subparsers, 'deploy')
    add_parser(subparsers, 'pull')
    add_parser(subparsers, 'upgrade')
    add_parser(subparsers, 'prechecks')
    add_parser(subparsers, 'post-deploy')

    action_map = {
        'deploy': run_playbook,
        'pull': run_playbook,
        'upgrade': run_playbook,
        'prechecks': prechecks,
        'post-deploy': post_deploy,
    }

    args = parser.parse_args()

    action_map[args.action](args)


if __name__ == '__main__':
    main()
