FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

# Install designate-api because of /etc/designate/policy.json, which is needed
# in all services. This is probably a packaging bug.
RUN yum install -y \
    openstack-designate-common \
    openstack-designate-api \
    MySQL-python \
    && yum clean all \
    && mkdir -p /opt/kolla

COPY config-designate.sh /opt/kolla/config-designate.sh
