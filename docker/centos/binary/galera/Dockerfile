FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

RUN echo -e "[mariadb]\n"\
"name = MariaDB\n"\
"baseurl = http://yum.mariadb.org/10.0/centos7-amd64\n"\
"gpgkey=https://yum.mariadb.org/RPM-GPG-KEY-MariaDB\ngpgcheck=1" > /etc/yum.repos.d/MariaDB.repo \
&& yum install -y MariaDB-Galera-server MariaDB-client rsync galera socat hostname

COPY config-galera.sh /opt/kolla/config-galera.sh
COPY mysql-first-time.sql /tmp/mysql-first-time.sql
COPY start.sh /start.sh

CMD ["/start.sh"]
