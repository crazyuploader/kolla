FROM %%KOLLA_NAMESPACE%%/%%KOLLA_PREFIX%%openvswitch-base:%%KOLLA_TAG%%
MAINTAINER Kolla Project (https://launchpad.net/kolla)

COPY ./ovs-ctl-db /ovs-ctl-db
ENTRYPOINT ["/ovs-ctl-db"]

CMD ["start","--system-id=random"]
