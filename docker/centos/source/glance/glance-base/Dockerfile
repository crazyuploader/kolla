FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

ADD ./glance.tgz /

RUN yum install -y \
    gcc \
    git \
    MySQL-python \
    python-pip \
    && yum clean all 

RUN pip install -U setuptools oslo.i18n  && pip install --upgrade pyramid
RUN pip install -e /glance/
RUN mkdir /etc/glance/
RUN cp /glance/etc/glance-api.conf /etc/glance/glance-api.conf
RUN cp /glance/etc/glance-api-paste.ini /etc/glance/glance-api-paste.ini
RUN cp /glance/etc/glance-registry.conf /etc/glance/glance-registry.conf
RUN cp /glance/etc/glance-registry-paste.ini /etc/glance/glance-registry-paste.ini
RUN mkdir -p /opt/kolla
COPY config-glance.sh /opt/kolla/config-glance.sh
