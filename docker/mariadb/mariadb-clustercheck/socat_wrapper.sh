#!/usr/bin/env bash

catch_term() {
    echo "Got SIGTERM, exiting"
    kill -- -$$
    exit 0
}

catch_quit() {
    kill -- -$$
    exit 0
}

trap catch_term SIGTERM
trap catch_quit SIGQUIT

socat "$@"
