#!/bin/bash
set -o errexit

CMD="/usr/bin/heat-api"
ARGS=""

# Loading common functions.
source /opt/kolla/kolla-common.sh

# Config-internal script exec out of this function, it does not return here.
set_configs

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    su -s /bin/sh -c "heat-manage db_sync" heat

    # TODO(sdake) this won't work without credentials - ideally this would be
    # a separate task in ansible so password could be set - need SamYaple's
    # advice here
    heat-keystone-setup-domain \
        --stack-user-domain-name heat_user_domain \
        --stack-domain-admin heat_domain_admin \
        --stack-domain-admin-password password
    exit 0
fi

exec $CMD $ARGS
