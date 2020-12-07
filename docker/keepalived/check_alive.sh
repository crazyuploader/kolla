#!/bin/bash

# This will return 0 when it successfully passes all checks for all daemons
# Failures return 1

declare -A check_results
final_result=0

if [ -d "/checks" ]; then
    CHECKS=$(find /checks -type f)
fi

if [ "${CHECKS}" ]; then
    # Initialize array
    for check in ${CHECKS}; do
        check_results[${check}]=0
    done

    # Store results
    for check in ${CHECKS}; do
        # Run check but do not print stderr to stdout
        # as single check can be executed manually and see result
        ${check} 2>/dev/null
        check_results[${check}]=$?
    done

    # Print results and save final result
    for i in "${!check_results[@]}"; do
        if [ "${check_results[$i]}" == "0" ]; then
            echo "Keepalived check script ${i} passed."
        else
            final_result=1
            echo "Keepalived check script ${i} failed."
        fi
    done
    exit ${final_result}
else
    # Legacy single check of haproxy liveness
    # TODO(kevko): This can be removed after k-a part will be merged
    # https://review.opendev.org/c/openstack/kolla-ansible/+/770215
    echo "show info" | socat unix-connect:/var/lib/kolla/haproxy/haproxy.sock stdio > /dev/null
fi
