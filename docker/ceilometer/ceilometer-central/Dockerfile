FROM kollaglue/fedora-rdo-ceilometer-base
MAINTAINER Pradeep Kilambi <pkilambi@cisco.com>

RUN yum install -y openstack-ceilometer-central && yum clean all

EXPOSE 8777

ADD ./start.sh /start.sh
CMD ["/start.sh"]
