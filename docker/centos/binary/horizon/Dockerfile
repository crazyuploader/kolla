FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

RUN yum -y install \
    openstack-dashboard \
    httpd \
    httpd-mod-wsgi \
    && yum clean all \
    && chown -R apache:apache /usr/share/openstack-dashboard/static

# The chown is required because of this packaging bug:
# https://bugzilla.redhat.com/show_bug.cgi?id=1219006

RUN yum -y install \
    patch
COPY horizon-login.patch /opt/kolla/
RUN patch /usr/lib/python2.7/site-packages/openstack_auth/user.py < /opt/kolla/horizon-login.patch
ADD ./start.sh /start.sh
COPY config-internal.sh config-external.sh /opt/kolla/

CMD ["/start.sh"]
