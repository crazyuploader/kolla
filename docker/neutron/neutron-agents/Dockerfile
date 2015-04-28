FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%neutron-base
MAINTAINER Kolla Project (https://launchpad.net/kolla)

# Install supervisor
RUN easy_install supervisor \
        # Install supervisor-stdout
        && pip install supervisor-stdout \
        # Install required packages
        && yum install -y openstack-neutron-linuxbridge net-tools \
        && yum clean all \
        # Configure supervisord
        && mkdir -p /var/log/supervisor

# Copy config and check scripts
COPY ./config-scripts/*.sh ./check-scripts/*.sh /opt/kolla/neutron/

COPY supervisord.conf /etc/

# Start supervisor
CMD ["/usr/bin/supervisord"]
