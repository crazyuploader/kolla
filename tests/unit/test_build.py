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

from os import path
from oslotest import base

import mock
import StringIO
import tempfile

import sys
sys.path.append(path.abspath(path.join(path.dirname(__file__), '../../tools')))
from kolla.cmd import build


class TestBuild(base.BaseTestCase):

    def test_can_detect_old_config(self):
        with tempfile.NamedTemporaryFile() as temp_conf:
            with mock.patch('kolla.cmd.build.find_config_file',
                            return_value=temp_conf.name):
                temp_conf.write('[kolla-build] foo=bar')
                temp_conf.flush()
                self.assertTrue(build.is_legacy_config())

    def test_can_detect_new_config(self):
        with tempfile.NamedTemporaryFile() as temp_conf:
            with mock.patch('kolla.cmd.build.find_config_file',
                             return_value=temp_conf.name):
                temp_conf.write('foo: bar')
                temp_conf.flush()
                self.assertFalse(build.is_legacy_config())
