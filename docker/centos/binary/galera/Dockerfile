FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla) 

# Install packages
RUN echo -e "[mariadb]\n"\
"name = MariaDB\n"\
"baseurl = http://yum.mariadb.org/10.0/centos7-amd64\n"\
"gpgkey=https://yum.mariadb.org/RPM-GPG-KEY-MariaDB\ngpgcheck=1" > /etc/yum.repos.d/MariaDB.repo
RUN yum install -y MariaDB-Galera-server MariaDB-client rsync galera socat hostname

# Add galera configuration scripts
ADD config-galera.sh /opt/kolla/config-galera.sh
ADD start.sh /start.sh

# start galera
CMD ["/start.sh"]
