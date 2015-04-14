FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base
MAINTAINER Kolla Project (https://launchpad.net/kolla)

RUN yum -y install openstack-cinder lvm2 scsi-target-utils && yum clean all

COPY config-cinder.sh /opt/kolla/config-cinder.sh

