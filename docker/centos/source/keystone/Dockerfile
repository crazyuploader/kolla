FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

# NOTE(pbourke): we can't use ADD here as it gives no control over what to name
# the extracted directory.
COPY ./keystone.tar /
RUN mkdir /keystone \
  && /bin/tar xf /keystone.tar -C /keystone --strip-components 1 \
  && rm /keystone.tar

RUN cd /keystone \
    && pip install -r requirements.txt \
    && python setup.py install \
    && mkdir /etc/keystone /var/log/keystone \
    && cp /keystone/etc/keystone.conf.sample /etc/keystone/ \
    && cp -r /keystone/etc/* /etc/keystone/

COPY ./start.sh ./check.sh /
CMD ["/start.sh"]
