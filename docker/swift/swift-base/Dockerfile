FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

RUN yum -y install openstack-utils openstack-swift && yum clean all

# These will come after we sort out start time config
COPY ./config-swift.sh /opt/swift/
