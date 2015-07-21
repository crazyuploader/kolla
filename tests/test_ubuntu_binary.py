from oslo_log import fixture as log_fixture
from oslo_log import log as logging
from oslotest import base

import images

LOG = logging.getLogger(__name__)

class UbuntuBinaryTest(base.BaseTestCase):

    def setUp(self):
        super(UbuntuBinaryTest, self).setUp()
        self.useFixture(log_fixture.SetLogLevel([__name__],
                                                logging.logging.INFO))

    def test_ubuntu_binary(self):
        images.build('ubuntu-binary-', LOG)
