FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

RUN yum -y install \
    hostname \
    keepalived \
&& yum clean all

COPY keepalived.conf /etc/keepalived/

COPY start.sh /start.sh
COPY check_alive.sh /check_alive.sh
CMD ["/start.sh"]
