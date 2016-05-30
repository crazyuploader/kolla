#!/usr/bin/env bash
#

KOLLA_KUBERNETES_PATH=$1

function run_hyperkube {
    docker run \
        --volume=/:/rootfs:ro \
        --volume=/sys:/sys:rw \
        --volume=/var/lib/docker/:/var/lib/docker:rw \
        --volume=/var/lib/kubelet/:/var/lib/kubelet:rw,shared \
        --volume=/var/run:/var/run:rw \
        --net=host \
        --pid=host \
        --privileged=true \
        --name=kubelet \
        -d \
        gcr.io/google_containers/hyperkube-amd64:v1.2.4 \
        /hyperkube kubelet \
            --resolv-conf="" \
            --containerized \
            --hostname-override="127.0.0.1" \
            --address="0.0.0.0" \
            --api-servers=http://localhost:8080 \
            --config=/etc/kubernetes/manifests \
            --cluster-dns=10.0.0.10 \
            --cluster-domain=openstack \
            --allow-privileged=true \
            --v=2
}

function install_kubectl {
    wget http://storage.googleapis.com/kubernetes-release/release/v1.2.4/bin/linux/amd64/kubectl -O /usr/bin/kubectl
    chmod 755 /usr/bin/kubectl
}

function clone_kolla_kubernetes_repo {
    git clone https://github.com/openstack/kolla-kubernetes $KOLLA_KUBERNETES_PATH
    chown -R vagrant:vagrant $KOLLA_KUBERNETES_PATH
}

run_hyperkube
install_kubectl
clone_kolla_kubernetes_repo
