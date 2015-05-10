FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%openvswitch-base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

COPY ./ovs-ctl-vswitchd /ovs-ctl-vswitchd
ENTRYPOINT ["/ovs-ctl-vswitchd"]

CMD ["start"]
