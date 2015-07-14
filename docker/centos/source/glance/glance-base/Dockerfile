FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

ADD ./glance.tar /
RUN ln -s /glance-* /glance

RUN pip install -U oslo.i18n
RUN pip install -U pyramid

RUN cd /glance \
    && pip install -r requirements.txt \
    && pip install /glance \
    && mkdir /etc/glance /var/log/glance \
    && cp /glance/etc/glance-*  /etc/glance/

COPY config-glance.sh /opt/kolla/

