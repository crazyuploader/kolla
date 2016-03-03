#!/usr/bin/python

# Copyright 2016 Intel corporation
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

import re

from ansible import utils
from ansible.runner.return_data import ReturnData


class ActionModule(object):
    TRANSFERS_FILES = False

    def __init__(self, runner):
        self.runner = runner

    def run(self, conn, tmp, module_name, module_args, inject,
            complex_args=None, **kwargs):

        args = utils.parse_kv(module_args)
        pattern = args.get('pattern')
        input = args.get('input')
        result = re.search(pattern, input)
        if not result:
            return ReturnData(conn=conn, result=dict(
                changed=True,
                result=""
            ))
        return ReturnData(conn=conn, result=dict(
            changed=True,
            result=result.group(0)
        ))
