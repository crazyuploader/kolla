FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

RUN yum -y install \
   rabbitmq-server \
   hostname && \
   yum clean all

RUN /usr/lib/rabbitmq/bin/rabbitmq-plugins enable rabbitmq_management

COPY rabbitmq.config rabbitmq-env.conf /etc/rabbitmq/
COPY config-rabbit.sh /opt/kolla/config-rabbit.sh
COPY start.sh /start.sh

CMD ["/start.sh"]
