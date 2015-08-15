#!/bin/bash

set -o xtrace
set -o errexit

distro=$(awk '{print tolower($1); exit}' /etc/issue)

ls

ls tests

exec tests/setup_${distro}.sh
