#!/bin/bash

if [[ ${KOLLA_INSTALL_TYPE} == "source" ]]; then
    SITE_PACKAGES="/var/lib/kolla/venv/lib/python${KOLLA_DISTRO_PYTHON_VERSION}/site-packages"
fi

if [[ ! -d "/var/log/kolla/skyline" ]]; then
    mkdir -p /var/log/kolla/skyline
fi
if [[ $(stat -c %a /var/log/kolla/skyline) != "755" ]]; then
    chmod 755 /var/log/kolla/skyline
fi

if [[ -d ${SITE_PACKAGES}/skyline_apiserver/db/alembic ]]; then
    DB_ALEMBIC_PATH="${SITE_PACKAGES}/skyline_apiserver/db/alembic"
fi

if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    pushd ${DB_ALEMBIC_PATH}
    alembic upgrade head
    popd
    exit 0
fi

if [[ -n "${SSL_CERTFILE}" && -n "${SSL_KEYFILE}" ]]; then
    nginx-generator -o /etc/nginx/nginx.conf --ssl-certfile "${SSL_CERTFILE}" --ssl-keyfile "${SSL_KEYFILE}"
else
    nginx-generator -o /etc/nginx/nginx.conf
fi

# TODO: remove skyline nginx port from nginx.conf
sed -i "s/listen 9999/listen ${LISTEN_ADDRESS}:9999/" /etc/nginx/nginx.conf

nginx
