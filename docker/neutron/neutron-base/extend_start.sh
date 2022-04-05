#!/bin/bash

if [[ ! -d "/var/log/kolla/neutron" ]]; then
    mkdir -p /var/log/kolla/neutron
fi
if [[ $(stat -c %a /var/log/kolla/neutron) != "755" ]]; then
    chmod 755 /var/log/kolla/neutron
fi

# RHEL 9 release notes:
# Iptables-nft and ipset are now deprecated, which included the utilities,
# iptables, ip6tables, ebtables, and arptables. These are all replaced by the
# nftables framework.
if [[ ${KOLLA_BASE_DISTRO} != "centos" ]]; then
    if $UPDATE_ALTERNATIVES --display iptables; then
        # NOTE(yoctozepto): Kolla-Ansible does not always set KOLLA_LEGACY_IPTABLES;
        # the workaround below ensures it gets set to `false` in such cases to fix
        # this code under `set -o nounset`.
        KOLLA_LEGACY_IPTABLES=${KOLLA_LEGACY_IPTABLES-false}

        if [[ $KOLLA_LEGACY_IPTABLES == "true" ]]; then
            sudo $UPDATE_ALTERNATIVES --set iptables /usr/sbin/iptables-legacy
            sudo $UPDATE_ALTERNATIVES --set ip6tables /usr/sbin/ip6tables-legacy
        else
            sudo $UPDATE_ALTERNATIVES --auto iptables
            # NOTE(hrw): ip6tables looks like managed but is not
            # sudo $UPDATE_ALTERNATIVES --auto ip6tables
        fi
    fi
fi

. /usr/local/bin/kolla_neutron_extend_start
