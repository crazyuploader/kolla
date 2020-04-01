#!/bin/bash

docker login -u zhaoshuaiabc -p justfortest

for img in $(docker images  --format '{{ .Repository }}:{{ .Tag }}' | grep kolla )
do
    docker tag $img zhaoshuaiabc${img: 5}
    docker push zhaoshuaiabc${img: 5}
done

