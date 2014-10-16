FROM kollaglue/fedora-rdo-base
MAINTAINER Ryan Hallisey <rhallise@redhat.com>

RUN yum -y install \
        openstack-nova-api \
        python-cinderclient && yum clean all

EXPOSE 8773 8774 8775

ADD ./start.sh /start.sh
ADD ./nova-config.sh ./nova-config.sh

CMD ["/start.sh"]
