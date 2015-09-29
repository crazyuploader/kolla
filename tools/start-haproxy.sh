#! /bin/bash

docker run --net host -it -v /etc/kolla/haproxy:/opt/kolla/config_files/ \
    --name haproxy-manual \
    --privileged=true \
    -e "KOLLA_CONFIG_STRATEGY=COPY_ONCE" \
    9.12.248.205:5000/hui/centos-binary-haproxy bash
