FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

RUN yum -y install openstack-dashboard httpd httpd-mod-wsgi && yum clean all

COPY ./start.sh /

CMD ["/start.sh"]
