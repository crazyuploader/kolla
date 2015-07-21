from oslo_log import fixture as log_fixture
from oslo_log import log as logging
from oslotest import base

import images

LOG = logging.getLogger(__name__)

class CentosSourceTest(base.BaseTestCase):

    def setUp(self):
        super(CentosSourceTest, self).setUp()
        self.useFixture(log_fixture.SetLogLevel([__name__],
                                                logging.logging.INFO))

    def test_centos_source(self):
        images.build('centos-source-', LOG)
