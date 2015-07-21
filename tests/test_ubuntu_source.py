from oslo_log import fixture as log_fixture
from oslo_log import log as logging
from oslotest import base

import images

LOG = logging.getLogger(__name__)

class UbuntuSourceTest(base.BaseTestCase):

    def setUp(self):
        super(UbuntuSourceTest, self).setUp()
        self.useFixture(log_fixture.SetLogLevel([__name__],
                                                logging.logging.INFO))

    def test_ubuntu_source(self):
        images.build('ubuntu-source-', LOG)
