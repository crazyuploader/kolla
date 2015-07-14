FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

ADD ./glance.tar /

RUN pip install -U setuptools oslo.i18n  && pip install --upgrade pyramid

RUN cd /glance \
    && pip install -r requirements.txt \
    && python setup.py install \
    && mkdir /etc/glance /var/log/glance \
    && cp /glance/etc/glance-*  /etc/glance/  \
    && touch /var/log/glance/manage.log

COPY config-glance.sh /opt/kolla/config-glance.sh
