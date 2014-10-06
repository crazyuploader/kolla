FROM kollaglue/fedora-rdo-nova-controller
MAINTAINER Ryan Hallisey <rhallisey@redhat.com>

RUN yum -y install \
        openstack-utils \
        openstack-nova-conductor \
        mariadb && yum clean all

ADD ./start.sh /start.sh
CMD ["/start.sh"]
