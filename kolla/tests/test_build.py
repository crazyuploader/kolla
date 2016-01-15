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
import os
import tempfile

from kolla.cmd import build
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
        # NOTE(jeffrey4l): use a real, temporary dir
        FAKE_IMAGE['path'] = self.useFixture(fixtures.TempDir()).path

    @mock.patch('docker.Client')
    def test_build_image(self, mock_client):
        queue = mock.Mock()
        push_queue = mock.Mock()
        worker = build.WorkerThread(queue,
                                    push_queue,
                                    self.conf)
        worker.builder(FAKE_IMAGE)

        mock_client().build.assert_called_once_with(
            path=FAKE_IMAGE['path'], tag=FAKE_IMAGE['fullname'],
            nocache=False, rm=True, pull=True, forcerm=True,
            buildargs=None)

    @mock.patch('docker.Client')
    def test_build_image_with_build_arg(self, mock_client):
        build_args = {
            'HTTP_PROXY': 'http://localhost:8080',
            'NO_PROXY': '127.0.0.1'
        }
        self.conf.set_override('build_args', build_args)
        worker = build.WorkerThread(mock.Mock(),
                                    mock.Mock(),
                                    self.conf)
        worker.builder(FAKE_IMAGE)

        mock_client().build.assert_called_once_with(
            path=FAKE_IMAGE['path'], tag=FAKE_IMAGE['fullname'],
            nocache=False, rm=True, pull=True, forcerm=True,
            buildargs=build_args)


class KollaWorker(base.TestCase):

    def setUp(self):
        super(KollaWorker, self).setUp()

    def test_build_image_list_adds_plugins(self):
        fake_config = os.path.join(tempfile.tempdir, 'kolla-build.conf')
        with open(fake_config, 'w') as f:
            f.write("""[DEFAULT]
install_type = source

[neutron-server-plugin-networking-arista]
reference = master
location = https://github.com/openstack/networking-arista
type = git
            """)
        self.conf(['--config-file', fake_config])

        fake_dockerfile = os.path.join(tempfile.tempdir, 'neutron-server',
                                       'Dockerfile')
        os.makedirs(os.path.dirname(fake_dockerfile))
        with open(fake_dockerfile, 'w') as f:
            f.write('FROM oraclelinux\n')

        kolla = build.KollaWorker(self.conf)
        kolla.docker_build_paths = [os.path.dirname(fake_dockerfile)]
        kolla.build_image_list()
        expected_plugin = {
            'name': 'neutron-server-plugin-networking-arista',
            'reference': 'master',
            'source': 'https://github.com/openstack/networking-arista',
            'type': 'git'
        }
        self.assertEqual(kolla.images[0]['plugins'][0], expected_plugin)
