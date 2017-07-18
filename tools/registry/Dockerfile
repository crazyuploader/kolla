FROM registry:2

ARG base=centos
ARG type=source
ARG branch=master
ARG tarball_url=http://tarballs.openstack.org/kolla/images


RUN apk update && apk add docker python python-dev py-pip
RUN filename=$base-$type-registry-$branch.tar.gz && \
    wget -q -c -O "/$filename" "$tarball_url/$filename" && \
    mkdir /kolla-registry && \
    tar xzf "/$filename" -C /kolla-registry && \
    mv /kolla-registry/docker/registry/v2/repositories/lokolla /kolla-registry/docker/registry/v2/repositories/kolla
RUN pip install tqdm requests
COPY registry_mgmt.py /registry_mgmt.py
ENV REGISTRY_STORAGE_FILESYSTEM_ROOTDIRECTORY=/kolla-registry

