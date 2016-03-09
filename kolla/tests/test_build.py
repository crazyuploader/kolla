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
import itertools
import mock
import os
import requests

from kolla.cmd import build
from kolla.common.config import _BASE_OPTS
from kolla.common.config import _CLI_OPTS
from kolla.common.config import _PROFILE_OPTS
from kolla.tests import base
from oslo_config import cfg


FAKE_IMAGE = {
    'name': 'image-base',
    'status': 'matched',
    'parent': None,
    'parent_name': None,
    'path': '/fake/path',
    'plugins': [],
    'fullname': 'image-base:latest',
}


class WorkerThreadTest(base.TestCase):

    def setUp(self):
        super(WorkerThreadTest, self).setUp()
        self.image = FAKE_IMAGE.copy()
        # NOTE(jeffrey4l): use a real, temporary dir
        self.image['path'] = self.useFixture(fixtures.TempDir()).path

    @mock.patch.dict(os.environ, clear=True)
    @mock.patch('docker.Client')
    def test_build_image(self, mock_client):
        queue = mock.Mock()
        push_queue = mock.Mock()
        worker = build.WorkerThread(queue,
                                    push_queue,
                                    self.conf)
        worker.builder(self.image)

        mock_client().build.assert_called_once_with(
            path=self.image['path'], tag=self.image['fullname'],
            nocache=False, rm=True, pull=True, forcerm=True,
            buildargs=None)

    @mock.patch.dict(os.environ, clear=True)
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
        worker.builder(self.image)

        mock_client().build.assert_called_once_with(
            path=self.image['path'], tag=self.image['fullname'],
            nocache=False, rm=True, pull=True, forcerm=True,
            buildargs=build_args)

    @mock.patch.dict(os.environ, {'http_proxy': 'http://FROM_ENV:8080'},
                     clear=True)
    @mock.patch('docker.Client')
    def test_build_arg_from_env(self, mock_client):
        build_args = {
            'http_proxy': 'http://FROM_ENV:8080',
        }
        worker = build.WorkerThread(mock.Mock(),
                                    mock.Mock(),
                                    self.conf)
        worker.builder(self.image)

        mock_client().build.assert_called_once_with(
            path=self.image['path'], tag=self.image['fullname'],
            nocache=False, rm=True, pull=True, forcerm=True,
            buildargs=build_args)

    @mock.patch.dict(os.environ, {'http_proxy': 'http://FROM_ENV:8080'},
                     clear=True)
    @mock.patch('docker.Client')
    def test_build_arg_precedence(self, mock_client):
        build_args = {
            'http_proxy': 'http://localhost:8080',
        }
        self.conf.set_override('build_args', build_args)
        worker = build.WorkerThread(mock.Mock(),
                                    mock.Mock(),
                                    self.conf)
        worker.builder(self.image)

        mock_client().build.assert_called_once_with(
            path=self.image['path'], tag=self.image['fullname'],
            nocache=False, rm=True, pull=True, forcerm=True,
            buildargs=build_args)

    @mock.patch('docker.Client')
    @mock.patch('requests.get')
    def test_requests_get_timeout(self, mock_get, mock_client):
        worker = build.WorkerThread(mock.Mock(),
                                    mock.Mock(),
                                    self.conf)
        self.image['source'] = {
            'source': 'http://fake/source',
            'type': 'url',
            'name': 'fake-image-base'
        }
        mock_get.side_effect = requests.exceptions.Timeout
        get_result = worker.process_source(self.image,
                                           self.image['source'])

        self.assertIsNone(get_result)
        self.assertEqual(self.image['status'], 'error')
        self.assertEqual(self.image['logs'], str())
        mock_get.assert_called_once_with(self.image['source']['source'],
                                         timeout=120)


class KollaWorkerTest(base.TestCase):

    config_file = 'default.conf'

    def setUp(self):
        super(KollaWorkerTest, self).setUp()
        image = FAKE_IMAGE.copy()
        image['status'] = None
        self.images = [image]

    def test_supported_base_type(self):
        rh_base = ['fedora', 'centos', 'oraclelinux', 'rhel']
        rh_type = ['source', 'binary', 'rdo', 'rhos']
        deb_base = ['ubuntu', 'debian']
        deb_type = ['source', 'binary']

        for base_distro, install_type in itertools.chain(
                itertools.product(rh_base, rh_type),
                itertools.product(deb_base, deb_type)):
            self.conf.set_override('base', base_distro)
            self.conf.set_override('install_type', install_type)
            # should no exception raised
            build.KollaWorker(self.conf)

    def test_unsupported_base_type(self):
        for base_distro, install_type in itertools.product(
                ['ubuntu', 'debian'], ['rdo', 'rhos']):
            self.conf.set_override('base', base_distro)
            self.conf.set_override('install_type', install_type)
            self.assertRaises(build.KollaMismatchBaseTypeException,
                              build.KollaWorker, self.conf)

    def test_build_image_list_adds_plugins(self):

        self.conf.set_override('install_type', 'source')

        kolla = build.KollaWorker(self.conf)
        kolla.setup_working_dir()
        kolla.find_dockerfiles()
        kolla.create_dockerfiles()
        kolla.build_image_list()
        expected_plugin = {
            'name': 'neutron-server-plugin-networking-arista',
            'reference': 'master',
            'source': 'https://github.com/openstack/networking-arista',
            'type': 'git'
        }
        for image in kolla.images:
            if image['name'] == 'neutron-server':
                self.assertEqual(image['plugins'][0], expected_plugin)
                break
        else:
            self.fail('Can not find the expected neutron arista plugin')

    def _get_matched_images(self, images):
        return [image for image in images if image['status'] == 'matched']

    def test_without_profile(self):
        kolla = build.KollaWorker(self.conf)
        kolla.images = self.images
        kolla.filter_images()

        self.assertEqual(1, len(self._get_matched_images(kolla.images)))

    def test_pre_defined_exist_profile(self):
        # default profile include the fake image: image-base
        self.conf.set_override('profile', ['default'])
        kolla = build.KollaWorker(self.conf)
        kolla.images = self.images
        kolla.filter_images()

        self.assertEqual(1, len(self._get_matched_images(kolla.images)))

    def test_pre_defined_exist_profile_not_include(self):
        # infra profile do not include the fake image: image-base
        self.conf.set_override('profile', ['infra'])
        kolla = build.KollaWorker(self.conf)
        kolla.images = self.images
        kolla.filter_images()

        self.assertEqual(0, len(self._get_matched_images(kolla.images)))

    def test_pre_defined_not_exist_profile(self):
        # NOTE(jeffrey4l): not exist profile will raise ValueError
        self.conf.set_override('profile', ['not_exist'])
        kolla = build.KollaWorker(self.conf)
        kolla.images = self.images
        self.assertRaises(ValueError,
                          kolla.filter_images)


class TestKollaWorker(base.TestCase):
    def setUp(self):
        super(TestKollaWorker, self).setUp()
        self.conf = cfg.CONF

        self.conf.register_opts(_CLI_OPTS)
        self.conf.register_opts(_BASE_OPTS)
        self.conf.register_opts(_PROFILE_OPTS)

        self.kolla = build.KollaWorker(self.conf)

    @mock.patch('kolla.cmd.build.KollaWorker.copy_apt_files')
    @mock.patch('datetime.datetime')
    def test_setup_working_dir(self, datetime_mock, copy_apt_files):
        prefix = 'kolla-'
        ts = '2015-10-19_22-22-22_'

        def create_copytree():
            def copytree(src, dst):
                self.assertIn(prefix + ts, dst)

            return copytree

        with mock.patch('shutil.copytree', new_callable=create_copytree):
            local_time_mock = mock.MagicMock()
            local_time_mock.strftime.return_value = ts
            datetime_mock.fromtimestamp.return_value = local_time_mock
            self.kolla.setup_working_dir()

    @mock.patch('shutil.rmtree')
    def test_cleanup(self, rmtree):
        self.kolla.temp_dir = mock.MagicMock()
        self.kolla.cleanup()
        rmtree.assert_called_once_with(self.kolla.temp_dir)

    def test_filter_images_match_all(self):
        base_image = {'status': 'unprocessed', 'name': 'openstack-base',
                      'parent': None}
        openstack_base_image = {'status': 'unprocessed',
                                'name': 'openstack-base', 'parent': base_image}
        rabbitmq = {'status': 'unprocessed', 'name': 'rabbitmq',
                    'parent': base_image}
        cinder = {'status': 'unprocessed', 'name': 'cinder',
                  'parent': openstack_base_image}
        glance = {'status': 'unprocessed', 'name': 'glance',
                  'parent': openstack_base_image}

        self.kolla.images = [glance, cinder, rabbitmq, base_image,
                             openstack_base_image]
        self.regex = []

        self.kolla.filter_images()

        for image in self.kolla.images:
            self.assertEqual(image['status'], 'matched')

    def test_filter_images_match_multiple_image(self):
        base_image = {'status': 'unprocessed', 'name': 'base',
                      'parent': None}
        openstack_base_image = {'status': 'unprocessed',
                                'name': 'openstack-base', 'parent': base_image}
        rabbitmq = {'status': 'unprocessed', 'name': 'rabbitmq',
                    'parent': base_image}
        cinder = {'status': 'unprocessed', 'name': 'cinder',
                  'parent': openstack_base_image}
        glance = {'status': 'unprocessed', 'name': 'glance',
                  'parent': openstack_base_image}
        swift = {'status': 'unprocessed', 'name': 'swift',
                 'parent': openstack_base_image}

        self.kolla.images = [glance, cinder, rabbitmq, base_image,
                             openstack_base_image, swift]
        self.kolla.regex = ['glance', 'cinder']

        self.kolla.filter_images()

        for image in self.kolla.images:
            if image['name'] in ['base', 'openstack-base', 'glance', 'cinder']:
                self.assertEqual(image['status'], 'matched')
            else:
                self.assertEqual(image['status'], 'unmatched')

    def test_filter_images_match_nothing(self):
        base_image = {'status': 'unprocessed', 'name': 'base',
                      'parent': None}
        openstack_base_image = {'status': 'unprocessed',
                                'name': 'openstack-base', 'parent': base_image}
        rabbitmq = {'status': 'unprocessed', 'name': 'rabbitmq',
                    'parent': base_image}
        cinder = {'status': 'unprocessed', 'name': 'cinder',
                  'parent': openstack_base_image}
        glance = {'status': 'unprocessed', 'name': 'glance',
                  'parent': openstack_base_image}
        swift = {'status': 'unprocessed', 'name': 'swift',
                 'parent': openstack_base_image}

        self.kolla.images = [glance, cinder, rabbitmq, base_image,
                             openstack_base_image, swift]
        self.kolla.regex = ['12345']

        self.kolla.filter_images()

        for image in self.kolla.images:
            self.assertEqual(image['status'], 'unmatched')

    def test_build_image_list(self):
        self.kolla.docker_build_paths = ['glance-api', 'glance-base', 'base']
        expepcted_value = [
            {'name': 'glance-api', 'path': 'glance-api',
             'fullname': 'kollaglue/centos-binary-glance-api:2.0.0',
             'parent_name': 'kollaglue/centos-binary-glance-base:2.0.0'},
            {'name': 'glance-base', 'path': 'glance-base',
             'fullname': 'kollaglue/centos-binary-glance-base:2.0.0',
             'parent_name': 'kollaglue/centos-binary-openstack-base:2.0.0'},
            {'name': 'base', 'path': 'base',
             'fullname': 'kollaglue/centos-binary-base:2.0.0',
             'parent_name': 'centos:latest', 'parent': None}
        ]
        self.kolla.base = 'centos'
        self.kolla.install_type = 'binary'
        self.kolla.namespace = 'kollaglue'
        self.kolla.image_prefix = (self.kolla.base + '-' +
                                   self.kolla.install_type + '-')

        content_map = {
            'glance-api/Dockerfile': 'FROM kollaglue/centos-binary'
                                     '-glance-base:2.0.0\n\n',
            'glance-base/Dockerfile': 'FROM kollaglue/centos-binary'
                                      '-openstack-base:2.0.0\n\n',
            'base/Dockerfile': 'FROM centos:latest\n\n',
        }

        def mock_open(content_map):
            open_mock = mock.MagicMock()

            def custom_open(name, mode='r'):
                file_mock = mock.MagicMock()
                file_mock.__enter__.return_value = file_mock

                def custom_read():
                    return content_map[name]

                file_mock.read.side_effect = custom_read

                return file_mock

            open_mock.side_effect = custom_open
            return open_mock

        with mock.patch('kolla.cmd.build.open', mock_open(content_map)):
            self.kolla.build_image_list()

        for index, image in enumerate(self.kolla.images):
            self.assertEqual('unprocessed', image['status'])
            self.assertEqual([], image['children'])
            for key in expepcted_value[index]:
                self.assertEqual(expepcted_value[index][key], image[key])

    def test_find_parents(self):

        base_image = {
            'fullname': 'kollaglue/centos-binary-base:latest',
            'parent_name': 'centos',
            'children': [],
            'parent': None,
        }
        openstack_base_image = {
            'fullname': 'kollaglue/centos-binary-openstack-base:latest',
            'parent_name': 'kollaglue/centos-binary-base:latest',
            'children': [],
        }
        cinder_api_image = {
            'fullname': 'kollaglue/centos-binary-cinder-api:latest',
            'parent_name': 'kollaglue/centos-binary-openstack-base:latest',
            'children': [],
        }
        images = [base_image, openstack_base_image, cinder_api_image]

        exepected_base_image = base_image.copy()
        exepected_base_image.update({
            'children': [openstack_base_image],
            'parent': None,
        })
        exepected_openstack_base_image = openstack_base_image.copy()
        exepected_openstack_base_image.update({
            'children': [cinder_api_image],
            'parent': base_image,
        })
        exepected_cinder_api_image = cinder_api_image.copy()
        exepected_cinder_api_image.update({
            'children': [],
            'parent': openstack_base_image,
        })

        expected_images = [exepected_base_image,
                           exepected_openstack_base_image,
                           exepected_cinder_api_image]

        self.kolla.images = images

        self.kolla.find_parents()

        self.assertEqual(expected_images, self.kolla.images)

    @mock.patch('kolla.cmd.build.KollaWorker.build_image_list')
    @mock.patch('kolla.cmd.build.KollaWorker.find_parents')
    @mock.patch('kolla.cmd.build.KollaWorker.filter_images')
    def test_build_queue(self, *args):
        base_image = {
            'name': 'base',
            'fullname': 'kollaglue/centos-binary-base:latest',
            'parent_name': 'centos',
            'parent': None,
        }
        openstack_base_image = {
            'name': 'openstack-base',
            'fullname': 'kollaglue/centos-binary-openstack-base:latest',
            'parent_name': 'kollaglue/centos-binary-base:latest',
            'parent': base_image,
        }
        data_image = {
            'name': 'data',
            'fullname': 'kollaglue/centos-binary-data:latest',
            'parent_name': 'centos',
            'parent': None,
        }
        self.kolla.images = [base_image, openstack_base_image, data_image]
        queue = self.kolla.build_queue()

        for name in ['base', 'data']:
            self.assertEqual(name, queue.get().get('name'))

    @mock.patch('kolla.cmd.build.shutil.copyfile')
    def test_copy_apt_files(self, copyfile):
        self.kolla.conf.apt_sources_list = 'kolla_source'
        self.kolla.conf.apt_preferences = 'kolla_preference'
        self.kolla.working_dir = '/tmp'

        self.kolla.copy_apt_files()
        expected_result = [mock.call('kolla_source', '/tmp/base/sources.list'),
                           mock.call('kolla_preference',
                                     '/tmp/base/apt_preferences')]

        self.assertEqual(expected_result, copyfile.call_args_list)

    def test_build_rpm_setup(self):
        rpm_setup_config = ['a.rpm', 'http://abc/main.repo', 'main.repo']
        rpm_setup = self.kolla.build_rpm_setup(rpm_setup_config)
        expected_result = [
            'RUN yum -y install a.rpm',
            'RUN curl http://abc/main.repo -o /etc/yum.repos.d/main.repo',
            'COPY main.repo /etc/yum.repos.d/'
        ]
        self.assertEqual(expected_result, rpm_setup)

    def test_build_rpm_setup_failed(self):
        rpm_setup_config = ['a.c']
        self.assertRaises(build.KollaRpmSetupUnknownConfig,
                          self.kolla.build_rpm_setup,
                          rpm_setup_config)

    @mock.patch('kolla.cmd.build.os.utime')
    @mock.patch('kolla.cmd.build.os.walk')
    def test_set_time(self, os_walk, utime):
        os_walk.return_value = [
            ('/dir-a', ['d1a'], ['f1a', 'f1b']),
            ('/dir-b', ['d2a', 'd2b'], ['f2a']),
        ]
        self.kolla.working_dir = '/kolla'

        self.kolla.set_time()
        expected_result = [
            mock.call('/dir-a/f1a', (0, 0)),
            mock.call('/dir-a/f1b', (0, 0)),
            mock.call('/dir-a/d1a', (0, 0)),
            mock.call('/dir-b/f2a', (0, 0)),
            mock.call('/dir-b/d2a', (0, 0)),
            mock.call('/dir-b/d2b', (0, 0)),
        ]
        self.assertEqual(expected_result, utime.call_args_list)

    @mock.patch('kolla.cmd.build.jinja2')
    def test_create_dockerfiles(self, j2):
        def get_template(name):
            import jinja2
            env = jinja2.Environment()
            template = ('{{ base_distro }}:{{ base_distro_tag }}\n'
                        '{{ maintainer }}\n'
                        '{{ kolla_version }}\n'
                        '{{ include_header }}\n'
                        '{{ base_distro }}\n'
                        '{{ install_type }}\n'
                        '{{ install_metatype }}\n'
                        '{{ image_prefix }}\n'
                        '{{ install_type }}\n'
                        '{{ namespace }}\n'
                        '{{ tag }}\n'
                        '{{ kolla_version }}')
            return env.from_string(template)

        env = mock.MagicMock()
        j2.Environment.return_value = env
        env.get_template = get_template
        self.kolla.docker_build_paths = [
            '/tmp/kolla/a',
            '/tmp/kolla/b',

        ]
        m = mock.MagicMock()
        with mock.patch('kolla.cmd.build.open', m):
            self.kolla.create_dockerfiles()

        expected_string = ('centos:latest\n'
                           'Kolla Project (https://launchpad.net/kolla)\n'
                           '2.0.0\n'
                           '\n'
                           'centos\n'
                           'binary\n'
                           'rdo\n'
                           'centos-binary-\n'
                           'binary\n'
                           'kollaglue\n'
                           '2.0.0\n'
                           '2.0.0')

        self.assertEqual([mock.call('/tmp/kolla/a/Dockerfile', 'w'),
                          mock.call('/tmp/kolla/b/Dockerfile', 'w')],
                         m.call_args_list)

        self.assertEqual([mock.call(expected_string),
                          mock.call(expected_string)],
                         m().__enter__.return_value.write.call_args_list)

        self.assertEqual([mock.call('/tmp/kolla/a'),
                          mock.call('/tmp/kolla/b')],
                         j2.FileSystemLoader.call_args_list)

    @mock.patch('kolla.cmd.build.os.walk')
    def test_find_dockerfiles(self, os_walk):
        os_walk.return_value = [
            ('/opt/a', ['d1'], ['f1', 'Dockerfile.j2']),
            ('/opt/b', ['d2', 'd3'], ['f2', 'Dockerfile.j2']),
            ('/opt/c', [], ['f2', 'f3']),
            ('/opt/d', [], []),
        ]

        self.kolla.working_dir = '/opt'
        self.kolla.find_dockerfiles()
        expected_result = [
            '/opt/a',
            '/opt/b',
        ]
        self.assertEqual(expected_result, self.kolla.docker_build_paths)


class TestFunction(base.TestCase):
    def setUp(self):
        super(TestFunction, self).setUp()
        self.conf = cfg.ConfigOpts()
        self.conf.register_opts(_BASE_OPTS)
        self.conf.register_opts(_CLI_OPTS)
        self.conf.register_opts(_PROFILE_OPTS)
        self.kolla = build.KollaWorker(self.conf)


class TestWorkerThread(base.TestCase):
    def setUp(self):
        super(TestWorkerThread, self).setUp()
        self.queue = mock.MagicMock()

        self.conf = cfg.CONF

        self.conf.register_opts(_CLI_OPTS)
        self.conf.register_opts(_BASE_OPTS)
        self.conf.register_opts(_PROFILE_OPTS)

    @mock.patch("kolla.cmd.build.docker")
    def test_end_task(self, docker):
        queue = mock.MagicMock()
        push_queue = mock.MagicMock()
        worker_thread = build.WorkerThread(queue, push_queue, self.conf)

        image = {
            'name': 'base',
            'children': [
                {'name': 'child1'},
                {'name': 'child2'},
                {'name': 'child3'}
            ],
        }
        worker_thread.end_task(image)
        queue.task_done.assert_called_once_with()
        self.assertEqual([mock.call(i) for i in image['children']],
                         queue.put.call_args_list)

    @mock.patch("kolla.cmd.build.docker")
    def test_builder_unmatched(self, docker):
        queue = mock.MagicMock()
        push_queue = mock.MagicMock()
        image = {'status': 'unmatched', 'name': 'base'}
        worker_thread = build.WorkerThread(queue, push_queue, self.conf)
        worker_thread.builder(image)
        self.assertEqual('unmatched', image['status'])

    @mock.patch("kolla.cmd.build.docker")
    def test_builder_parent_error(self, docker):
        queue = mock.MagicMock()
        push_queue = mock.MagicMock()
        worker_thread = build.WorkerThread(queue, push_queue, self.conf)

        image = {'status': 'unprocessed', 'name': 'base',
                 'parent': {'status': 'error'}}
        worker_thread.builder(image)
        self.assertEqual('parent_error', image['status'])

        image = {'status': 'unprocessed', 'name': 'base',
                 'parent': {'status': 'parent_error'}}
        worker_thread.builder(image)
        self.assertEqual('parent_error', image['status'])

        image = {'status': 'unprocessed', 'name': 'base',
                 'parent': {'status': 'connection_error'}}
        worker_thread.builder(image)
        self.assertEqual('parent_error', image['status'])

    @mock.patch("kolla.cmd.build.WorkerThread.process_source")
    @mock.patch("kolla.cmd.build.docker")
    def test_builder_source_error(self, docker, process_soruce):
        queue = mock.MagicMock()
        push_queue = mock.MagicMock()
        worker_thread = build.WorkerThread(queue, push_queue, self.conf)

        image = {'status': 'unprocessed', 'name': 'base',
                 'source': {'source': ''}, 'parent': None}

        def process_soruce_mock(image, source):
            image['status'] = 'error'

        process_soruce.side_effect = process_soruce_mock

        worker_thread.builder(image)
        self.assertEqual('error', image['status'])

    def init_process_reource(self, requests):
        image = {'path': '/a', 'name': 'horizon'}
        source = {'type': 'url', 'name': 'horizon', 'source': 'horizon_source'}

        queue = mock.MagicMock()
        push_queue = mock.MagicMock()
        worker_thread = build.WorkerThread(queue, push_queue, self.conf)

        return image, source, worker_thread

    @mock.patch("kolla.cmd.build.os.utime")
    @mock.patch("kolla.cmd.build.tarfile")
    @mock.patch("kolla.cmd.build.shutil")
    @mock.patch("kolla.cmd.build.git")
    @mock.patch("kolla.cmd.build.requests")
    @mock.patch("kolla.cmd.build.docker_client")
    def test_process_source_url(self, docker_client, requests, git, shutil,
                                tarfile, utime):
        image, source, worker_thread = self.init_process_reource(requests)
        open_mock = mock.MagicMock()

        response = mock.MagicMock()
        response.status_code = 200
        response.content = "abc"
        requests.get.return_value = response

        with mock.patch('kolla.cmd.build.open', open_mock):
            dest_archive = worker_thread.process_source(image, source)
        self.assertEqual(dest_archive, '/a/horizon-archive')
        open_mock().__enter__.return_value. \
            write.assert_called_once_with(response.content)
        utime.assert_called_once_with(dest_archive, (0, 0))

    @mock.patch("kolla.cmd.build.os.utime")
    @mock.patch("kolla.cmd.build.tarfile")
    @mock.patch("kolla.cmd.build.shutil")
    @mock.patch("kolla.cmd.build.git")
    @mock.patch("kolla.cmd.build.requests")
    @mock.patch("kolla.cmd.build.docker_client")
    def test_process_source_url_invalid_code(self, docker_client, requests,
                                             git, shutil, tarfile, utime):
        image, source, worker_thread = self.init_process_reource(requests)

        response = mock.MagicMock()
        response.status_code = 500
        requests.get.return_value = response

        worker_thread.process_source(image, source)
        self.assertEqual('error', image['status'])

    @mock.patch("kolla.cmd.build.os.utime")
    @mock.patch("kolla.cmd.build.tarfile")
    @mock.patch("kolla.cmd.build.shutil")
    @mock.patch("kolla.cmd.build.git")
    @mock.patch("kolla.cmd.build.requests")
    @mock.patch("kolla.cmd.build.docker_client")
    def test_process_source_url_timeout(self, docker_client, requests, git,
                                        shutil, tarfile, utime):
        image, source, worker_thread = self.init_process_reource(requests)

        requests.get.side_effect = requests.exceptions.Timeout('timeout')

        worker_thread.process_source(image, source)
        self.assertEqual('error', image['status'])

    @mock.patch("kolla.cmd.build.os.utime")
    @mock.patch("kolla.cmd.build.tarfile")
    @mock.patch("kolla.cmd.build.shutil")
    @mock.patch("kolla.cmd.build.git")
    @mock.patch("kolla.cmd.build.docker_client")
    def test_process_source_git(self, docker_client, git, shutil, tarfile,
                                utime):
        image = {'path': '/a', 'name': 'horizon'}
        source = {'type': 'url', 'name': 'horizon', 'source': 'horizon_source',
                  'reference': 'master'}

        queue = mock.MagicMock()
        push_queue = mock.MagicMock()
        worker_thread = build.WorkerThread(queue, push_queue, self.conf)

        source['type'] = 'git'

        dest_archive = worker_thread.process_source(image, source)
        expected_git_args_list = [mock.call(),
                                  mock.call('/a/horizon-archive-master'),
                                  mock.call('/a/horizon-archive-master')]
        self.assertEqual(expected_git_args_list, git.Git.call_args_list)
        git_object = git.Git()
        git_object.checkout.assert_called_once_with('master')
        git_object.rev_parse.assert_called_once_with('HEAD')

        tarfile.open.assert_called_once_with(dest_archive, 'w')
        tarfile.open().__enter__.return_value.add.assert_called_once_with(
            '/a/horizon-archive-master', arcname='horizon-archive-master')
        utime.assert_called_once_with('/a/horizon-archive', (0, 0))

    @mock.patch("kolla.cmd.build.os.utime")
    @mock.patch("kolla.cmd.build.tarfile")
    @mock.patch("kolla.cmd.build.shutil")
    @mock.patch("kolla.cmd.build.git")
    @mock.patch("kolla.cmd.build.docker_client")
    def test_process_source_git_error(self, docker_client, git, shutil,
                                      tarfile, utime):
        image = {'path': '/a', 'name': 'horizon'}
        source = {'type': 'url', 'name': 'horizon', 'source': 'horizon_source',
                  'reference': 'master'}

        queue = mock.MagicMock()
        push_queue = mock.MagicMock()
        worker_thread = build.WorkerThread(queue, push_queue, self.conf)

        source['type'] = 'git'
        git.Git.side_effect = Exception("git error")

        worker_thread.process_source(image, source)
        self.assertEqual(image['status'], 'error')

    @mock.patch('kolla.cmd.build.docker_client')
    @mock.patch("kolla.cmd.build.os")
    def test_update_buildargs(self, os_mock, dc):
        queue = mock.MagicMock()
        push_queue = mock.MagicMock()
        worker_thread = build.WorkerThread(queue, push_queue, self.conf)
        buildargs = worker_thread.update_buildargs()
        self.assertEqual(None, buildargs)

        env = {
            'HTTP_PROXY': 'http://proxy:3128',
            'http_proxy': 'http://proxy:3128',
            'HTTPS_PROXY': 'http://proxy:3128',
            'https_proxy': 'http://proxy:3128',
        }

        os_mock.environ = env

        worker_thread = build.WorkerThread(queue, push_queue, self.conf)
        buildargs = worker_thread.update_buildargs()
        self.assertEqual({
            'HTTP_PROXY': 'http://proxy:3128',
            'http_proxy': 'http://proxy:3128',
            'HTTPS_PROXY': 'http://proxy:3128',
            'https_proxy': 'http://proxy:3128',
        }, buildargs)

        self.conf.build_args = {
            'HTTP_PROXY': 'http://proxy',
            'http_proxy': 'http://proxy',
        }
        worker_thread = build.WorkerThread(queue, push_queue, self.conf)
        buildargs = worker_thread.update_buildargs()
        self.assertEqual({
            'HTTP_PROXY': 'http://proxy',
            'http_proxy': 'http://proxy',
            'HTTPS_PROXY': 'http://proxy:3128',
            'https_proxy': 'http://proxy:3128',
        }, buildargs)


class TestPushThread(base.TestCase):
    def setUp(self):
        super(TestPushThread, self).setUp()

        self.conf = cfg.CONF
        self.conf.register_opts(_CLI_OPTS)
        self.conf.register_opts(_BASE_OPTS)
        self.conf.register_opts(_PROFILE_OPTS)

    @mock.patch('six.moves.queue.Queue')
    @mock.patch('threading.Thread')
    @mock.patch('kolla.cmd.build.docker_client')
    def test_push_images_failed(self, docker_client, Thread, Queue):
        def ResponseGenerator1(*args, **kwargs):
            yield "{u'status': u'The push refers to a repository " \
                  "[docker.io/library/ubuntu] (len: 1)'}"
            yield "{u'status': u'Image already exists', u'progressDetail':" \
                  " {}, u'id': u'e9ae3c220b23'}"

        def ResponseGenerator2(*args, **kwargs):
            yield '{"status":"Pushing","progressDetail":{},"id":"511136ea3c5a"}\\n' \
                  "[docker.io/library/ubuntu] (len: 1)'}"
            yield "{u'errorDetail': {u'message': u'unauthorized:" \
                  "access to the requested resource is not authorized'}," \
                  "u'error': u'unauthorized: access to the requested resource" \
                  "is not authorized'}"

        class Response(object):
            def __init__(self):
                self.index = 0
                self.data = []

            def add_image_response(self, response):
                self.data.append(response)

            def __call__(self, *args, **kwargs):
                index = self.index
                self.index += 1
                return self.data[index]

        response = Response()
        response.add_image_response([('{"status":"The push refers to a'
                                      'repository [docker.io/library/ubuntu]'
                                      '(len: 1)"}'),
                                     ('{"status": "Image'
                                      'already exists", "progressDetail":'
                                      '{}, "id": "e9ae3c220b23"}')])

        response.add_image_response([('{"status":"The push refers to a'
                                      'repository [docker.io/library/ubuntu]'
                                      '(len: 1)"}'),
                                     ('{"status": "Image already exists",'
                                      '"progressDetail":{}, "id":'
                                      '"e9ae3c220b23", "stream": "stream"}')])

        response.add_image_response([('{"status":"Pushing",'
                                      '"progressDetail":{},'
                                      '"id":"511136ea3c5a"}'),
                                     ('{"errorDetail": {"message":'
                                      '"unauthorized: access to the'
                                      ' requested resource is not '
                                      'authorized"}, "error": "unauthorized:'
                                      'access to the requested resource is'
                                      ' not authorized"}')])

        queue = mock.MagicMock()

        dc = mock.MagicMock()
        docker_client.return_value = dc
        dc.push = response

        self.push_thread = build.PushThread(self.conf, queue)

        image = {'fullname': 'base1', 'logs': 'log1'}
        self.push_thread.push_image(image)
        self.assertEqual('', image['push_logs'])

        image = {'fullname': 'base2', 'logs': 'log2'}
        self.push_thread.push_image(image)
        self.assertEqual('log2stream', image['push_logs'])

        image = {'fullname': 'base3', 'logs': 'log3'}
        self.push_thread.push_image(image)
        self.assertEqual('error', image['status'])
