FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base
MAINTAINER Kolla Project (https://launchpad.net/kolla)

# libvirt in some way wants to install pam which conflicts with pam+noaudit
# causing the entire process of installing libvirt to fail
# Remove it and reinstall it later
RUN rpm -e --nodeps pam+noaudit
RUN yum -y install pam && yum clean all

RUN yum -y install libvirt-daemon \
        libguestfs \
        qemu-system-x86 \
        libvirt-daemon-driver-nwfilter \
        libvirt-daemon-config-nwfilter \
        libvirt-daemon-driver-lxc \
        && yum clean all

RUN rpm -e --nodeps pam
RUN yum -y install pam+noaudit && yum clean all

VOLUME [ "/sys/fs/cgroup" ]

ADD ./start.sh /start.sh

CMD ["/start.sh"]
