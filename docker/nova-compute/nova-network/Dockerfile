FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%nova-base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

RUN yum -y install openstack-nova-network bridge-utils initscripts && yum clean all

COPY ./config-nova-network.sh /opt/kolla/
COPY ./start.sh /

CMD ["/start.sh"]
