#!/bin/bash

source ~/virtualenv/python2.7/bin/activate
cat <<EOF > kolla-build.conf
[DEFAULT]
base = centos
install_type = source
push = false
threads = 8
push_threads = 1
#registry = localhost:4000
namespace = jeffrey4l
tag = master
maintainer = Jeffrey Zhang <zhang.lei.fly@gmail.com>
EOF
#python ./tools/build.py -p default --config-file kolla-build.conf
python ./tools/build.py --config-file kolla-build.conf ^base

docker images
docker system df
docker system df -v

echo "$DOCKER_PASSWORD" | docker login -u "$DOCKER_USERNAME" --password-stdin

docker images --format '{{.Repository}}:{{.Tag}}' | grep ^$DOCKER_USERNAME | xargs -i docker push {}
