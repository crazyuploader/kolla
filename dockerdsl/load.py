#!/usr/bin/env python

import yaml

with open('dsl.yml') as f: data = yaml.load(f)

print 'FROM centos:7"

counter = 0
total_len = len(data['base']['centos']['all_packages'])
for value in data['base']['centos']['all_packages']:
    if counter == 0 and counter == total_len -1:
        print 'RUN yum -y install %s \\' % value
        print '    && yum clean all'
    elif counter == 0:
        print 'RUN yum -y install %s \\' % value
    elif counter == total_len - 1:
        print '        %s \\' % value
        print '    && yum clean all'
    else:
        print '        %s \\' % value
    counter += 1

counter = 0
total_len = len(data['base']['centos']['bin_packages'])
for value in data['base']['centos']['bin_packages']:
    if counter == 0 and counter == total_len -1:
        print 'RUN yum -y install %s && yum clean all' % value
    elif counter == 0:
        print 'RUN yum -y install %s \\' % value
    elif counter == total_len - 1:
        print '        %s' % value
    else:
        print '        %s \\' % value
    counter += 1

#counter = 0
#total_len = len(data['base']['centos']['src_packages'])
#for value in data['base']['centos']['src_packages']:
#    if counter == 0 and counter == total_len -1:
#        print 'RUN yum -y install %s' % value
#    elif counter == 0:
#        print 'RUN yum -y install %s \\' % value
#    elif counter == total_len - 1:
#        print '        %s' % value
#    else:
#        print '        %s \\' % value
#    counter += 1

copy = list()
env = list()
run = list()

# order by copy, env, then run.

# CentOS Native commands first

for value in data['base']['centos']['native_commands']:
    if value[:4] == 'COPY':
        copy.append(value)
    if value[:3] == 'ENV':
        env.append(value)
    if value[:3] == 'RUN':
        run.append(value)

# All native commands second

for value in data['base']['native_commands']:
    if value[:4] == 'COPY':
        copy.append(value)
    if value[:3] == 'ENV':
        env.append(value)
    if value[:3] == 'RUN':
        run.append(value)

for i in env:
    print i
for i in copy:
    print i

total_len = len(run)
counter = 0
for value in run:
    if counter == 0:
        print '%s \\' % value
    elif counter == total_len - 1:
        print '    && %s' % value[4:]
    else:
        print '    &&  %s \\' % value[4:]
    counter += 1
