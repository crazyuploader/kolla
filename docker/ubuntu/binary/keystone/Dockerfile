FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

RUN apt-get install -y \
    keystone \
    python-keystoneclient \
    && apt-get clean

COPY start.sh check.sh /

CMD ["/start.sh"]
