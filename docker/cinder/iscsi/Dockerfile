FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base
MAINTAINER Kolla Project (https://launchpad.net/kolla)

RUN yum -y update; yum -y install iscsi-initiator-utils; yum clean all

ADD ./start.sh /start.sh

CMD ["/start.sh"]

