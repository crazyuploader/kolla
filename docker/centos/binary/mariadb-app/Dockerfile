FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

# Install packages
# TODO check if hostname pkg is needed.
RUN yum -y install mariadb \
    mariadb-server \
    MySQL-python \
    hostname \
    && yum clean all

ADD start.sh /start.sh

CMD ["/start.sh"]
