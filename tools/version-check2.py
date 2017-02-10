#!/usr/bin/env python2

RELEASE_REPO="https://github.com/openstack/releases"
TARGET="/tmp/releases"

TARBALLS_SITE = "https://tarballs.openstack.org/{project}/{project}-{tag}.tar.gz"
OPENSTACK_RELEASE='ocata'

SKIP_PRJECTS = {
        'rally': 'Rally is not managed by openstack/release project',
        'nova-novncproxy': 'nova-novncproxy is not managed by openstack/release project',
        'nova-spicehtml5proxy': 'nova-spicehtml5proxy is not managed by openstack/release project',
        'openstack-base': 'There is no tag for requirements project',
        'tempest': 'tempest is not managed by openstack/release project'
    }

import subprocess
import os
import yaml
from oslo_config import cfg
from kolla.common import config
import logging
import sys

import argparse

logging.basicConfig(level=logging.INFO)

LOG = logging.getLogger(__name__)

def update_releases_repo():
    if not os.path.exists(TARGET):
        subprocess.call(['git', 'clone', RELEASE_REPO, TARGET])
    else:
        subprocess.call(['git', '--git-dir', os.path.join(TARGET, '.git'), 'pull'])

def load_all_info(openstack_release):
    projects = {}
    for deliverable in os.listdir(os.path.join(TARGET,'deliverables', openstack_release)):
        if not deliverable.endswith('.yaml'):
            continue
        with open(os.path.join(TARGET, 'deliverables', openstack_release, deliverable)) as f:
            info = yaml.safe_load(f)
        if 'releases' in info and len(info['releases']) > 0:
            latest_release = info['releases'][-1]
            latest_version = latest_release['version']
            for project in latest_release['projects']:
                project_name = project['repo'].split('/')[-1]
                projects[project_name] = latest_version
                if 'tarball-base' in project:
                    projects[project['tarball-base']] = latest_version
    return projects


def get_project_info(project, openstack_release):
    filepath = os.path.join(TARGET, 'deliverables', openstack_release, project+'.yaml')
    with open(filepath) as f:
        project_info = yaml.safe_load(f)
    return project_info

def get_latest_tag(project, openstack_release):
    project_info = get_project_info(project, openstack_release)
    return project_info['releases'][-1]['version']

def format_tarballs_url(project, tag):
    return TARBALLS_SITE.format({"project": project,
                                 "tag": tag})

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--openstack-release', '-r', default=OPENSTACK_RELEASE)
    parser.add_argument('--include-independent', '-i', default=False, action='store_true')
    conf = parser.parse_args(sys.argv[1:])

    projects = load_all_info(openstack_release=conf.openstack_release)
    independents_projects = load_all_info(openstack_release='_independent')

    update_releases_repo()
    with open('kolla/common/config.py') as f:
        config_py = f.read()

    for key in sorted(config.SOURCES):
        independent_project = False
        value = config.SOURCES[key]
        if key in SKIP_PRJECTS:
            LOG.info('%s is skiped: %s', key, SKIP_PRJECTS[key])
            continue
        # get project name from location
        location = value['location']
        filename = os.path.basename(location)
        project_name, old_tag = filename.rsplit('-', 1)
        old_tag = old_tag.split('.tar.gz')[0]

        latest_tag = projects.get(project_name, None)
        if not latest_tag:
            latest_tag = independents_projects.get(project_name, None)
            if latest_tag:
                independent_project = True
            else:
                LOG.warn('Can not find %s project release', project_name)
                continue
        if latest_tag and old_tag != latest_tag:
            if independent_project and not conf.include_independent:
                LOG.warn('%s is an independent project, please update it manually. Possible need upgrade from %s to %s', project_name, old_tag, latest_tag)
                continue
            LOG.info('Update %s from %s to %s', project_name, old_tag, latest_tag)
            config_py = config_py.replace('{}-{}'.format(project_name, old_tag), '{}-{}'.format(project_name, latest_tag))
    with open('kolla/common/config.py', 'w') as f:
        f.write(config_py)
    
    
if __name__ == '__main__':
    main()
