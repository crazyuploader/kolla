#!/bin/bash

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    chown -R ironic: /tftpboot
    for pxe_file in /var/lib/tftpboot/pxelinux.0 /var/lib/tftpboot/chain.c32 /usr/lib/syslinux/pxelinux.0 \
                    /usr/lib/syslinux/chain.c32 /usr/lib/PXELINUX/pxelinux.0 \
                    /usr/lib/syslinux/modules/bios/chain.c32 /usr/lib/syslinux/modules/bios/ldlinux.c32; do
        if [[ -e "$pxe_file" ]]; then
            cp "$pxe_file" /tftpboot
        fi
    done
    if [[ "${KOLLA_BASE_DISTRO}" =~ centos|oraclelinux|rhel ]];then
        mkdir -p /tftpboot/EFI/centos
        cp /boot/efi/EFI/centos/shim.efi /tftpboot/bootx64.efi
        cp /boot/efi/EFI/centos/grubx64.efi /tftpboot/grubx64.efi
cat << EOF > /tftpboot/EFI/centos/grub.cfg
set default=master
set timeout=5
set hidden_timeout_quiet=false
menuentry "master"  {
configfile /tftpboot/\$net_default_ip.conf
}
EOF
    elif [[ "${KOLLA_BASE_DISTRO}" =~ debian|ubuntu ]];then
        mkdir -p /tftpboot/grub
        cp /usr/lib/shim/shim.efi.signed /tftpboot/bootx64.efi
        cp /usr/lib/grub/x86_64-efi-signed/grubnetx64.efi.signed /tftpboot/grubx64.efi
cat << EOF > /tftpboot/grub/grub.cfg
set default=master
set timeout=5
set hidden_timeout_quiet=false
menuentry "master"  {
configfile /tftpboot/\$net_default_ip.conf
}
EOF
    fi
    exit 0
fi

# NOTE(pbourke): httpd will not clean up after itself in some cases which
# results in the container not being able to restart. (bug #1489676, 1557036)
if [[ "${KOLLA_BASE_DISTRO}" =~ debian|ubuntu ]]; then
    # Loading Apache2 ENV variables
    . /etc/apache2/envvars
    rm -rf /var/run/apache2/*
else
    rm -rf /var/run/httpd/* /run/httpd/* /tmp/httpd*
fi
