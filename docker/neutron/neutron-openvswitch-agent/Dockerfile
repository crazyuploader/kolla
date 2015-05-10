FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%neutron-base
MAINTAINER Kolla Project (https://launchpad.net/kolla)

# Install required packages
RUN yum install -y openstack-neutron-openvswitch \
        openvswitch \
        && yum clean all

# Add config scripts
COPY ./check.sh /check.sh

COPY ./config-sudoers.sh /opt/kolla/config-sudoers.sh

# Add check scripts 
COPY  ./start.sh /start.sh

CMD ["/start.sh"]
