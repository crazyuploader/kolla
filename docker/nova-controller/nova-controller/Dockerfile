FROM kollaglue/fedora-rdo-base
MAINTAINER Ryan Hallisey <rhallisey@redhat.com>

RUN yum -y install openstack-nova-common \
     python-keystoneclient \
     python-nova && yum clean all

EXPOSE 8773 8774 8775

ADD ./start.sh /start.sh
CMD ["/start.sh"]
