from oslo_log import fixture as log_fixture
from oslo_log import log as logging
from oslotest import base

import images

LOG = logging.getLogger(__name__)

class FedoraSourceTest(base.BaseTestCase):

    def setUp(self):
        super(FedoraSourceTest, self).setUp()
        self.useFixture(log_fixture.SetLogLevel([__name__],
                                                logging.logging.INFO))

    def test_fedora_source(self):
        images.build('fedora-source-', LOG)
