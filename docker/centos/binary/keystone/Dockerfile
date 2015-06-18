FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base
MAINTAINER Kolla Project (https://launchpad.net/kolla)

COPY ./keystone.tgz /keystone.tgz
RUN yum install python-pip && yum clean all
RUN yum install tar
RUN tar xvzf keystone.tgz
RUN cd /keystone && pip install -e .
# Add start-up and check scripts
COPY ./start.sh /start.sh
COPY ./check.sh /check.sh
# Run the Keystone start script
CMD ["/start.sh"]
