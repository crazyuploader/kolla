#!/bin/bash

if [[ ! -d "/var/log/kolla/skyline" ]]; then
    mkdir -p /var/log/kolla/skyline
fi
if [[ $(stat -c %a /var/log/kolla/skyline) != "755" ]]; then
    chmod 755 /var/log/kolla/skyline
fi

if [[ ! -d "/var/lib/skyline" ]]; then
    mkdir -p /var/lib/skyline
fi
if [[ $(stat -c %a /var/lib/skyline) != "755" ]]; then
    chmod 755 /var/lib/skyline
fi

if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    SITE_PACKAGES="/var/lib/kolla/venv/lib/python${KOLLA_DISTRO_PYTHON_VERSION}/site-packages"
    pushd ${SITE_PACKAGES}/skyline_apiserver/db/alembic
    alembic upgrade head
    popd
    exit 0
fi

GENERATOR_ARGS="--output-file /etc/nginx/nginx.conf"
if [[ -n "${LISTEN_ADDRESS}" ]]; then
    GENERATOR_ARGS+=" --listen-address ${LISTEN_ADDRESS}"
fi
if [[ -n "${SSL_CERTFILE}" ]] && [[ -n "${SSL_KEYFILE}" ]]; then
    GENERATOR_ARGS+=" --ssl-certfile ${SSL_CERTFILE} --ssl-keyfile ${SSL_KEYFILE}"
fi
if [[ -n "${LOG_DIR}" ]]; then
    GENERATOR_ARGS+=" --log-dir ${LOG_DIR}"
fi
skyline-nginx-generator ${GENERATOR_ARGS}

nginx
