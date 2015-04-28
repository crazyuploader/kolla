FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%ceilometer-base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

RUN yum -y install openstack-ceilometer-compute python-ceilometerclient python-pecan \
    && yum clean all

COPY ./start.sh /

CMD ["/start.sh"]
