#!/bin/bash

REAL_PATH=$(python -c "import os,sys;print(os.path.realpath('$0'))")
cd "$(dirname "$REAL_PATH")/.."

RES=0

generate_templates () {
    echo Generating templates for $distro
    tools/build.py --template-only --type binary --base $distro --work-dir=$tmpdir
}

check_for_errors () {
    local regex=$1
    # We don't care about kolla-toolbox image
    local ignore_list="kolla-toolbox $2"
    local ignore_path=()
    for image in $ignore_list; do
        ignore_path+=(-not -path "$tmpdir/docker/$image/*")
    done
    # Look for all rendered Dockerfile, minus the given ignore list
    find $tmpdir/docker -name Dockerfile \
        "${ignore_path[@]}" \
        -print0 | xargs -0 egrep --color "$regex"
    # NOTE(mandre) grep returns status code of 1 if the expression isn't found
    # xargs returns with status 123 when the command invocation returns with an
    # exit status 1-125, this is what we should be looking for as our "everything
    # is good" code.
    if [ $? -ne 123 ]; then
        RES=1
    fi
}

echo Looking for forbidden instructions in binary image templates

for distro in debian ubuntu centos rhel oraclelinux; do
    tmpdir=$(mktemp -d kolla-templates.XXXXXX --tmpdir)
    generate_templates
    check_for_errors "gem .*install"
    check_for_errors "pip .*install"
    check_for_errors "npm .*install"
    check_for_errors "git .*clone"
    check_for_errors "wget"
    # base and logstash images have valid curl invocations
    check_for_errors "curl .*(-o|--output) " "base logstash"
    rm -r $tmpdir
done

if [ $RES -eq 1 ]; then
    echo "ERROR Found forbidden instructions in binary image templates"
fi
exit $RES
