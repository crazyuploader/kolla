#!/usr/bin/env python3

# Copyright 2024 Michal Arbet (kevko)
#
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

import configparser
import logging
import os
import sys

# Unfortunately, it's not possible to modify the path to api-paste.ini for
# services listed below via the configuration file, so they are listed as
# immutable.
IMMUTABLE = ['barbican', 'glance']

logging.basicConfig(stream=sys.stdout,
                    format='%(asctime)s '
                           '[%(levelname)s] '
                           '%(message)s', level=logging.DEBUG)


def to_bool(value):
    if isinstance(value, str):
        if value.lower() in {"yes", "true", "1"}:
            return True
        elif value.lower() in {"no", "false", "0", ""}:
            return False
        else:
            return False
    else:
        return False


class CADFConfigurator:

    def __init__(self, service_name):
        self.config = configparser.ConfigParser()
        self.service = service_name.split('-')[0]
        self.prefix = f'{self.service}-' if self.service in IMMUTABLE else ''
        self.path = f"/etc/{self.service}/{self.prefix}api-paste.ini"

        try:
            self.config.read(self.path)
        except Exception as e:
            # Exit with success if unable to read the file to continue
            # with container startup
            logging.warning(f"Failed to read from {self.path}: {e}")
            sys.exit(0)

        self.apps = [i.replace('app:', '').replace('composite:', '')
                     for i in self.config.sections() if i.startswith('app:')
                     or i.startswith('composite:')]
        self.authtoken_filter = self._find_keystone_filter()
        self.ignore_req_list = None

    def write(self):
        try:
            with open(self.path, 'w') as configfile:
                self.config.write(configfile)
        except Exception as e:
            logging.error(f"Failed to write to {self.path}: {e}")
            sys.exit(0)

    def set_ignored_requests(self, reqs):
        if reqs:
            self.ignore_req_list = reqs

    def _find_keystone_filter(self):
        for section in self.config.sections():
            for key, value in self.config[section].items():
                if value == 'keystonemiddleware.auth_token:filter_factory':
                    return section.replace('filter:', '')

    def _add_audit_filter(self):
        self.config['filter:audit'] = {}
        self.config['filter:audit']['paste.filter_factory'] = \
            'keystonemiddleware.audit:filter_factory'
        self.config['filter:audit']['audit_map_file'] = \
            f'/etc/{self.service}/{self.service}_api_audit_map.conf'
        if self.ignore_req_list is not None:
            self.config['filter:audit']['ignore_req_list'] = (
                self.ignore_req_list)

    def _remove_audit_filter(self):
        self.config.remove_section('filter:audit')

    def turn_on_cadf(self):
        self._add_audit_filter()
        self._turn_cadf('on')

    def turn_off_cadf(self):
        self._remove_audit_filter()
        self._turn_cadf('off')

    def _turn_cadf(self, mode):
        for section in self.config.sections():
            for k, v in self.config[section].items():
                for app in self.apps:
                    if app == v.split()[-1] or app == v.split()[-1]:
                        if self.authtoken_filter in v:
                            val = v.split()
                            if mode == 'on':
                                logging.info(f"Add audit to {k}")
                                if 'audit' not in val:
                                    val.insert(len(val) - 1, 'audit')
                                    self.config.set(section, k, ' '.join(val))
                            if mode == 'off':
                                logging.info(f"Remove audit from {k}")
                                if 'audit' in val:
                                    val.pop(len(val) - 2)
                                    self.config.set(section, k, ' '.join(val))


if __name__ == "__main__":

    try:
        if 'KOLLA_SERVICE_NAME' not in os.environ:
            raise KeyError('KOLLA_SERVICE_NAME not defined')
        else:
            service_name = os.environ['KOLLA_SERVICE_NAME']

        if 'ENABLE_CADF' not in os.environ:
            raise KeyError('ENABLE_CADF not defined')
        else:
            enable_cadf = os.environ['ENABLE_CADF'].strip().lower()

        cadf_ignore_req_list = os.environ.get('CADF_IGNORE_REQ_LIST',
                                              '').strip()

        cadf_configurator = CADFConfigurator(service_name)

        if enable_cadf and to_bool(enable_cadf):
            cadf_configurator.set_ignored_requests(cadf_ignore_req_list)
            cadf_configurator.turn_on_cadf()
        else:
            cadf_configurator.turn_off_cadf()

        logging.info(f"Writing to {cadf_configurator.path}")
        cadf_configurator.write()

    except KeyError as e:
        logging.error(f"Missing environment variable: {e}")
        sys.exit(0)
