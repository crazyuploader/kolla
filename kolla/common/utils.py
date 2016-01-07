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


import os.path
import sys


def find_base_dir(executable_path):
    dir_path = os.path.realpath(os.path.dirname(executable_path))
    if dir_path == os.path.join(sys.prefix, 'bin'):
        base_dir = os.path.join(sys.prefix, 'share', 'kolla')
    elif dir_path.endswith('tools'):
        base_dir = os.path.join(dir_path, '..')
    else:
        base_dir = os.path.join(dir_path, '..', '..')
    return base_dir
