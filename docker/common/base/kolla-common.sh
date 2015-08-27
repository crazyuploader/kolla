#!/bin/bash

set_configs() {
    case $KOLLA_CONFIG_STRATEGY in
        CONFIG_INTERNAL)
            echo "Config internal no longer exists in this project."
            exit 1
            ;;
        CONFIG_EXTERNAL_COPY_ALWAYS)
            source /opt/kolla/config-external.sh
            ;;
        CONFIG_EXTERNAL_COPY_ONCE)
            if [[ -f /configured ]]; then
                echo 'INFO - This container has already been configured; Refusing to copy new configs'
            else
                source /opt/kolla/config-external.sh
                touch /configured
            fi
            ;;

        *)
            echo '$KOLLA_CONFIG_STRATEGY is not set properly'
            exit 1
            ;;
    esac
}

## To avoid container connection failures one may need to unset
## any build environment variables like http proxies here
unset_build_env() {
    unset HTTPS_PROXY
    unset HTTP_PROXY
    unset NO_PROXY
    unset https_proxy
    unset http_proxy
    unset no_proxy
}

# unset unconditionally
unset_build_env
