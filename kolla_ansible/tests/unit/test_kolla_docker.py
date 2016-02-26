import inspect
import mock
import sys
import yaml

sys.path.append("/opt/stack/kolla/")

import kolla_ansible.library.kolla_docker as kd
import kolla_ansible.tests.unit.base as base


class ModuleArgsTest(base.TestCase):

    def setUp(self):
        super(ModuleArgsTest, self).setUp()


    @mock.patch('kolla_ansible.library.kolla_docker.AnsibleModule')
    def test_module_args(self, mock_module):
        """
        kolla_docker - test module arguments
        :param mock_module:
        :return:
        """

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
            restart_policy=dict(required=False, type='str', choices=['no',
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
        mock_module.assert_called_with(
            argument_spec=argument_spec,
            required_together=required_together
        )



def params_from_doc(func):
    '''This function extracts the docstring from the specified function,
    parses it as a YAML document, and returns parameters for the kolla_docker
    module.'''

    doc = inspect.getdoc(func)
    cfg = yaml.load(doc)

    return cfg['kolla_docker']


class TestContainer(base.TestCase):

    @mock.patch("docker.Client")
    def setUp(self, mock_dclient):
        super(TestContainer, self).setUp()

        self.module = mock.MagicMock()
        self.module.params['api_version'] = "auto"
        self.dw = kd.DockerWorker(self.module)

    def test_create_container(self):
        '''
        kolla_docker:
            image: ubuntu:latest
            name: test_container
        '''

        self.module.params = params_from_doc(self.test_create_container)
        self.dw.build_container_options = mock.MagicMock(return_value=self.module.params)
        self.dw.create_container()
        self.dw.dc.create_container.assert_called_once_with(**self.module.params)

