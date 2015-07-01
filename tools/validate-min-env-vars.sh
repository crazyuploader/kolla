#!/bin/bash

REAL_PATH=$(python -c "import os,sys;print os.path.realpath('$0')")
cd "$(dirname "$REAL_PATH")/.."

mv ./docs/minimal-environment-vars.md ./docs/minimal-environment-vars.md.validate
./tools/min-env.sh

/usr/bin/diff --brief ./docs/minimal-environment-vars.md ./docs/minimal-environment-vars.md.validate
RET=$?

mv ./docs/minimal-environment-vars.md.validate ./docs/minimal-environment-vars.md

exit $RET
