FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%magnum-base
MAINTAINER Kolla Project (https://launchpad.net/kolla)

RUN yum -y install \
    openstack-magnum-conductor \
    kubernetes \
    && yum clean all

ADD ./start.sh /start.sh
CMD ["/start.sh"]
