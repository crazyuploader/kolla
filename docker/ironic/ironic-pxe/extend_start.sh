#!/bin/bash


function prepare_pxe {
    chown -R ironic: /tftpboot

    if [[ "${ironic_arch}" =~ aarch64 ]]; then
        modules="boot chain configfile efinet ext2 fat gettext help hfsplus \
            loadenv lsefi normal part_gpt part_msdos read search search_fs_file \
            search_fs_uuidi search_label terminal terminfo tftp linux"

        if [[ "${KOLLA_BASE_DISTRO}" =~ debian|ubuntu ]]; then
            grub_mkimage=grub-mkimage
        elif [[ "${KOLLA_BASE_DISTRO}" =~ centos|rhel ]]; then
            grub_mkimage=grub2-mkimage
        fi

        $grub_mkimage -v -o /tftpboot/grubaa64.efi -O arm64-efi -p "grub" \
            $modules
    else
        for pxe_file in /usr/lib/PXELINUX/pxelinux.0 \
                        /usr/lib/syslinux/chain.c32 \
                        /usr/lib/syslinux/modules/bios/chain.c32 \
                        /usr/lib/syslinux/modules/bios/ldlinux.c32 \
                        /usr/lib/syslinux/pxelinux.0 \
                        /var/lib/tftpboot/chain.c32 \
                        /var/lib/tftpboot/pxelinux.0; do
            if [[ -e "$pxe_file" ]]; then
                cp "$pxe_file" /tftpboot
            fi
        done
    fi
}

function prepare_ipxe {
    if [[ "${KOLLA_BASE_DISTRO}" =~ debian|ubuntu ]]; then
        cp /usr/lib/ipxe/{undionly.kpxe,ipxe.efi} /tftpboot
    elif [[ "${KOLLA_BASE_DISTRO}" =~ centos|rhel ]]; then
        cp /usr/share/ipxe/{undionly.kpxe,ipxe*.efi} /tftpboot
    fi
}

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    prepare_pxe
    prepare_ipxe
    exit 0
fi

. /usr/local/bin/kolla_httpd_setup
