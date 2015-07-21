from oslo_log import fixture as log_fixture
from oslo_log import log as logging
from oslotest import base

import images

LOG = logging.getLogger(__name__)

class OLSourceTest(base.BaseTestCase):

    def setUp(self):
        super(OLSourceTest, self).setUp()
        self.useFixture(log_fixture.SetLogLevel([__name__],
                                                logging.logging.INFO))

    def test_ol_source(self):
        images.build('ol-source-', LOG)
