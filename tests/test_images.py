#    Licensed under the Apache License, Version 2.0 (the "License"); you may
#    not use this file except in compliance with the License. You may obtain
#    a copy of the License at
#
#         http://www.apache.org/licenses/LICENSE-2.0
#
#    Unless required by applicable law or agreed to in writing, software
#    distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
#    WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. See the
#    License for the specific language governing permissions and limitations
#    under the License.

from oslo_concurrency import processutils as putils
from oslo_log import fixture as log_fixture
from oslo_log import log as logging
from oslotest import base

LOG = logging.getLogger(__name__)

class ImagesTest(base.BaseTestCase):
    def setUp(self):
        super(ImagesTest, self).setUp()
        self.useFixture(log_fixture.SetLogLevel([__name__],
                        logging.logging.INFO))

    def test_builds(self):
        try:
            LOG.info("Running tests (output currently delayed until all"
                     " images are built)")
            # TODO: may need to switch to subprocess to collect stdout and
            # stderr in same stream
            out, err = putils.execute('tools/build-all-docker-images',
                                      '--release',
                                      '--pull',
                                      '--testmode',
                                      loglevel=logging.logging.INFO,
                                      log_errors=putils.LOG_ALL_ERRORS)
            LOG.info(out)
            if err:
                LOG.warning("Possible problems below:")
                LOG.warning(err)
        except putils.ProcessExecutionError as exc:
            err = ('docker build failed: stdout: %(out)s\n'
                   'stderr: %(err)s' % {'out': exc.stdout, 'err': exc.stderr})
            LOG.error(err)
            raise

        # these are images that are known to not build properly
        excluded_images = ["kollaglue/centos-rdo-swift-proxy-server",
                           "kollaglue/centos-rdo-swift-container",
                           "kollaglue/centos-rdo-swift-base",
                           "kollaglue/centos-rdo-swift-account",
                           "kollaglue/centos-rdo-swift-object",
                           "kollaglue/centos-rdo-zaqar",
                           "kollaglue/fedora-rdo-base",
                           "kollaglue/centos-rdo-rhel-osp-base"]

        results = eval(out.splitlines()[-1])

        for image, result in results.iteritems():
            if image in excluded_images:
                self.assertEqual(result, 'fail',
                                 'expected failed image: %s' % image)
            else:
                self.assertNotEqual(result, 'fail',
                                    'unexpected failed image: %s' % image)
                print out
