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

DOCUMENTATION = '''
---
module: string_extract
short_description: extract string matching regex
description:
     - re.search.group(0) is called with given input and pattern
options:
  input:
    description:
      - Input string for lookup
    required: True
    type: str
  pattern:
    description:
      - Regex pattern as described in python re library
    required: True
    type: str
author: Michal Jastrzebski
'''

EXAMPLES = '''
Extract bar from foobar:

- hosts: barfoo
  tasks:
    - name: Extract string
      merge_configs:
        input: "foobar"
        pattern: "(?<=foo)bar"
'''
