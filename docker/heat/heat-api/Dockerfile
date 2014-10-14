FROM kollaglue/fedora-rdo-heat-base
MAINTAINER James Labocki <jlabocki@redhat.com>

# TODO: configure cfn and cloudwatch
RUN yum -y install \
    openstack-heat-api \
    python-keystoneclient \
    ; yum clean all

ADD ./start.sh /start.sh
ADD ./check.sh /check.sh

CMD ["/start.sh"]
