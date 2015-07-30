FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

ADD ./networking-arista.tar /
RUN ln -s /networking_arista-* /networking-arista

RUN mkdir -p /usr/lib/python2.7/site-packages/neutron/plugins /etc/neutron/plugins \
    && cp -r /networking-arista/networking_arista \
        /usr/lib/python2.7/site-packages/neutron/plugins/networking-arista \
    && cp -r /networking-arista/etc \
        /etc/neutron/plugins/networking-arista \
    && rm -rf /networking-arista

VOLUME [ "/usr/lib/python2.7/site-packages/neutron/plugins/networking-arista" ]
VOLUME [ "/etc/neutron/plugins/networking-arista" ]

CMD ["/bin/true"]
