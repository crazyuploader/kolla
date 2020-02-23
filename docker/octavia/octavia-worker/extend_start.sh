#!/bin/bash

set -o errexit

MGMT_IF=o-hm0
HM0_CFG_PATH=/etc/sysconfig/network-scripts/ifcfg-o-hm0

if [[ -f ${HM0_CFG_PATH} ]]; then
    sudo sed -i 's/ = /=/g' ${HM0_CFG_PATH}
fi

sudo ifdown ${MGMT_IF}
sudo ifup ${MGMT_IF}
