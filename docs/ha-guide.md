High availablility in Kolla
===========================

# Keepalived

To deploy keepalived container you have to specify these environment variables:

    KEEPALIVED_HOST_PRIORITIES=hosntame1:priority1,hostname2:priority2 - This is mapping of hostname and priority for keepalived. Priority *has to be unique* across cluser and it is and INT value. Alive host with highest priority will be master.
    PUBLIC_IP - This will be floating ip. It should be reserved IP which should not be used anywhere else.
    PUBLIC_INTERFACE - this points out to an interface in your management network. Floating IP will be placed on this interface.