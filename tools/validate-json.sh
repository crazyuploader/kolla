#!/bin/bash
set -ex

for f in $(find docker/ -type f -name '*.json');do
    python -m json.tool ${f} >/dev/null
done
