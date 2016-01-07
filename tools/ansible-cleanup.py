#! /usr/bin/env python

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
import os.path
from subprocess import check_call


if __name__ == '__main__':
    PROJECT_ROOT = os.path.join(os.path.dirname(__file__), '..')

    parser = argparse.ArgumentParser(description='Conatiners/imamges cleaner'
                                                 'for multi mode.')
    parser.add_argument('--inventory', type=str,
                        default=os.path.join(PROJECT_ROOT, 'ansible',
                                             'inventory', 'all-in-one'),
                        help='inventory path')
    parser.add_argument('--script', type=str, required=True,
                        help='script path')

    parser.add_argument('--host-pattern', type=str, default='all',
                        help='host pattern')

    args = parser.parse_args()

    cmd = ['ansible',  args.host_pattern, '-i', args.inventory,
           '-m', 'script', '-a', '%s' % args.script, '-b']

    check_call(cmd)
