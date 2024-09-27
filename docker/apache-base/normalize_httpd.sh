#!/bin/bash

set -e

# Configuration variables
APACHE_USER="www-kolla"
APACHE_GROUP="www-kolla"
APACHE_CONF=""
CONFDIR_PATH=""
BINARY_PATH=""

detect_distro() {
    if [[ -e /etc/debian_version ]]; then
        CONFDIR_PATH="/etc/apache2"
        BINARY_PATH="/usr/sbin/apache2"
        APACHE_CONF="/etc/apache2/apache2.conf"
    elif [[ -e /etc/redhat-release ]]; then
        CONFDIR_PATH="/etc/httpd"
        BINARY_PATH="/usr/sbin/httpd"
        APACHE_CONF="/etc/httpd/conf/httpd.conf"
    fi
}

modify_apache_conf() {
    CONF_DIR="/etc/kolla-apache"

    mkdir -p "${CONF_DIR}"
    cat << EOF >> "${APACHE_CONF}"

# Load config files in the kolla.conf.d directory, if any.
IncludeOptional kolla.conf.d/*.conf
EOF

    if [[ -e /etc/debian_version ]]; then
        sed -i '1iexport APACHE_CONFDIR=' "${CONFDIR_PATH}/envvars"
        sed -i 's/^Include ports.conf/#&/' "${APACHE_CONF}"
        sed -i "s/export APACHE_RUN_USER=www-data/export APACHE_RUN_USER=${APACHE_USER}/g" "${CONFDIR_PATH}/envvars"
        sed -i "s/export APACHE_RUN_GROUP=www-data/export APACHE_RUN_GROUP=${APACHE_GROUP}/g" "${CONFDIR_PATH}/envvars"
        install -d /var/run/apache2/
        a2enmod ssl
        a2dissite 000-default
        a2disconf other-vhosts-access-log
        rm -f /var/log/apache2/*
        chown -R www-kolla:kolla /var/lock/apache2
        chown -R www-kolla:kolla /var/run/apache2/
        chown -R root:kolla /var/log/apache2
        chmod 775 /var/lock/apache2
        chmod 775 /var/run/apache2
        chmod 775 /var/log/apache2
    elif [[ -e /etc/redhat-release ]]; then
        sed -i 's/^Listen 80/#&/' "${APACHE_CONF}"
        sed -i 's/^Listen 443/#&/' "${CONFDIR_PATH}/conf.d/ssl.conf"
        sed -i "s/User apache/User ${APACHE_USER}/g" "${APACHE_CONF}"
        sed -i "s/Group apache/Group ${APACHE_USER}/g" "${APACHE_CONF}"
        install -d /var/run/httpd/
        if ! grep -Rq 'LoadModule ssl_module .*mod_ssl.so' ${CONFDIR_PATH}/ 2>/dev/null; then
            echo "LoadModule ssl_module modules/mod_ssl.so" >> "${APACHE_CONF}"
        fi
    fi
    if ! grep -Riq '<Location /server-status>' "${CONFDIR_PATH}"; then
        cat << EOF >> "${APACHE_CONF}"

<Location "/server-status">
    SetHandler server-status
    Require local
</Location>
EOF
    fi


    ln -s "../kolla-apache2" "${CONFDIR_PATH}/kolla.conf.d"
}

create_binary_wrapper() {
    WRAPPER_PATH="/usr/local/bin/kolla-apache2"
    
    if [[ -e /etc/debian_version ]]; then
        ENVVARS=". ${CONFDIR_PATH}/envvars"
    else
        ENVVARS=""
    fi
    cat << EOF > "${WRAPPER_PATH}"
#!/bin/bash
${ENVVARS}
exec ${BINARY_PATH} "\$@"
EOF
    chmod 0755 "${WRAPPER_PATH}"
}

generate_locales() {
    # The default system locale with unicode support
    LANG=C.UTF-8

    # Override the default locale if configured
    if [[ -e /etc/debian_version ]]; then
        [ -f /etc/default/locale ] && . /etc/default/locale
    elif [[ -e /etc/redhat-release ]]; then
        [ -f /etc/locale.conf ] && . /etc/locale.conf
    fi
}

main() {
    detect_distro
    modify_apache_conf
    create_binary_wrapper
    generate_locales
}

main
