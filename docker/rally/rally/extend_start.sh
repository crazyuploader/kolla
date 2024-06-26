#!/bin/bash

mkdir -p /var/log/kolla/rally
mkdir -p /var/www/html/reports

if [ -e /etc/rally/rally.conf ]; then
    CONNECTION=$(grep '^connection\ *=' /etc/rally/rally.conf)
    RALLY_DB=$(echo ${CONNECTION} | sed -n 's/.*\/\([^?]*\)$/\1/p')
    RALLY_DB_USER=$(echo ${CONNECTION} | sed -n 's/.*\/\/\([^:]*\):.*/\1/p')
    RALLY_DB_PASS=$(echo ${CONNECTION} | sed -n 's/.*:\([^@]*\)@.*/\1/p')
fi

if [[ $(stat -c %a /var/log/kolla/rally) != "755" ]]; then
    chmod 755 /var/log/kolla/rally
fi

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    rally db ensure
    exit 0
fi

# Migrate database and exit if KOLLA_UPGRADE variable is set. This catches all cases
# of the KOLLA_UPGRADE variable being set, including empty.
if [[ "${!KOLLA_UPGRADE[@]}" ]]; then
    rally db upgrade
    exit 0
fi

function create_verifier {
    local sql_query="INSERT INTO \`verifiers\` (\`created_at\`, \`updated_at\`, \`uuid\`, \`name\`, \`description\`, \`type\`, \`platform\`, \`source\`, \`version\`, \`system_wide\`, \`status\`, \`extra_settings\`) VALUES (NOW(), NOW(), '00000000-0000-0000-0000-000000000000', 'tempest-verifier', NULL, 'tempest', 'openstack', '/tempest', 'master', 1, 'installed', NULL);"
    mysql -h ${KOLLA_INTERNAL_VIP} -u ${RALLY_DB_USER} -p${RALLY_DB_PASS} -D ${RALLY_DB} -e "${sql_query}"
    rally verify use-verifier --id 00000000-0000-0000-0000-000000000000
}

function verifier_exist {
    local sql_query="SELECT uuid FROM verifiers WHERE name = 'tempest-verifier';"
    local id=$(mysql -h ${KOLLA_INTERNAL_VIP} -u ${RALLY_DB_USER} -p${RALLY_DB_PASS} -D ${RALLY_DB} -se "${sql_query}")


    if [ "${id}" == "00000000-0000-0000-0000-000000000000" ]; then
        return 0
    else
        return 1
    fi
}


if [ -e "/etc/rally/deployment.yaml" ]; then
    if /usr/sbin/ip a | egrep -q "${KOLLA_INTERNAL_VIP}/|${KOLLA_EXTERNAL_VIP}/" || [ "$(echo "${RALLY_SSH_HOSTS}" | wc -w)" -eq 1 ]; then
        if ! rally deployment list | grep -q "kolla"; then
            echo "[i] Creating deployment kolla."
            rally deployment create --filename /etc/rally/deployment.yaml --name kolla
        else
            echo "[i] Deployment kolla already created."
        fi
        if ! verifier_exist; then
            create_verifier
        else
            echo "[i] Tempest verifier already created."
        fi
    fi
fi

if [ -e /etc/rally/tempest-verifier.conf ]; then
    rally deployment use kolla
    rally verify configure-verifier --extend /etc/rally/tempest-verifier.conf
    if [ -e /etc/rally/tempest-verifier-network.conf ]; then
        rally verify configure-verifier --extend /etc/rally/tempest-verifier-network.conf
    fi
fi

if [[ "${KOLLA_BASE_DISTRO}" =~ debian|ubuntu ]]; then
    USER="www-data"
    GROUP="rally"
    htpasswd -nbs ${RALLY_REPORTS_ADMIN} ${RALLY_REPORTS_PASS} > /etc/apache2/.htpasswd
else
    USER="apache"
    GROUP="rally"
    htpasswd -nbs ${RALLY_REPORTS_ADMIN} ${RALLY_REPORTS_PASS} > /etc/httpd/.htpasswd
    sed -i 's/^\([^#]\)/#\1/' /etc/httpd/conf.d/welcome.conf
fi

chown ${USER}:${GROUP} /var/www/html/reports
chmod 0770 /var/www/html/reports

. /usr/local/bin/kolla_httpd_setup
