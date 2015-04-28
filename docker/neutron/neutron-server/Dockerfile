FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%neutron-base
MAINTAINER Kolla Project (https://launchpad.net/kolla)

#Install required packages
RUN yum install -y openstack-neutron \
        python-neutronclient \
        which \
        && yum clean all

COPY ./start.sh ./check.sh /

CMD ["/start.sh"]
