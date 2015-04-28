FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

# Install required packages
RUN yum -y install rabbitmq-server hostname \
    && yum clean all \
    # Run the management plugin
    && /usr/lib/rabbitmq/bin/rabbitmq-plugins enable rabbitmq_management

# Copy Rabbit conf files
COPY rabbitmq.config rabbitmq-env.conf /etc/rabbitmq/

# Copy start-up script
COPY start.sh /

# Start Rabbit through the start script
CMD ["/start.sh"]
