FROM kollaglue/fedora-rdo-base
MAINTAINER Pradeep Kilambi <pkilambi@cisco.com>

RUN yum install -y mongodb-server mongodb

RUN yum install -y openstack-ceilometer-api openstack-ceilometer-collector \
    openstack-ceilometer-notification openstack-ceilometer-central openstack-ceilometer-alarm \
    python-ceilometerclient

EXPOSE 8777 27017

ADD ./start.sh /start.sh
CMD ["/start.sh"]
