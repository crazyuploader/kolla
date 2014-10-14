#!/bin/sh

: ${HEAT_DB_USER:=heat}
: ${HEAT_DB_NAME:=heat}

if ! [ "$DB_ROOT_PASSWORD" ]; then
	echo "*** Missing DB_ROOT_PASSWORD" >&2
	exit 1
fi

if ! [ "$HEAT_DB_PASSWORD" ]; then
	HEAT_DB_PASSWORD=$(openssl rand -hex 15)
	export HEAT_DB_PASSWORD
fi

#sh /opt/heat/config-heat.sh engine

mysql -h ${MARIADB_PORT_3306_TCP_ADDR} -u root \
	-p${DB_ROOT_PASSWORD} mysql <<EOF
CREATE DATABASE IF NOT EXISTS ${HEAT_DB_NAME};
GRANT ALL PRIVILEGES ON heat* TO
	'${HEAT_DB_USER}'@'%' IDENTIFIED BY '${HEAT_DB_PASSWORD}'
EOF

crudini --set /etc/heat/heat.conf database connection \
    mysql://heat:${HEAT_DB_PASSWORD}@${MARIADB_SERVICE_HOST}/heat
heat-manage db_sync

crudini --set /etc/heat/heat.conf DEFAULT heat_metadata_server_url \
    http://${HEAT_CFN_API_SERVICE_HOST}:8000
crudini --set /etc/heat/heat.conf DEFAULT heat_waitcondition_server_url \
    http://${HEAT_CFN_API_SERVICE_HOST}:8000/v1/waitcondition

exec /usr/bin/heat-engine
