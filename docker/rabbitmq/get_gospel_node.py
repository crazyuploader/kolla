#!/usr/bin/python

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

import json
import re
import subprocess
import traceback

result = ""

rabbit_status = subprocess.check_output(
    "rabbitmqctl eval 'rabbit_clusterer:status().'; exit 0",
    shell=True, stderr=subprocess.STDOUT)
pattern = "(?<=gospel).*"
try:
    gospel_node = re.search(
        "(?<=@)[a-zA-Z\-0-9]+",
        re.search("(?<=gospel).*", rabbit_status).group(0)
    ).group(0)
except AttributeError:
    result = {
        'failed': True,
        'error': rabbit_status,
        'changed': True
    }
except Exception as e:
    result = {
        'failed': True,
        'error': traceback.format_exc(),
        'changed': True
    }
else:
    result = {
        'failed': False,
        'hostname': gospel_node,
        'changed': False
    }

print(json.dumps(result))
