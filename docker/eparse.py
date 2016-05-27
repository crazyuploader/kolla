#!/usr/bin/env python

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

import os
import yaml


class yml_parser(object):

    def __init__(self, yml_filename, distro, build_type, tag):
        self.distro = distro
        self.build_type = build_type
        self.tag = tag
        self.output = list()
        with open(yml_filename) as f:
            self.yml_data = yaml.safe_load(f)

    def parse_yum_repos(self, repo_data):
        for value in repo_data:
            if 'GPG-KEY' in value:
                if value[:4] == 'http':
                    gpg_key_name = value[value.rfind('/'):]
                    self.output.append(
                        'RUN curl %s -o /etc/pki/rpm-gpg%s' % (value,
                                                               gpg_key_name))
                    self.output.append(
                        'RUN rpm --import /etc/pki/rpm-gpg%s' % gpg_key_name)
                else:
                    self.output.append(
                        'RUN rpm --import /etc/pki/rpm-gpg%s' % value)
            else:
                if value[:4] == 'http':
                    if value[len(value)-4:len(value)] == 'repo':
                        repo_name = value[value.rfind('/'):]
                        self.output.append(
                            'RUN curl %s -o /etc/yum.repos.d%s' % (value,
                                                                   repo_name))
                    else:
                        self.output.append(
                            'RUN yum install -y %s && yum clean all' % value)
                else:
                    self.output.append(
                        'COPY %s /etc/yum.repos.d/' % value)

    def parse_rpm_packages(self, package_data):
        counter = 0
        total_len = len(package_data)
        for value in package_data:
            if counter == 0 and counter == total_len - 1:
                self.output.append('RUN yum -y install %s \\' % value)
                self.output.append('    && yum clean all')
            elif counter == 0:
                self.output.append('RUN yum -y install %s \\' % value)
            elif counter == total_len - 1:
                self.output.append('        %s \\' % value)
                self.output.append('    && yum clean all')
            else:
                self.output.append('        %s \\' % value)
            counter += 1

    def parse_commands(self, native_data):
        copy = list()
        env = list()
        run = list()
        for value in native_data:
            print('value is %s' % value)
            if len(value) > 3 and value[:4] == 'COPY':
                copy.append(value)
            if len(value) > 2 and value[:3] == 'ENV':
                env.append(value)
            if len(value) > 2 and value[:3] == 'RUN':
                run.append(value)

        for i in env:
            self.output.append(i)
        for i in copy:
            self.output.append(i)

        total_len = len(run)
        counter = 0
        for value in run:
            if counter == total_len - 1:
                self.output.append('    && %s' % value[4:])
            elif counter == 0:
                self.output.append('%s \\' % value)
            else:
                self.output.append('    &&  %s \\' % value[4:])
            counter += 1

    def parse_container(self, container_data, all_common, bin_common,
                        src_common):

        if 'repos' in container_data:
            self.parse_yum_repos(container_data['repos'])
        if 'all_packages' in container_data:
            self.parse_rpm_packages(container_data['all_packages'])
        if self.build_type is 'binary':
            if 'bin_packages' in container_data:
                self.parse_rpm_packages(container_data['bin_packages'])
        else:
            if 'src_packages' in container_data:
                self.parse_rpm_packages(container_data['src_packages'])
        if 'all_commands' in container_data:
            self.parse_commands(container_data['all_commands'])
        if self.build_type is 'binary':
            if 'bin_commnads' in container_data:
                self.parse_commands(container_data['bin_commands'])
        else:
            if 'src_commands' in container_data:
                self.parse_commands(container_data['src_commands'])
        self.parse_commands(all_common)
        self.parse_commands(bin_common)
        self.parse_commands(src_common)

    def parse_and_output(self):
        for value in self.yml_data:
            if self.output[:]:
                del self.output[:]
            if ('parent' in self.yml_data[value][self.distro] and
                    self.yml_data[value][self.distro]['parent'] == 'centos:7'):

                    parent_string = self.yml_data[value][self.distro]['parent']
                    self.output.append('FROM %s' % parent_string)
            else:
                self.output.append(
                    'FROM %s-%s-%s:%s' % (
                        self.distro, self.build_type,
                        self.yml_data[value]['parent'], self.tag))

            self.all_commands = list()
            print('common command %s' % self.yml_data[value])
            if 'all_commands' in self.yml_data[value]:
                self.all_commands = self.yml_data[value]['all_commands']
            self.bin_commands = list()
            if 'bin_commands' in self.yml_data[value]:
                self.bin_commands = self.yml_data[value]['bin_commands']
            self.src_commands = list()
            if 'src_commands' in self.yml_data[value]:
                self.src_commands = self.yml_data[value]['src_commands']
            print('%s - %s - %s'
                  % (self.all_commands, self.bin_commands, self.src_commands))
            self.parse_container(
                self.yml_data[value][self.distro],
                self.all_commands,
                self.bin_commands,
                self.src_commands)
            print('Writing Dockerfile in %s/Dockerfile' %
                  self.yml_data[value]['root'])
            f = open('%s/Dockerfile' % self.yml_data[value]['root'], 'w')
            for output_line in self.output:
                f.write('%s\n' % output_line)


def main():
    for root, dirs, files in os.walk("."):
        for file in files:
            if file == "elemental.yml":
                parse = yml_parser(
                    os.path.join(root, file), 'centos', 'binary', '3.0.0')
                parse.parse_and_output()

if __name__ == '__main__':
    main()
