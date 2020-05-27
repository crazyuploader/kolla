#!/bin/bash

# Move to top level directory
REAL_PATH=$(realpath $0)
cd "$(dirname "$REAL_PATH")/.."

RES=0

find docker -name Dockerfile.j2 -print0 |
    xargs -0 tools/validate-maintainer.sh || RES=1

find docker -name Dockerfile.j2 -print0 |
    xargs -0 tools/validate-install-command.sh || RES=1

find docker -name Dockerfile.j2 -print0 |
    xargs -0 tools/validate-indentation.sh || RES=1

<<<<<<< PATCH SET (8f89b4 WIP: Template out Dockerfiles and lint them)
tools/validate-binary-build.sh || RES=1

curl -sSL -o /tmp/hadolint https://github.com/hadolint/hadolint/releases/download/v1.18.0/hadolint-Linux-x86_64
chmod +x /tmp/hadolint

TMPDIR=$(mktemp -d)
for DISTRO in centos debian ubuntu; do
    for TYPE in binary source; do
        echo "hadolint: Linting ${DISTRO}-${TYPE}"
        mkdir -p ${TMPDIR}/${DISTRO}-${TYPE}
        tools/build.py --template-only --work-dir=${TMPDIR}/${DISTRO}-${TYPE}
        find ${TMPDIR}/${DISTRO}-${TYPE} -name "Dockerfile" -exec /tmp/hadolint {} + || RES=1
    done
done


=======
>>>>>>> BASE      (d7a031 Merge "Use full binary path when invoking ip")
exit $RES
