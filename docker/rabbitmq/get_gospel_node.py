import json
import re
import subprocess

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
else:
    result = {
        'failed': False,
        'hostname': gospel_node,
        'changed': True
    }

print json.dumps(result)
