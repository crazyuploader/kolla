FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

RUN yum -y install \
        rsyslog \
    && yum clean all

COPY config-external.sh /opt/kolla/
COPY start.sh /

# Run the Keystone start script
CMD ["/start.sh"]
