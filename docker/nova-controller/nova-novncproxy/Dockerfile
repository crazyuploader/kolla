FROM kollaglue/fedora-rdo-nova-base
MAINTAINER Ryan Hallisey <rhallise@redhat.com>

RUN yum -y install \
        novnc \
        openstack-nova-novncproxy && yum clean all

EXPOSE 6080

ADD ./start.sh /start.sh
CMD ["/start.sh"]
