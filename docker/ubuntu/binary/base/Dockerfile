FROM ubuntu:trusty
MAINTAINER Kolla Project (https://launchpad.net/kolla)

RUN apt-get update \
    && apt-get upgrade -y \
    && apt-get dist-upgrade -y \
    && apt-get clean

RUN apt-get install -y software-properties-common

RUN add-apt-repository cloud-archive:kilo

RUN apt-get update \
    && apt-get upgrade -y \
    && apt-get dist-upgrade -y \
    && apt-get clean

RUN apt-get install -y \
    crudini \
    openssl \
    && apt-get clean

RUN mkdir -p /opt/kolla
COPY service_hosts.sh kolla-common.sh /opt/kolla/
