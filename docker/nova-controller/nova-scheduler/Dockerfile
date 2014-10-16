FROM kollaglue/fedora-rdo-base
MAINTAINER Ryan Hallisey <rhallise@redhat.com>

RUN yum -y install \
        openstack-nova-scheduler && yum clean all

ADD ./start.sh /start.sh
ADD ./nova-config.sh /nova-config.sh

CMD ["/start.sh"]
