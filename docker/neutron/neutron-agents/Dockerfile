FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%neutron-base:%%KOLLA_TAG%%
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

# Install required packages
RUN yum install -y openstack-neutron openstack-neutron-linuxbridge \
        net-tools \
    && yum clean all

# Copy scripts
COPY config-scripts/config-linuxbridge-agent.sh \
         config-scripts/config-dhcp-agent.sh \
         config-scripts/config-l3-agent.sh \
         config-scripts/config-metadata-agent.sh \
         check-scripts/check-linuxbridge-agent.sh \
         check-scripts/check-dhcp-agent.sh \
         check-scripts/check-l3-agent.sh \
         check-scripts/check-metadata-agent.sh \
         /opt/kolla/neutron/

COPY config-scripts/config-sudoers.sh /opt/kolla/

# This is needed to workaround a problem with the agents exiting if the
# file is not present.  This file really shouldn't need to be present and
# implies a configuration problem somewhere else in the code base, but
# we are out of time.
COPY fwaas_driver.ini /etc/neutron/

# Configure supervisord
RUN mkdir -p /var/log/supervisor/
COPY supervisord.conf /etc/

# Start supervisor
CMD ["/usr/bin/supervisord"]
