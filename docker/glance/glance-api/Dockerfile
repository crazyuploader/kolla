FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%glance-base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

VOLUME /var/lib/glance

COPY ./start.sh ./check.sh /

CMD ["/start.sh"]
