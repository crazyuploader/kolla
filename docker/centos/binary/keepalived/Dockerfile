FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)


VOLUME [ "/lib/modules/" ]

# Install required packages
RUN yum -y install keepalived hostname && yum clean all

ADD keepalived.conf /etc/keepalived/

# Copy start-up script
ADD start.sh /start.sh

CMD ["/start.sh"]
