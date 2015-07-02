#!/bin/bash

set -e

function fetch_source_from_github {
  git clone --depth=1 ${CLONE_FROM} ${TMPDIR}/${COMPONENT}
  git --git-dir ${TMPDIR}/${COMPONENT}/.git checkout ${GIT_REF}
  tar -cf ${TMPDIR}/${COMPONENT}.tar -C ${TMPDIR}/${COMPONENT} .
}

function fetch_source_from_uri {
  curl ${TARBALL_URI} -o ${TMPDIR}/${COMPONENT}.tar
}

case ${SOURCE_INSTALL_METHOD} in
  github)
    fetch_source_from_github
    ;;
  curl)
    fetch_source_from_uri
    ;;
  *)
    cat << EOF
Unknown install method '${SOURCE_INSTALL_METHOD}'. Please check the value of
\$SOURCE_INSTALL_METHOD in .buildconf
EOF
    exit 1
    ;;
esac

