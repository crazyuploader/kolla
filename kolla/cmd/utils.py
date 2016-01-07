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


def find_base_dir():
    dir_path = os.path.realpath(os.path.dirname(__file__))
    if dir_path == '/usr/bin':
        base_dir = '/usr/share/kolla'
    elif dir_path == '/usr/local/bin':
        base_dir = '/usr/local/share/kolla'
    else:
        base_dir = os.path.join(dir_path, '../..')
    return base_dir
