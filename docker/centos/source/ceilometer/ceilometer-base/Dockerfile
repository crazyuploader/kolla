OM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

COPY ./ceilometer-*.tar /
RUN ln -s /ceilometer-* /ceilometer

RUN cd /ceilometer \
    && useradd --user-group ceilometer \
    && pip install -r requirements.txt \
    && pip install /ceilometer \
    && mkdir /etc/ceilometer /var/log/ceilometer \
    && cp -r /ceilometer/etc/* /etc/ceilometer/

COPY config-ceilometer.sh /opt/kolla/

CMD ["/start.sh"]
