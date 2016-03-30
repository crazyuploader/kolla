#!/bin/bash

OS_TOKEN=$1
PASSWORD=$2
PROJECT=$3
ROLE=$4
ADMIN_URL=$5
INTERNAL_URL=$6
PUBLIC_URL=$7
REGION_NAME=$8
OS_URL=$9

service_create=$(openstack service create --name keystone --description "OpenStack Identity" identity --os-token "${OS_TOKEN}" --os-url "${OS_URL}")
endpoint_create=$(openstack endpoint create --region "${REGION_NAME}" \
                            --publicurl "${PUBLIC_URL}" \
                            --internalurl "${INTERNAL_URL}" \
                            --adminurl "${ADMIN_URL}" \
                            --os-token "${OS_TOKEN}" \
                            --os-url "${OS_URL}" \
                            identity)
project_create=$(openstack project create --description "Admin Project" \
                         --os-token "${OS_TOKEN}" \
                         --os-url "${OS_URL}" \
                         admin)
user_create=$(openstack user create --password "${PASSWORD}" \
                      --os-token "${OS_TOKEN}" \
                      --os-url "${OS_URL}" \
                      admin)
role_create=$(openstack role create --os-token "${OS_TOKEN}" \
                      --os-url "${OS_URL}" \
                      admin)
role_add=$(openstack role add --os-token "${OS_TOKEN}" \
                   --os-url "${OS_URL}" \
                   --project admin \
                   --user admin admin)

echo $service_creste
echo $endpoint_create
echo $project_create
echo $user_create
echo $role_create
echo $role_add
