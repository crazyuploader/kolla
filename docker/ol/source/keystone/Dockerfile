FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

# Install crux
RUN git clone https://github.com/larsks/crux.git \
    && cd crux \
    && git checkout 7 \
    && pip install -r requirements.txt \
    && python setup.py install \
    && cd .. \
    && rm -rf crux

# Install keystone
RUN git clone https://github.com/openstack/keystone.git \
    && cd keystone \
    && git checkout 2015.1.0 \
    && pip install -r requirements.txt \
    && python setup.py install \
    && mkdir /var/log/keystone \
    && mkdir /etc/keystone \
    && cp etc/* /etc/keystone \
    && cp etc/keystone.conf.sample /etc/keystone/keystone.conf \
    && cd .. \
    && rm -rf keystone

# Add start-up and check scripts
ADD ./start.sh /start.sh
ADD ./check.sh /check.sh

# Run the Keystone start script
CMD ["/start.sh"]
