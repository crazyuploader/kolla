FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

#Install required packages
RUN yum -y install openstack-keystone \
        python-keystoneclient \
        httpd \
        mod_wsgi \
        && yum clean all

RUN mkdir -p /var/www/cgi-bin/keystone
RUN curl http://git.openstack.org/cgit/openstack/keystone/plain/httpd/keystone.py?h=stable/kilo | tee /var/www/cgi-bin/keystone/main /var/www/cgi-bin/keystone/admin
RUN chown -R keystone:keystone /var/www/cgi-bin/keystone
RUN chmod 755 /var/www/cgi-bin/keystone/*

# Add start-up and check scripts
COPY ./wsgi-keystone.conf /etc/httpd/conf.d/
COPY ./start.sh /start.sh
COPY ./check.sh /check.sh

# Run the Keystone start script
CMD ["/start.sh"]
