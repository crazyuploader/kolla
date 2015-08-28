FROM centos
MAINTAINER Kolla Project (https://launchpad.net/kolla)

RUN echo "[mariadb]" > /etc/yum.repos.d/MariaDB.repo && \
    echo "name = MariaDB" >> /etc/yum.repos.d/MariaDB.repo && \
    echo "baseurl = http://yum.mariadb.org/10.0/centos7-amd64" >> /etc/yum.repos.d/MariaDB.repo && \
    echo "gpgkey=https://yum.mariadb.org/RPM-GPG-KEY-MariaDB" >> /etc/yum.repos.d/MariaDB.repo && \
    echo "gpgcheck=1" >> /etc/yum.repos.d/MariaDB.repo

RUN yum install -y http://www.percona.com/redir/downloads/percona-release/redhat/0.1-3/percona-release-0.1-3.noarch.rpm \
    && sed -i 's|$releasever|centos/latest|g' /etc/yum.repos.d/percona-release.repo

# Dependencies required for building/installing source components
RUN install -y \
    epel-release \
    gcc \
    gcc-c++ \
    git \
    libffi-devel \
    libxml2-devel \
    libxslt-devel \
    mariadb-libs \
    mariadb-devel \
    mysql-devel \
    MySQL-python \
    openldap-devel \
    openssl \
    openssl-devel \
    postgresql \
    postgresql-devel \
    python-devel \
    python-oslo-policy \
    sqlite-devel \
    tar \
  && yum clean all

RUN curl https://bootstrap.pypa.io/get-pip.py -o get-pip.py \
    && python get-pip.py \
    && rm get-pip.py

RUN pip install --upgrade \
    cachetools \
    crudini \
    pip \
    tox

COPY kolla-common.sh /opt/kolla/
