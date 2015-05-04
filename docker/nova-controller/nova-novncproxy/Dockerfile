FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%nova-base
MAINTAINER Kolla Project (https://launchpad.net/kolla)

RUN yum -y install novnc openstack-nova-novncproxy openstack-nova-console && \
	yum clean all && \
	easy_install supervisor && \
	pip install supervisor-stdout

ADD start-nova-consoleauth.sh /opt/kolla/
ADD start-nova-novncproxy.sh /opt/kolla/

RUN mkdir -p /var/log/supervisor/
ADD supervisord.conf /etc/

CMD ["/usr/bin/supervisord"]
