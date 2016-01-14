#!/bin/bash

if [[ "${!KOLLA_BOOTSTRAP[@]}" ]]; then
        # Change the ownership of /usr/share/elasticsearch/data to elasticsearch
        sudo chown -R elasticsearch: /usr/share/elasticsearch/data
        exit 0
fi
