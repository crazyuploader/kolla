#!/usr/bin/env bash
#
# This script generates the minimal environment variable doc

# Move to top level directory
REAL_PATH=$(python -c "import os,sys;print os.path.realpath('$0')")
cd "$(dirname "$REAL_PATH")/.."

DOC=docs/minimal-environment-vars.md
DOCKERDIR="docker"
TOPDIR=$(git rev-parse --show-toplevel)
# BASE and TYPE can be hard coded to centos and rdo since the required vars will always be the same
BASE="centos"
TYPE="rdo"

function write_header {
    local header=$1
    # Capitalize headers
    header=$(echo "${header^}")
    echo -e "\n# $header\n" >> "$DOC"
}

function write_env_var {
    local env_var=$1
    if [ -z "$env_var" ]; then
        echo "" >> "$DOC"
    else
        env_var=$(echo ${env_var} | sed 's/=.*//')
        echo "    $env_var" >> "$DOC"
    fi
}

function find_vars {
    local img_dir=$1

    local vars=$(awk '/^\s*check_required_vars/,/([^\\]\s*$)/' $img_dir/start.sh)
    vars=$(echo "$vars" | sed 's/check_required_vars//' | sed 's/\\//g')

    if [ -z "$vars" ]; then
        echo "    None" >> "$DOC"
    else
        for v in $vars; do
            write_env_var $v
        done
    fi
}

cat > $DOC <<EOF
# Environment Variables

In order for each service to function, there is a minimum set of required variables that need to be plugged into the environment.  Below is the list of variables that is needed for each service to run in a minimal setting.
EOF

for start_script in $(find "${DOCKERDIR}/${BASE}/${TYPE}/" -name start.sh | sort -t / -k 4); do
    service_name=$(dirname $start_script | xargs basename)
    write_header $service_name
    find_vars $(dirname $start_script)
done
