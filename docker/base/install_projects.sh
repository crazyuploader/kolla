#!/bin/bash

# This script finds all projects in /src folder and installs them using pip

if [ -d "/src" ]; then
    for project in /src/*; do
        pip install $project
    done
fi
