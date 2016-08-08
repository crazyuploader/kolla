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

import sys

import jinja2
from oslo_config import cfg

CONF = cfg.CONF
opts = [
    cfg.StrOpt('template-file', required=True,
               help='Template file to check')
]
CONF.register_cli_opts(opts)


def validate(template_file):
    try:
        with open(template_file) as fp:
            template = jinja2.Template(fp.read())
    except jinja2.exceptions.TemplateSyntaxError:
        raise

if __name__ == "__main__":
    CONF(project="validate-jinja2-template")

    try:
        validate(CONF.template_file)
    except jinja2.exceptions.TemplateSyntaxError as e:
        print("syntax error in template file %s: %s" % (CONF.template_file, e))
        sys.exit(1)
