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


import abc
import sys

import mock
from oslo_log import fixture as log_fixture
from oslo_log import log as logging
from oslotest import base
import six

from kolla.cmd import build

LOG = logging.getLogger(__name__)


@six.add_metaclass(abc.ABCMeta)
class BuildTest(base.BaseTestCase):
    excluded_images = abc.abstractproperty()

    def setUp(self):
        super(BuildTest, self).setUp()
        self.useFixture(log_fixture.SetLogLevel([__name__],
                                                logging.logging.INFO))
        self.build_args = [__name__, "--debug"]

    def runTest(self):
        with mock.patch.object(sys, 'argv', self.build_args):
            LOG.info("Running with args %s" % self.build_args)
            bad_results, good_results, unmatched_results = build.main()

        failures = 0
        for image, result in bad_results.iteritems():
            if image in self.excluded_images:
                if result is 'error':
                    continue
                failures = failures + 1
                LOG.warning(">>> Expected image '%s' to fail, please update"
                            " the excluded_images in source file above if the"
                            " image build has been fixed." % image)
            else:
                if result is not 'error':
                    continue
                failures = failures + 1
                LOG.critical(">>> Expected image '%s' to succeed!" % image)

        for image in unmatched_results.keys():
            failures = failures + 1
            LOG.critical(">>> Expected image '%s' to be matched!" % image)

        self.assertEqual(failures, 0, "%d failure(s) occurred" % failures)


class BuildTestBinary(BuildTest):
    excluded_images = ["gnocchi-base",
                       "murano-base",
                       "ironic-pxe",
                       "ironic-discoverd"]


class BuildTestSource(BuildTest):
    excluded_images = ["gnocchi-base",
                       "murano-base",
                       "ironic-pxe",
                       "ironic-discoverd"]


class BuildTestCentosBinary(BuildTestBinary):
    def setUp(self):
        super(BuildTestCentosBinary, self).setUp()
        self.build_args.extend(["--base", "centos",
                                "--type", "binary"])


class BuildTestCentosSource(BuildTestSource):
    def setUp(self):
        super(BuildTestCentosSource, self).setUp()
        self.build_args.extend(["--base", "centos",
                                "--type", "source"])


class BuildTestUbuntuSource(BuildTestSource):
    def setUp(self):
        super(BuildTestUbuntuSource, self).setUp()
        self.build_args.extend(["--base", "ubuntu",
                                "--type", "source"])
