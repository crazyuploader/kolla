#!/bin/bash

# This script finds all projects in /src folder and installs them using pip
# The projects are mounted there when dev mode is enabled for them
# in kolla-ansible

if [ -d "/src" ]; then
    for project in /src/*; do
        pip install -U "$project"
    done
fi
