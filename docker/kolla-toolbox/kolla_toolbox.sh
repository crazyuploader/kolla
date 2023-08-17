#!/usr/bin/env bash

catch_kill() {
    kill -KILL "$pid" 2>/dev/null
}

catch_term() {
    kill -TERM "$pid" 2>/dev/null
}

catch_quit() {
    kill -QUIT "$pid" 2>/dev/null
}

trap catch_term SIGTERM
trap catch_kill SIGKILL
trap catch_quit SIGQUIT

pid=$$

sleep infinity
