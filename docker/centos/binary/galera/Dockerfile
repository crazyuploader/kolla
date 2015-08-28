FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

RUN yum install -y \
      MariaDB-Galera-server \
      MariaDB-client \
      rsync \
      galera \
      socat \
      hostname \
      percona-xtrabackup \
      pv \
      tar \
      expect \
    && rm -rf /var/lib/mysql/*

COPY config-galera.sh /opt/kolla/config/
COPY config-external.sh /opt/kolla/
COPY start.sh /

CMD ["/start.sh"]
