FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%cinder-base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

# Install required packages
RUN yum install -y lvm2 scsi-target-utils && yum clean all

# Add start scripts
COPY start.sh start.sh
COPY volume-group-create.sh /opt/kolla/volume-group-create.sh 

# Start supervisor
CMD ["/start.sh"]
