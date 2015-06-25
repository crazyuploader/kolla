#!/bin/bash

# Cluster configuration
if [[ -f /opt/kolla/mariadb/galera.cnf ]]; then
    cp /opt/kolla/mariadb/galera.cnf /etc/mysql/conf.d/galera.cnf
    chown mysql: /etc/mysql/conf.d/galera.cnf
    chmod 0600 /etc/mysql/conf.d/galera.cnf
fi
