FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%ceilometer-base
MAINTAINER Kolla Project (https://launchpad.net/kolla)

RUN yum install -y openstack-ceilometer-compute python-ceilometerclient python-pecan \
    && yum clean all

COPY ./start.sh /

CMD ["/start.sh"]
