#!/bin/bash

function log_info {
    local message="${1}"

    echo "$(date '+%Y/%m/%d %H:%M:%S') [INFO] ${message}"
}

function log_error {
    local message="${1}"

    echo "$(date '+%Y/%m/%d %H:%M:%S') [ERROR] ${message}"
}

function check_config_cert_referenced {
    local cert_path=${1}

    local cert_referenced_by_config="false"
    if echo -e "show ssl cert" | socat unix-connect:/var/lib/kolla/haproxy/haproxy.sock - 2>&1 | grep -q "${cert_path}"; then
        cert_referenced_by_config="true"
    else
        cert_referenced_by_config="false"
    fi
    echo "${cert_referenced_by_config}"
}

function haproxy_transaction_start {
    local cert_input=${1}
    local cert_dest=${2}

    local transaction_result=""
    local transaction_grep_check=""

    if [ "$(check_config_cert_referenced ${cert_dest})" == "true" ]; then
        transaction_grep_check="Transaction (created|updated) for certificate $(echo $cert_dest | sed -e 's|/|\\/|g')!"
        transaction_result=$(echo -e "set ssl cert ${cert_dest} <<\n$(cat ${cert_input})\n" | socat unix-connect:/var/lib/kolla/haproxy/haproxy.sock -)
        if echo "${transaction_result}" | grep -Pq "${transaction_grep_check}"; then
            log_info "[${cert_dest} - update] Transaction ${cert_input} -> ${cert_dest} started."
        else
            log_error "[${cert_dest} - update] Transaction ${cert_input} -> ${cert_dest} failed, please check if haproxy admin socket is running and ${cert_input} is not corrupted."
            exit 1
        fi

        local cert_input_sha1=""
        local cert_dest_sha1=""

        cert_input_sha1=$(openssl x509 -noout -fingerprint -sha1 -inform pem -in ${cert_input} | awk -F '=' '{print $2}' | sed -e 's/://g')
        cert_dest_sha1=$(echo "show ssl cert *${cert_dest}" | socat unix-connect:/var/lib/kolla/haproxy/haproxy.sock - | awk -F 'SHA1 FingerPrint: ' '{print $2}' | sed '/^$/d')
        if [ "${cert_input_sha1}" = "${cert_dest_sha1}" ]; then
            log_info "[${cert_dest} - update] Transaction ${cert_input} -> ${cert_dest} successful."
        else
            log_error "[${cert_dest} - update] Transaction ${cert_input} -> ${cert_dest} failed, SHA1 fingerprint of ${cert_input} is not the same as uploaded one."
            exit 1
        fi
    else
            log_info "[${cert_dest} - update] Certificate ${cert_dest} is not configured by haproxy."
    fi
}

function haproxy_upload_to_memory {
    local cert_input=${1}
    local cert_dest=${2}

    if [ "$(check_config_cert_referenced ${cert_dest})" == "true" ]; then
        local cert_upload_output=""

        cert_upload_output=$(echo "commit ssl cert ${cert_dest}" | socat unix-connect:/var/lib/kolla/haproxy/haproxy.sock -)
        if echo "${cert_upload_output}" | grep -q "Success!"; then
            log_info "[${cert_dest} - update] Certificate ${cert_input} uploaded to haproxy memory."
        else
            log_error "[${cert_dest} - update] Certificate ${cert_input} upload to haproxy memory failed, please check if haproxy admin socket is running and ${cert_input} is not corrupted."
            exit 1
        fi
    fi
}

function proxysql_upload_to_memory {
    local cert_input=${1}
    local cert_dest=${2}
    local key_dest=${3}
    local ca_dest=${4}
    local proxysql_admin_user=${5}
    local proxysql_admin_pass=${6}

    log_info "[${cert_dest} - update] Extracting the first certificate ${cert_input} -> ${cert_dest}."
    openssl x509 -in ${cert_input} -out ${cert_dest} -outform PEM
    original_cert_sha256sum="$(openssl x509 -in ${cert_input} -outform PEM | sha256sum)"
    extracted_cert_sha256sum="$(openssl x509 -in ${cert_dest} -outform PEM | sha256sum)"
    if [ "${original_cert_sha256sum}" == "${extracted_cert_sha256sum}" ]; then
        log_info "[${cert_dest} - update] Extraction of certificate ${cert_input} -> ${cert_dest} was successful."
    else
        log_error "[${cert_dest} - update] Extraction of certificate ${cert_input} -> ${cert_dest} failed."
        exit 1
    fi

    log_info "[${cert_dest} - update] Extracting the private key file ${cert_input} -> ${key_dest}."
    if grep -q '\-----BEGIN EC PRIVATE KEY-----' ${cert_input}; then
        openssl ec -in ${cert_input} -out ${key_dest} -outform PEM 2>/dev/null
        original_key_sha256sum="$(openssl ec -in ${cert_input} -pubout -outform PEM 2>/dev/null | sha256sum)"
        extracted_key_sha256sum="$(openssl ec -in ${key_dest} -pubout -outform PEM 2>/dev/null | sha256sum)"
    elif grep -q '\-----BEGIN RSA PRIVATE KEY-----' ${cert_input}; then
        openssl rsa -in ${cert_input} -out ${key_dest} -outform PEM 2>/dev/null
        original_key_sha256sum="$(openssl rsa -in ${cert_input} -pubout -outform PEM 2>/dev/null | sha256sum)"
        extracted_key_sha256sum="$(openssl rsa -in ${key_dest} -pubout -outform PEM 2>/dev/null | sha256sum)"
    else
        openssl pkey -in ${cert_input} -out ${key_dest} -outform PEM 2>/dev/null
        original_key_sha256sum="$(openssl pkey -in ${cert_input} -pubout -outform PEM 2>/dev/null | sha256sum)"
        extracted_key_sha256sum="$(openssl pkey -in ${key_dest} -pubout -outform PEM 2>/dev/null | sha256sum)"
    fi
    if [ "${original_key_sha256sum}" == "${extracted_key_sha256sum}" ]; then
        log_info "[${key_dest} - update] Extraction of private key ${cert_input} -> ${key_dest} was successful."
    else
        log_error "[${key_dest} - update] Extraction of private key ${cert_input} -> ${key_dest} failed."
        exit 1
    fi

    local ca_custom_path=""
    if [[ -e "/etc/debian_version" ]]; then
        ca_custom_path="/usr/local/share/ca-certificates"
    elif [[ -e "/etc/redhat-release" ]]; then
        ca_custom_path="/etc/pki/ca-trust/source/anchors"
    else
        echo "Unsupported OS"
        exit 1
    fi

    local cert_count=""
    cert_count=$(grep -c "\-----BEGIN CERTIFICATE-----" ${cert_input})

    if [ ${cert_count} -gt 1 ]; then
        openssl crl2pkcs7 -nocrl -certfile ${cert_input} | openssl pkcs7 -print_certs  | awk '/-----BEGIN CERTIFICATE-----/{n++} n>1' | awk NF > ${ca_dest}
        for root_ca in ${ca_custom_path}/*; do
            if openssl verify -CAfile ${root} /var/lib/proxysql/proxysql-ca.pem > /dev/null 2>&1; then
                break
            fi
        done
        cat ${root_ca} >> ${ca_dest}
        if [[ -s ${ca_dest} ]]; then
            log_info "[${ca_dest} - update] Intermediate CA extracted successfully ${cert_input} -> ${ca_dest}."
        else
            log_error "[${ca_dest} - update] Intermediate CA extract failed ${cert_input} -> ${ca_dest}."
            exit 1
        fi
    else
        log_error "[${ca_dest} - update] No certificates found in ${cert_input}."
        exit 1
    fi

    chown proxysql:proxysql ${cert_dest}
    chown proxysql:proxysql ${key_dest}
    chown proxysql:proxysql ${ca_dest}

    mysql -S /var/lib/kolla/proxysql/admin.sock -u ${proxysql_admin_user} -p${proxysql_admin_pass} -e "PROXYSQL RELOAD TLS"
}

function write_to_disk {
    local cert_input=${1}
    local cert_haproxy_path=${2}

    local cert_backup_suffix=""
    local cert_backup_path=""
    local cert_backup_name=""

    cert_backup_suffix="-$(date +%Y-%m-%d-%H-%M-%S).pem"
    cert_backup_path=$(echo "${cert_input}" | awk -v suffix="$cert_backup_suffix" -F '.pem' '{print $1suffix}')
    cert_backup_name=$(echo ${cert_backup_path} | awk -F '/' '{print $NF}')
    mkdir -p /etc/letsencrypt/backups
    if [ -e "${cert_haproxy_path}" ]; then
        log_info "[${cert_haproxy_path} - update] Backuping currently loaded ${cert_haproxy_path} -> /etc/letsencrypt/backups/${cert_backup_name}"
        cp -a ${cert_haproxy_path} /etc/letsencrypt/backups/${cert_backup_name}
        cp -a ${cert_input} ${cert_haproxy_path}
    fi
    rm -f ${cert_input}
}


# Parser

INTERNAL_SET="false"
EXTERNAL_SET="false"
PROXYSQL_ADMIN_USER="NONE"
PROXYSQL_ADMIN_PASS="NONE"

VALID_ARGS=$(getopt -o ieu:P: --long internal,external,proxysql-admin-user:,proxysql-admin-pass: -- "$@")
if [[ $? -ne 0 ]]; then
    exit 1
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
        -u | --proxysql-admin-user)
            PROXYSQL_ADMIN_USER="${2}"
            shift 2
            ;;
        -P | --proxysql-admin-pass)
            PROXYSQL_ADMIN_PASS="${2}"
            shift 2
            ;;
        --) shift;
            break
            ;;
    esac
done

if [ "${INTERNAL_SET}" = "true" ] || [ "${EXTERNAL_SET}" = "true" ]; then
    if [ "${INTERNAL_SET}" = "${EXTERNAL_SET}" ]; then
        echo "[e] Only --internal or --external parameter is allowed at a time"
        exit 1
    fi
    if [ "${INTERNAL_SET}" = "true" ]; then
        HAPROXY_CERT_INCOMING_PATH="/var/lib/haproxy/haproxy-internal.pem"
        HAPROXY_CERT_PATH="/etc/haproxy/certificates/haproxy-internal.pem"
        PROXYSQL_CERT_PATH="/etc/proxysql/certificates/proxysql-cert.pem"
        PROXYSQL_KEY_PATH="/etc/proxysql/certificates/proxysql-key.pem"
        PROXYSQL_CA_PATH="/etc/proxysql/certificates/proxysql-ca.pem"
    else
        HAPROXY_CERT_INCOMING_PATH="/var/lib/haproxy/haproxy.pem"
        HAPROXY_CERT_PATH="/etc/haproxy/certificates/haproxy.pem"
        PROXYSQL_CERT_PATH=""
        PROXYSQL_KEY_PATH=""
        PROXYSQL_CA_PATH=""
    fi
fi

# Main

haproxy_transaction_start ${HAPROXY_CERT_INCOMING_PATH} ${HAPROXY_CERT_PATH}
haproxy_upload_to_memory ${HAPROXY_CERT_INCOMING_PATH} ${HAPROXY_CERT_PATH}
proxysql_upload_to_memory ${HAPROXY_CERT_INCOMING_PATH} ${PROXYSQL_CERT_PATH} ${PROXYSQL_KEY_PATH} ${PROXYSQL_CA_PATH} ${PROXYSQL_ADMIN_USER} ${PROXYSQL_ADMIN_PASS}
write_to_disk ${HAPROXY_CERT_INCOMING_PATH} ${HAPROXY_CERT_PATH} ${PROXYSQL_ADMIN_USER} ${PROXYSQL_ADMIN_PASS}
