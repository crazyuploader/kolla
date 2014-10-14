#!/bin/sh

TOPLEVEL=$(git rev-parse --show-toplevel)

cd $TOPLEVEL

find * -type f -name '*.json' -print0 |
	xargs -0 python tools/validate-json.py || exit 1

