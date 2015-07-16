FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

# use the Barbican Juno version
# setting this as environment variable also keeps pbr version checking happy
# TODO: when the Barbican rpm from cloudkeep.io is usable,
# switch to using that instead
# ENV PBR_VERSION 2014.2

ADD ./barbican.tar /
RUN ls -l
RUN ln -s /barbican-* /barbican

RUN cd /barbican \
    && useradd --user-group barbican \
    && pip install uwsgi \
    && pip install -r requirements.txt \
    && pip install /barbican \
    && mkdir /etc/barbican /var/log/barbican \
    && cp -r /barbican/etc/* /etc/barbican

COPY ./start.sh /start.sh
COPY config-internal.sh config-external.sh /opt/kolla/

CMD ["/start.sh"]
