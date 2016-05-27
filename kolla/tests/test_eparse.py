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

from oslotest import base

from kolla import eparse


class ElementalParser(base.BaseTestCase):

    def setUp(self):
        super(ElementalParser, self).setUp()
        self.parser = eparse.ElementalParser('.', 'centos', 'binary', '3.0.0')

    def testParseYumRepos(self):
        """Test that two kinds of yum repos are parsed correctly"""
        repos = ['elasticsearch.yum.repo',
                 'http://trunk.rdoproject.org/centos7/delorean-deps.repo']
        expected = ['COPY elasticsearch.yum.repo /etc/yum.repos.d/',
                    'RUN curl http://trunk.rdoproject.org/centos7/'
                    'delorean-deps.repo -o '
                    '/etc/yum.repos.d/delorean-deps.repo']
        self.parser.parse_yum_repos(repos)
        self.assertEqual(self.parser.output, expected)

    def testBaseFromDirection(self):
        """Test that a top level image gets the correct FROM directive"""
        elemental = {'base': {'centos': {'parent': 'centos:7'}}}
        self.parser.parse(elemental)
        expected = ['FROM centos:7']
        self.assertEqual(self.parser.output, expected)
