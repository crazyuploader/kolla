#! /bin/bash

docker run -it --net="host" -v=/etc/kolla/consul/:/opt/kolla/consul/:ro \
          operator.local:5000/master/centos-binary-consul bash
