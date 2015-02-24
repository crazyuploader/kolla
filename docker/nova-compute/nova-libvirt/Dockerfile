FROM kollaglue/fedora-rdo-nova-base
MAINTAINER Kolla Project (https://launchpad.net/kolla)

RUN yum -y install libvirtd libguestfs qemu-system-x86 \
        yum -y install libvirt-daemon-config-nwfilter; yum clean all

ADD libvirt-start.sh /opt/kolla/libvirt-start.sh

ADD ./start.sh /start.sh

VOLUME [ "/sys/fs/cgroup" ]
VOLUME [ "/var/lib/nova" ]
VOLUME [ "/var/lib/libvirt" ]
VOLUME [ "/run" ]

CMD ["/start.sh"]
