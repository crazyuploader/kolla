FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%neutron-base::%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

# Install required packages
RUN yum install -y openvswitch \
        && yum clean all

COPY ./ovs-lib  /ovs-lib
