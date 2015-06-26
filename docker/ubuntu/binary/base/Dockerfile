FROM ubuntu:trusty
MAINTAINER Kolla Project (https://launchpad.net/kolla)

RUN apt-get update \
    && apt-get install -y software-properties-common \
    && apt-get clean \
    && add-apt-repository cloud-archive:kilo \
    && apt-get update \
    && apt-get install -y \
        crudini \
        openssl \
    && apt-get clean

RUN mkdir -p /opt/kolla
COPY service_hosts.sh kolla-common.sh /opt/kolla/
