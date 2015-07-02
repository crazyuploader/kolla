FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

ADD ./keystone.tar /
RUN ln -s /keystone-* /keystone

RUN cd /keystone \
    && pip install -r requirements.txt \
    && pip install /keystone \
    && mkdir /etc/keystone /var/log/keystone \
    && cp /keystone/etc/keystone.conf.sample /etc/keystone/ \
    && cp -r /keystone/etc/* /etc/keystone/

COPY start.sh check.sh /
COPY config-internal.sh config-external.sh /opt/kolla/

CMD ["/start.sh"]
