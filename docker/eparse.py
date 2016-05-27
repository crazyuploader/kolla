#!/usr/bin/env python

import os
import fnmatch
import yaml

class yml_parser(object):

    def __init__(self, root, distro_type, build_type, tag):
        self.build_type = build_type
        self.distro_type = distro_type
        self.root = root
        self.tag = tag
        self.yml_filename = None
        self.out_filename = None
        self.output = list()

    def parse_yum_repos(self, repo_data):
        for value in repo_data:
            if 'GPG-KEY' in value:
                if value[:4] == 'http':
                    gpg_key_name = value[value.rfind('/'):]
                    self.output.append('RUN curl %s -o /etc/pki/rpm-gpg%s' % (value, gpg_key_name))
                    self.output.append('RUN rpm --import /etc/pki/rpm-gpg%s' % gpg_key_name)
                else:
                    self.output.append('RUN rpm --import /etc/pki/rpm-gpg%s' % value)
            else:
                if value[:4] == 'http':
                    if value[len(value)-4:len(value)] == 'repo':
                        repo_name = value[value.rfind('/'):]
                        self.output.append('RUN curl %s -o /etc/yum.repos.d%s' % (value, repo_name))
                    else:
                        self.output.append('RUN yum install -y %s && yum clean all' % value)
                else:
                    self.output.append('COPY %s /etc/yum.repos.d/' % value)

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

    def parse_file(self, yml_filename):
        self.yml_filename = yml_filename
 
        print 'filename in %s' % self.input_file
        print 'filename out %s' % self.output_file
#        yml_filename = '%s %s %s %s' % (docker_dest, self.distro_type,
#            self.build_type, self.tag)
        with open(self.yml_filename) as f: self.yml_data = yaml.safe_load(f)
        for value in self.yml_data:
           self.input_file = yml_filename[:yml_filename.rfind('/')] + 'Dockerfile'
           else:
               self.output_file = yml_filename[:yml_filename.rfind('/')] + 'Dockerfile'
            if self.output[:]:
                del self.output[:]
            print 'filename %s' % self.dir_filename
            print 'out %s' % self.out_filename
#            if ('%s-base' % yml_filename[:self.file_name_index,self.tld_index)) in
            print 'out %s' % yml.filename[:self.file_name_index] + self.tld_index + '/Dockerfile'

            if 'parent' in self.yml_data[value][self.distro_type] and \
                self.yml_data[value][self.distro_type]['parent'] == 'centos:7':

                self.output.append('(FROM %s' % self.yml_data[value][self.distro_type]['parent'])
            else:
                self.output.append('FROM %s-%s-%s:%s' % \
                    (self.distro_type, self.build_type,
                     self.yml_data[value]['parent'], self.tag))

            self.all_commands = list()
            if 'all_commands' in self.yml_data[value]:
                self.all_commands = self.yml_data[value]['all_commands']
            self.bin_commands = list()
            if 'bin_commands' in self.yml_data[value]:
                self.bin_commands = self.yml_data[value]['bin_commands']
            self.src_commands = list()
            if 'src_commands' in self.yml_data[value]:
                self.src_commands = self.yml_data[value]['src_commands']
            self.parse_container(self.yml_data[value][self.distro_type],
                self.all_commands,
                self.bin_commands,
                self.src_commands)
            self.out_filename = self.out_filename + '/Dockerfile'
            print 'Writing Dockerfile to %s' % self.out_filename
            f = open('%s' % self.out_filename, 'w')
            for output_line in self.output:
                f.write('%s\n' % output_line)

    def parse_all(self):
        for root, dirs, files in os.walk("."):
            for items in fnmatch.filter(files, 'elemental.yml'):
                self.parse_file(os.path.abspath(os.path.join(root, 'elemental.yml')))

def main():
    parse = yml_parser('.', 'centos', 'binary', '3.0.0')
    parse.parse_all()

if __name__ == '__main__':
    main()
