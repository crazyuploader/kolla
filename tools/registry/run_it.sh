docker run --net=host -it --privileged -v /var/run/docker.sock:/var/run/docker.sock -v ~/.docker/config.json:/root/.docker/config.json kolla-registry:latest python /registry_mgmt.py /kolla-registry
