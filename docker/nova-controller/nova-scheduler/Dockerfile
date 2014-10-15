FROM kollaglue/fedora-rdo-nova-controller
MAINTAINER Ryan Hallisey <rhallise@redhat.com>

RUN yum -y install \
        openstack-nova-scheduler && yum clean all

ADD ./start.sh /start.sh
ADD ./nova.conf /nova.conf

CMD ["/start.sh"]
