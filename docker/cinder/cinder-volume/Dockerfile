FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%cinder-base
MAINTAINER Kolla Project (https://launchpad.net/kolla)

RUN yum -y install sed grep && yum clean all

ADD ./start.sh /start.sh

CMD ["/start.sh"]
