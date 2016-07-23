#!/usr/bin/python

import sys
import requests
import json

def main():
  module = AnsibleModule(
    argument_spec = dict(
       influxdb_host=dict(required=True),
    )
  )

  host = module.params['influxdb_host']

  json_doc = {
    "name":      "influxdb",
    "type":      "influxdb",
    "url":       "http://" + host + ":8086",
    "access":    "proxy",
    "isDefault": True,
    "database":  "telegraf",
    "user":      "n/a",
    "password":  "n/a"
  }

  url = 'http://admin:admin@192.168.0.53:3000/api/datasources'
  data = json.dumps(json_doc)

  headers = {'Content-Type': 'application/json'}
  response = requests.post(url, data=data, headers=headers)
  body = json.loads(response.text)

  module.exit_json(changed=(response.status_code == 200), message=body['message'])

from ansible.module_utils.basic import *
if __name__ == '__main__':
    main()
