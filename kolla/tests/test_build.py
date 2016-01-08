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

import fixtures
import mock
from oslo_config import cfg

from kolla.cmd import build
from kolla.common import config
from kolla.tests import base


FAKE_IMAGE = {
    'name': 'image-base',
    'status': 'matched',
    'parent': None,
    'path': '/fake/path',
    'plugins': [],
    'fullname': 'image-base:latest',
}


class WorkerThreadTest(base.TestCase):

    def setUp(self):
        super(WorkerThreadTest, self).setUp()
        queue = mock.Mock()
        push_queue = mock.Mock()
        self.conf = cfg.ConfigOpts()
        config.parse(self.conf, [])

        image_path_fixture = fixtures.TempDir()
        self.useFixture(image_path_fixture)
        FAKE_IMAGE['path'] = image_path_fixture.path

        self.worker = build.WorkerThread(queue,
                                         push_queue,
                                         self.conf)

    @mock.patch('docker.Client.build')
    def test_build_image(self, mock_build):

        self.worker.builder(FAKE_IMAGE)

        mock_build.assert_called_once_with(path=FAKE_IMAGE['path'],
                                           tag=FAKE_IMAGE['fullname'],
                                           nocache=False,
                                           rm=True,
                                           pull=True,
                                           forcerm=True,
                                           buildargs=None)

    @mock.patch('docker.Client.build')
    def test_build_image_with_build_arg(self, mock_build):
        build_args = {
            'HTTP_PROXY': 'http://localhost:8080',
            'NO_PROXY': '127.0.0.1'
        }
        self.conf.set_override('build_args', build_args)
        self.worker.builder(FAKE_IMAGE)

        mock_build.assert_called_once_with(path=FAKE_IMAGE['path'],
                                           tag=FAKE_IMAGE['fullname'],
                                           nocache=False,
                                           rm=True,
                                           pull=True,
                                           forcerm=True,
                                           buildargs=build_args)
