env

export ZUUL_REF=$ZUUL_REF
export BRANCH=$(echo "$ZUUL_BRANCH" | cut -d/ -f2)
export TMP_REGISTRY="tmp/"
export PUBLISHER=1
export SIGNOFF_FILENAME=${BASE_DISTRO}-${INSTALL_TYPE}-registry-${BRANCH}.txt
export FILENAME=${BASE_DISTRO}-${INSTALL_TYPE}-registry-${BRANCH}.tar.gz

function deploy_ansible {
    export KOLLA_ANSIBLE_DIR=$(mktemp -d)
    cat > /tmp/clonemap <<EOF
clonemap:
 - name: openstack/kolla-ansible
   dest: ${KOLLA_ANSIBLE_DIR}
EOF

    /usr/zuul-env/bin/zuul-cloner -m /tmp/clonemap --workspace "$(pwd)" \
        --cache-dir /opt/git git://git.openstack.org openstack/kolla-ansible

    pushd "${KOLLA_ANSIBLE_DIR}"
        tools/setup_gate.sh
    popd
}

function signoff {
    sudo curl -o images/$SIGNOFF_FILENAME http://tarballs.openstack.org/kolla/images/tmp/$SIGNOFF_FILENAME
    sudo chmod 777 images/$SIGNOFF_FILENAME
    echo http://logs.openstack.org/$LOG_PATH >> images/$SIGNOFF_FILENAME
}

if [[ $ACTION == "build" ]]; then
    tools/gate_run.sh
    md5check=$(md5sum images/$FILENAME)
    sudo touch images/$SIGNOFF_FILENAME
    sudo chmod 777 images/$SIGNOFF_FILENAME

    echo $md5check > images/$SIGNOFF_FILENAME
    echo http://logs.openstack.org/$LOG_PATH >> images/$SIGNOFF_FILENAME
    exit 0
fi
if [[ $ACTION == "deploy-multinode" ]]; then
    if [[ $ORCH_ENGINE == "ansible" ]]; then
        deploy_ansible
        signoff
    fi
fi
