#!/bin/bash

set -o xtrace
set -o errexit

distro=$(awk -F= '/^ID/ {print tolower($2); exit}' /etc/issue)

exec tests/setup_${distro}.sh
