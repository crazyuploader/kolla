FROM centos:7

RUN yum -y install epel-release \
        yum-plugin-priorities \
        centos-release-ceph-hammer \
        centos-release-qemu-ev \
        yum-plugin-versionlock \
        sudo \
        lvm2 \
        scsi-target-utils \
        iscsi-initiator-utils \
        which \
    && yum clean all
RUN yum -y install python && yum clean all
ENV PS1="$(tput bold)($(printenv KOLLA_SERVICE_NAME))$(tput sgr0)[$(id -un)@$(hostname -s) $(pwd)]$"
COPY kolla_bashrc /tmp/
COPY versionlock.list /etc/yum/pluginconf.d/
COPY set_configs.py /usr/local/bin/kolla_set_configs
COPY start.sh /usr/local/bin/kolla_start
COPY sudoers /etc/sudoers
RUN cat /tmp/kolla_bashrc >> /etc/skel/.bashrc \
    &&  cat /tmp/kolla_bashrc >> /root/.bashrc \
    &&  cat /tmp/kolla_bashrc >> /etc/bashrc \
    &&  yum -y update \
    &&  yum clean all \
    &&  touch /usr/local/bin/kolla_extend_start \
    &&  chmod 755 /usr/local/bin/kolla_start /usr/local/bin/kolla_extend_start /usr/local/bin/kolla_set_configs \
    &&  chmod 440 /etc/sudoers \
    &&  groupadd kolla \
    && rm -f /tmp/kolla_bashrc
