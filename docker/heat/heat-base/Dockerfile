FROM kollaglue/fedora-rdo-base
MAINTAINER Steven Dake <sdake@redhat.com>

RUN yum -y install dnf dnf-plugins-core; yum clean all
RUN dnf copr enable -y larsks/crux
RUN yum -y install \
	openstack-utils \
	openstack-heat-api \
	openstack-heat-api-cfn \
	openstack-heat-engine \
	python-keystoneclient \
	crux \
	; yum clean all

#RUN mkdir /opt/heat
#COPY config-heat.sh /opt/heat/config-heat.sh
