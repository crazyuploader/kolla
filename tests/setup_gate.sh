#!/bin/bash

set -o xtrace
set -o errexit

distro=$(awk '{print tolower($1); exit}' /etc/issue)

exec setup_${distro}.sh

