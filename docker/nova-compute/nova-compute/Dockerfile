FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%nova-base
MAINTAINER Kolla Project (https://launchpad.net/kolla)

# nova-compute wants to install pam and it fails, causing the
# installation of nova-compute to fail.  Just remove it and replace
# with distro pam and reinstall it later.

RUN rpm -e --nodeps pam+noaudit
RUN yum -y install pam && yum clean all

RUN yum -y install openstack-nova-compute \
        sysfsutils && yum clean all

RUN rpm -e --nodeps pam
RUN yum -y install pam+noaudit && yum clean all

ADD config-nova-compute.sh /opt/kolla/config-nova-compute.sh

ADD ./start.sh /start.sh

VOLUME [ "/sys/fs/cgroup" ]

CMD ["/start.sh"]
