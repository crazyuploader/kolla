FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

ADD ./keystone.tgz /
RUN yum install -y  MySQL-python \
    git \
    python-pip \
    gcc \
    openssl-devel \
    deltarpm \
    libffi-devel \
    && yum clean all

RUN pip install --upgrade pip
RUN pip install cffi pycparser

RUN cd /keystone && pip install -e .
RUN useradd keystone
RUN mkdir /etc/keystone /var/log/keystone
RUN cp /keystone/config-generator/keystone.conf /etc/keystone/keystone.conf
RUN touch /var/log/keystone/keystone.log
RUN cp /keystone/etc/keystone-paste.ini /etc/keystone/
RUN cp /keystone/etc/policy.json /etc/keystone/policy.json

# Add start-up and check scripts
COPY ./start.sh ./check.sh /
# Run the Keystone start script
CMD ["/start.sh"]
