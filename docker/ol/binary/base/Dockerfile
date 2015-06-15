FROM oraclelinux:7.1
MAINTAINER Kolla Project (https://launchpad.net/kolla)

# Update packages
RUN yum update -y && yum clean all

# Install python-pip
RUN curl https://bootstrap.pypa.io/get-pip.py -o get-pip.py \
    && python get-pip.py \
    && rm -f get-pip.py

# Install base packages
RUN yum install -y \
    MySQL-python \
    gcc \
    git \
    libffi-devel \
    mariadb \
    mariadb-libs \
    openssl \
    openssl-devel \
    python-devel \
    python-memcached

# Install base packages provided via pypi
RUN pip install \
    crudini

RUN mkdir -p /opt/kolla
COPY service_hosts.sh kolla-common.sh /opt/kolla/
