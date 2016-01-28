#!/usr/bin/python

# Copyright 2015 Sam Yaple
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

import base64
from ConfigParser import ConfigParser
from cStringIO import StringIO
import os

from ansible.runner.return_data import ReturnData
from ansible import utils
from ansible.utils import template


class ActionModule(object):

    TRANSFERS_FILES = True

    def __init__(self, runner):
        self.runner = runner

    def read_config(self, source, inject, config):
        # Only use config if present
        if os.access(source, os.R_OK):
            # template the source data locally & get ready to transfer
            resultant = template.template_from_file(self.runner.basedir,
                                                    source, inject)

            # Read in new results and merge this with the existing config
            fakefile = StringIO(resultant)
            config.readfp(fakefile)
            fakefile.close()

    def run(self, conn, tmp, module_name, module_args, inject,
            complex_args=None, **kwargs):
        args = {}
        if complex_args:
            args.update(complex_args)
        args.update(utils.parse_kv(module_args))

        dest = args.get('dest')
        extra_vars = args.get('vars')
        sources = args.get('sources')

        if extra_vars:
            # Extend 'inject' args used in templating
            if isinstance(extra_vars, dict):
                inject.update(extra_vars)
            else:
                inject.update(utils.parse_kv(extra_vars))

        # Catch the case where sources is a str()
        if not isinstance(sources, list):
            sources = [sources]

        config = ConfigParser()

        for source in sources:
            # template the source string
            source = template.template(self.runner.basedir, source, inject)

            try:
                self.read_config(source, inject, config)
            except Exception as e:
                return ReturnData(conn=conn, comm_ok=False,
                                  result={'failed': True, 'msg': str(e)})

        # Dump configparser to string via an emulated file
        fakefile = StringIO()
        config.write(fakefile)
        # Template the file to fill out any variables
        content = template.template(self.runner.basedir, fakefile.getvalue(),
                                    inject)
        fakefile.close()

        local_cksum = utils.checksum_s(content)
        remote_cksum = self.runner._remote_checksum(conn, tmp, dest, inject)

        dest_contents = ''
        if self.runner.diff:
            dest_result = self.runner._execute_module(conn, tmp, 'slurp',
                                                      "path=%s" % dest,
                                                      inject=inject,
                                                      persist_files=True)
            if 'content' in dest_result.result:
                dest_contents = dest_result.result['content']
                if dest_result.result['encoding'] == 'base64':
                    dest_contents = base64.b64decode(dest_contents)
                else:
                    raise Exception("unknown encoding, failed: %{result}",
                                    {'result': dest_result.result})

        # Ship this content over to a new file for use with the copy module
        xfered = self.runner._transfer_str(conn, tmp, 'source', content)

        copy_module_args = dict(
            src=xfered,
            dest=dest,
            original_basename=os.path.basename(source),
            follow=True,
        )

        if self.runner.noop_on_check(inject) and (local_cksum != remote_cksum):
            # NOTE(qiuyu): setting `after_header` to dest as real source are
            # megered and generated from various sources
            return ReturnData(conn=conn, comm_ok=True,
                              result=dict(changed=True),
                              diff=dict(before_header=dest, after_header=dest,
                                        before=dest_contents, after=content))
        else:
            res = self.runner._execute_module(conn, tmp, 'copy', '',
                                              inject=inject,
                                              complex_args=copy_module_args)
            if res.result.get('changed', False):
                res.diff = dict(before_header=dest, after_header=dest,
                                before=dest_contents, after=content)
            return res
