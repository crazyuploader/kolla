FROM kollaglue/fedora-rdo-base
MAINTAINER Pradeep Kilambi <pkilambi@cisco.com>

RUN yum install -y openstack-ceilometer-compute python-ceilometerclient python-pecan

EXPOSE 8777

ADD ./start.sh /start.sh
CMD ["/start.sh"]
