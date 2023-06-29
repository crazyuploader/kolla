#!/bin/bash

function obtain_or_renew_certificate {
    local certificate_fqdn="${1}"
    local certificate_type="${2}"
    local listen_port="${3}"
    local valid_days="${4}"
    local acme_url="${5}"
    local mail="${6}"
    local webserver_ssh_port="${7}"
    local letsencrypt_ssh_port="${8}"

    if [ ! -e "/etc/letsencrypt/lego/${certificate_type}/${certificate_fqdn}/certificates/${certificate_fqdn}.pem" ]; then
        echo "$(date +%Y/%m-%d) $(date +%H:%M:%S) [INFO] [${certificate_fqdn} - cron] Obtaining certificate for domain ${certificate_fqdn}."
        /opt/lego --email="${mail}" \
                  --domains="${certificate_fqdn}" \
                  --server "${acme_url}" \
                  --path "/etc/letsencrypt/lego/${certificate_type}/${certificate_fqdn}/" \
                  --http.webroot "/etc/letsencrypt/http-01" \
                  --http.port ${listen_port} \
                  --cert.timeout ${valid_days} \
                  --accept-tos \
                  --http \
                  --pem run \
                  --run-hook="/usr/bin/sync-and-update-certificate --${certificate_type} --fqdn ${certificate_fqdn} --letsencrypts-ssh ${webserver_ssh_port} --haproxies-ssh ${letsencrypt_ssh_port}"
    else
        echo "$(date +%Y/%m-%d) $(date +%H:%M:%S) [INFO] [${certificate_fqdn} - cron] Renew certificate for domain ${certificate_fqdn}"
        /opt/lego --email="${mail}" \
                  --domains="${certificate_fqdn}" \
                  --server "${acme_url}" \
                  --path "/etc/letsencrypt/lego/${certificate_type}/${certificate_fqdn}/" \
                  --http.webroot "/etc/letsencrypt/http-01" \
                  --http.port ${listen_port} \
                  --cert.timeout ${valid_days} \
                  --accept-tos \
                  --http \
                  --pem renew \
                  --renew-hook="/usr/bin/sync-and-update-certificate --${certificate_type} --fqdn ${certificate_fqdn} --letsencrypts-ssh ${webserver_ssh_port} --haproxies-ssh ${letsencrypt_ssh_port}"
    fi
}


# Parser

INTERNAL_SET="false"
EXTERNAL_SET="false"
LOG_FILE="/var/log/kolla/letsencrypt/lesencrypt-lego.log"


VALID_ARGS=$(getopt -o ief:p:d:m:a:v:s:h: --long internal,external,fqdn:,port:,days:,mail:,acme:,vips:,letsencrypts-ssh:,haproxies-ssh: -- "$@")
if [[ $? -ne 0 ]]; then
    exit 1;
fi

eval set -- "$VALID_ARGS"
while [ : ]; do
    case "$1" in
        -i | --internal)
            CERT_TYPE="internal"
            INTERNAL_SET="true"
            shift
            ;;
        -e | --external)
            CERT_TYPE="external"
            EXTERNAL_SET="true"
            shift
            ;;
        -f | --fqdn)
            FQDN="${2}"
            shift 2
            ;;
        -p | --port)
            PORT="${2}"
            shift 2
            ;;
        -d | --days)
            DAYS="${2}"
            shift 2
            ;;
        -m | --mail)
            MAIL="${2}"
            shift 2
            ;;
        -a | --acme)
            ACME="${2}"
            shift 2
            ;;
        -v | --vips)
            VIPS="${2}"
            shift 2
            ;;
        -s | --letsencrypts-ssh)
            WEBSERVER_SSH_PORT="${2}"
            shift 2
            ;;
        -h | --haproxies-ssh)
            LETSENCRYPT_SSH_PORT="${2}"
            shift 2
            ;;
        --) shift;
            break
            ;;
    esac
done

if [ "${INTERNAL_SET}" = "true" ] || [ "${EXTERNAL_SET}" = "true" ]; then
    if [ "${INTERNAL_SET}" = "${EXTERNAL_SET}" ]; then
        echo "$(date +%Y/%m-%d) $(date +%H:%M:%S) [INFO] [${FQDN} - cron] Only --internal or --external parameter is allowed at a time."
        exit 1
    fi

    LETSENCRYPT_VIP_ADDRESSES="$(echo ${VIPS} | sed -e 's/,/|/g')"
    if [ "${INTERNAL_SET}" = "true" ]; then
        LETSENCRYPT_INTERNAL_FQDN="${FQDN}"
    fi

    if [ "${EXTERNAL_SET}" = "true" ]; then
        LETSENCRYPT_EXTERNAL_FQDN="${FQDN}"
    fi


    if ip a | egrep -q "${LETSENCRYPT_VIP_ADDRESSES}"; then
        echo "$(date +%Y/%m-%d) $(date +%H:%M:%S) [INFO] [${FQDN} - cron] This Letsencrypt-lego host is active..."
        if [ "${LETSENCRYPT_INTERNAL_FQDN}" != "" ]; then
            echo "$(date +%Y/%m-%d) $(date +%H:%M:%S) [INFO] [${FQDN} - cron] Processing domain ${LETSENCRYPT_INTERNAL_FQDN}"
            obtain_or_renew_certificate ${LETSENCRYPT_INTERNAL_FQDN} internal ${PORT} ${DAYS} ${ACME} ${MAIL} ${WEBSERVER_SSH_PORT} ${LETSENCRYPT_SSH_PORT}
        fi

        if [ "${LETSENCRYPT_EXTERNAL_FQDN}" != "" ]; then
            echo "$(date +%Y/%m-%d) $(date +%H:%M:%S) [INFO] [${FQDN} - cron] Processing domain ${LETSENCRYPT_EXTERNAL_FQDN}"
            obtain_or_renew_certificate ${LETSENCRYPT_EXTERNAL_FQDN} external ${PORT} ${DAYS} ${ACME} ${MAIL} ${WEBSERVER_SSH_PORT} ${LETSENCRYPT_SSH_PORT}
        fi
    else
        echo "$(date +%Y/%m-%d) $(date +%H:%M:%S) [INFO] [${FQDN} - cron] This Letsencrypt-lego host is passive, nothing to do..."
    fi
fi

if [ -d "/etc/letsencrypt/lego" ]; then
    chown -R haproxy:haproxy /etc/letsencrypt/lego
fi
