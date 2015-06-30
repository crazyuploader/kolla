FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

RUN yum install -y \
    MySQL-python \
    git \
    python-pip \
    gcc \
    openssl-devel \
    libffi-devel \
  && yum clean all

RUN pip install --upgrade pip

ADD ./keystone.tar /keystone

RUN cd /keystone \
    && pip install -r requirements.txt \
    && python setup.py install \
    && mkdir /etc/keystone /var/log/keystone \
    && cp /keystone/etc/keystone.conf.sample /etc/keystone/ \
    && cp -r /keystone/etc/* /etc/keystone/

COPY ./start.sh ./check.sh /
CMD ["/start.sh"]
