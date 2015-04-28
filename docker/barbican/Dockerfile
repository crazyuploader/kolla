FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base
MAINTAINER Kolla Project (https://launchpad.net/kolla)

# Install required packages
RUN yum install -y gcc Cython sqlite-devel mysql-devel libffi-devel && yum clean all

# use the Barbican Juno version
# setting this as environment variable also keeps pbr version checking happy
# TODO: when the Barbican rpm from cloudkeep.io is usable,
# switch to using that instead
ENV PBR_VERSION 2014.2

# Get and extract the Barbican tar ball
RUN curl -L -o /barbican-$PBR_VERSION.tar.gz https://github.com/openstack/barbican/archive/$PBR_VERSION.tar.gz \
        && tar -xzf barbican-$PBR_VERSION.tar.gz \
        # Install Barbican requirements
        && pip install -r barbican-$PBR_VERSION/requirements.txt \
        && pip install MySQL-python uwsgi \
        # Install Barbican
        && cd barbican-$PBR_VERSION && python setup.py install \
        # Configure Barbican
        && mkdir -p /etc/barbican /var/log/barbican \
        && cp -r /barbican-$PBR_VERSION/etc/barbican/* /etc/barbican \
        # Cleanup files not required anymore
        && rm -rf /barbican-$PBR_VERSION /barbican-$PBR_VERSION.tar.gz

COPY ./start.sh /

CMD ["/start.sh"]
