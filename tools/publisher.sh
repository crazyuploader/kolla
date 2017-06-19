env

export ZUUL_REF=$ZUUL_REF
export BRANCH=$(echo "$ZUUL_BRANCH" | cut -d/ -f2)
export TMP_REGISTRY="tmp/"
export PUBLISHER=1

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

if [[ $ACTION == "build" ]]; then
    tools/gate_run.sh
    exit 0
fi
if [[ $ACTION == "deploy-multinode" ]]; then
    if [[ $ORCH_ENGINE == "ansible" ]]; then
	deploy_ansible
    fi
fi
