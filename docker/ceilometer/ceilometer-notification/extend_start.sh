#!/bin/bash

# Bootstrap and exit if KOLLA_BOOTSTRAP variable is set. This catches all cases
# of the KOLLA_BOOTSTRAP variable being set, including empty.
if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
    if [[ "${CEILOMETER_DATABASE_TYPE}" == "gnocchi" ]]; then
<<<<<<< HEAD   (10e450 Merge "Add daxio for nvdimm scenario" into stable/train)
        ceilometer-upgrade
    else
        echo "Unsupported database type: ${CEILOMETER_DATABASE_TYPE}"
        exit 1
=======
        ceilometer-upgrade ${CEILOMETER_UPGRADE_PARAMS}
>>>>>>> CHANGE (ea8592 ceilometer: do not fail when using an unsupported database t)
    fi
    sudo chown -R ceilometer: /var/lib/ceilometer/
    exit 0
fi
