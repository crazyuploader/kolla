FROM centos
MAINTAINER Kolla Project (https://launchpad.net/kolla)

# Dependencies required for building/installing source components
RUN yum install -y \
    gcc \
    git \
    libffi-devel \
    mariadb \
    MySQL-python \
    openssl \
    openssl-devel \
    python-devel \
    tar \
    libxml2-devel \
    libxslt-devel \
  && yum clean all

RUN curl https://bootstrap.pypa.io/get-pip.py -o get-pip.py \
    && python get-pip.py \
    && rm get-pip.py

RUN curl https://codeload.github.com/larsks/crux/tar.gz/7 -o crux.tar.gz \
    && tar -xf crux.tar.gz \
    && pip install -r /crux-7/requirements.txt \
    && pip install /crux-7 \
    && rm -rf crux.tar.gz /crux-7

RUN pip install --upgrade \
    cachetools \
    crudini \
    pip

RUN mkdir -p /opt/kolla
COPY service_hosts.sh kolla-common.sh /opt/kolla/
