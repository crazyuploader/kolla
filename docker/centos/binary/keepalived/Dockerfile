FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

RUN yum -y install keepalived hostname && yum clean all

ADD keepalived.conf /etc/keepalived/

COPY start.sh /start.sh

VOLUME [ "/lib/modules/" ]
CMD ["/start.sh"]
