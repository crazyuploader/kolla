FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

RUN yum -y install openstack-neutron \
                   openstack-neutron-ml2 \
                   python-neutron-client \
                   openvswitch \
                   && yum clean all

COPY debug.filters dhcp.filters ebtables.filters ipset-firewall.filters iptables-firewall.filters /etc/neutron/rootwrap.d/

COPY config-neutron.sh config-sudoers.sh /opt/kolla/
