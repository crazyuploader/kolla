#!/usr/bin/env python3

import sys

tsv_path = sys.argv[-1]
log_path = '/var/log/kolla/fluentd/fluentd-tsv-logger.log'

# Append TSV contents to the log.
with open(tsv_path) as input:
    with open(log_path, 'a') as output:
        output.write(input.read())
