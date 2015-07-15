FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

RUN yum -y install openstack-utils openstack-swift && yum clean all

COPY config-swift.sh build-swift-ring.py /opt/kolla/

# These will come after we sort out start time config
RUN mkdir /opt/swift

RUN /opt/kolla/config-swift.sh /opt/swift/config-swift.sh
