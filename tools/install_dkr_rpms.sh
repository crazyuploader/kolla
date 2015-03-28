#!/bin/bash

REQVERSION=1.6.0
trap clean_up SIGINT

. /etc/os-release

function clean_up {
    echo 'Ctrl-C detected'
    if [ -v TMPDIR ]; then
        echo $TMPDIR
        rm -rf $TMPDIR
    fi

    exit
}

docker_ver=$(rpm -q --queryformat '%{version}' docker)
if [ $? -ne 0 ]; then
    docker_ver=$(rpm -q --queryformat '%{version}' docker-io)
fi

if [ $? -ne 0 ]; then
    echo "Docker needs installing, will do so"
else
    minversion=$(printf "$REQVERSION\n$docker_ver\n" | sort -V | head -n 1)

    if [ "$minversion" == "$REQVERSION" ]; then
        echo "Docker version $docker_ver is >= $REQVERSION, nothing to do!"
        exit 0
    else
        echo "Upgrading docker since $docker_ver < $REQVERSION"
        sudo systemctl stop docker
        sudo yum -y erase docker
    fi
fi

i=0
# koji download (and yum) aren't 100% reliable
while [ $i -lt 5 ]; do
    # this check may eventually be able to be changed to 20, during testing
    # not all mirrors appeared to have the latest packages
    if [ $VERSION_ID -gt 21 ]; then
        sudo yum install -y docker
    else
        # http://koji.fedoraproject.org/koji/buildinfo?buildID=628929
        sudo yum install -y koji
        TMPDIR=$(mktemp -d)
        pushd $TMPDIR
        koji download-build 628929

        sudo yum -y localinstall *.rpm
        rm -rf $TMPDIR
        unset TMPDIR
        popd
    fi

    sudo systemctl start docker
    if [ $? -eq 0 ]; then
        # lazy checking, but this will pass if everything else did
        break
    fi
done

echo "Docker installed and started using required version"
