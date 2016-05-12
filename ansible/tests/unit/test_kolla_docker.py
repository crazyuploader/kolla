#!/usr/bin/python

# Copyright 2016 NEC Corporation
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

import imp
import mock
import os
import sys


from oslotest import base

this_dir = os.path.dirname(sys.modules[__name__].__file__)
kolla_docker_file = os.path.join(this_dir, '..', '..',
                                 'library', 'kolla_docker.py')
kd = imp.load_source('kolla_docker', kolla_docker_file)


class ModuleArgsTest(base.BaseTestCase):

    def setUp(self):
        super(ModuleArgsTest, self).setUp()

    def test_module_args(self):
        """kolla_docker - test module arguments

        :param mock_module:
        :return:
        """
        kd.AnsibleModule = mock.MagicMock()

        argument_spec = dict(
            common_options=dict(required=False, type='dict', default=dict()),
            action=dict(requried=True, type='str', choices=['compare_image',
                                                            'create_volume',
                                                            'pull_image',
                                                            'remove_container',
                                                            'remove_volume',
                                                            'start_container',
                                                            'stop_container']),
            api_version=dict(required=False, type='str', default='auto'),
            auth_email=dict(required=False, type='str'),
            auth_password=dict(required=False, type='str'),
            auth_registry=dict(required=False, type='str'),
            auth_username=dict(required=False, type='str'),
            detach=dict(required=False, type='bool', default=True),
            labels=dict(required=False, type='dict', default=dict()),
            name=dict(required=False, type='str'),
            environment=dict(required=False, type='dict'),
            image=dict(required=False, type='str'),
            pid_mode=dict(required=False, type='str', choices=['host']),
            privileged=dict(required=False, type='bool', default=False),
            remove_on_exit=dict(required=False, type='bool', default=True),
            restart_policy=dict(required=False, type='str',
                                choices=['no',
                                         'never',
                                         'on-failure',
                                         'always']),
            restart_retries=dict(required=False, type='int', default=10),
            tls_verify=dict(required=False, type='bool', default=False),
            tls_cert=dict(required=False, type='str'),
            tls_key=dict(required=False, type='str'),
            tls_cacert=dict(required=False, type='str'),
            volumes=dict(required=False, type='list'),
            volumes_from=dict(required=False, type='list')
        )

        required_together = [
            ['tls_cert', 'tls_key']
        ]

        kd.generate_module()
        kd.AnsibleModule.assert_called_with(
            argument_spec=argument_spec,
            required_together=required_together
        )


class TestContainer(base.BaseTestCase):

    @mock.patch("docker.Client")
    def setUp(self, mock_dclient):
        super(TestContainer, self).setUp()

        self.module = mock.MagicMock(params={"api_version": "auto"})
        self.dw = kd.DockerWorker(self.module)

    def test_create_container(self):
        """kolla_docker:

                image: ubuntu:latest
                name: test_container
                action: create container
            """
        fake_data = {'image': 'ubuntu:latest',
                              'name': 'test_container'}
        self.dw.build_container_options = mock.MagicMock(
            return_value=fake_data)
        self.dw.create_container()
        self.dw.dc.create_container.assert_called_once_with(
            **fake_data)

    def test_check_container(self):
        self.dw.params['name'] = 'test_container'
        expect_data = {'Command': 'test_cmd',
                       'Created': 1612574844,
                       'Id': 'test_id',
                       'Image': 'busybox:buildroot-2014.02',
                       'Names': ['/test_container'],
                       'Ports': [],
                       'Status': 'Up 1 seconds'}
        self.dw.dc.containers = mock.MagicMock(return_value=[expect_data])
        resp_data = self.dw.check_container()
        self.assertEqual(expect_data, resp_data)

    def test_check_container_differs(self):
        """This test with no difference in container."""

        fake_container_info = dict(
            HostConfig=dict(IpcMode='FakeIpcMode',
                            CapAdd=['ALL'],
                            SecurityOpt=['FakeSecurityOpt'],
                            PidMode='FakePidMode',
                            Privileged='FakePrivileged',
                            VolumesFrom='FakeVolumesFrom',
                            Binds=dict(mybind='FakeBinds')
                            ),
            Config=dict(Image='busybox:buildroot-2014.02',
                        Labels=dict(mylabels='FakeLabels'),
                        Volumes=dict(Name="myvol"),
                        Env=['myenv=FakeEnv']
                        ),
            Image='busybox:buildroot-2014.02'
        )

        self.dw.params = dict(name='test_container',
                              ipc_mode='FakeIpcMode',
                              cap_add=['ALL'],
                              security_opt=['FakeSecurityOpt'],
                              pid_mode='FakePidMode',
                              privileged='FakePriviledged',
                              volumes_from='FakeVolumesFrom',
                              image='busybox:buildroot-2014.0',
                              Labels=dict(mylabels='FakeLabels'),
                              volumes=dict(Name="myvol:mybind:FakeBinds"),
                              env=['myenv=FakeEnv']
                              )
        self.dw.check_container = mock.MagicMock(return_value=True)
        self.dw.dc.inspect_container = mock.MagicMock(
            return_value=fake_container_info)
        kd.docker.utils.parse_repository_tag = mock.MagicMock(
            return_value='FakeTag')
        self.dw.self.check_image = mock.MagicMock(
            return_value={'id': 'busybox:buildroot-2014.02',
                          'Labels': dict(mylabels='FakeLabels')
                          })
        self.dw.check_container_differs()
        self.dw.compare_cap_add.assert_called_once_with(
            fake_container_info)
        self.dw.compare_security_opt.assert_called_once_with(
            fake_container_info)
        self.dw.compare_image.assert_called_once_with(
            fake_container_info)
        self.dw.compare_ipc_mode.assert_called_once_with(
            fake_container_info)
        self.dw.compare_labels.assert_called_once_with(
            fake_container_info)
        self.dw.compare_privileged.assert_called_once_with(
            fake_container_info)
        self.dw.compare_pid_mode.assert_called_once_with(
            fake_container_info)
        self.dw.compare_volumes.assert_called_once_with(
            fake_container_info)
        self.dw.compare_volumes_from.assert_called_once_with(
            fake_container_info)
        self.dw.compare_environment.assert_called_once_with(
            fake_container_info)
