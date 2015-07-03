FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

RUN mkdir -p /opt/kolla
COPY config-ceilometer.sh /opt/kolla/config-ceilometer.sh
COPY config-internal.sh config-external.sh /opt/kolla/
