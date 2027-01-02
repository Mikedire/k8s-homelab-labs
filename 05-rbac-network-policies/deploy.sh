#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
CALICO=https://raw.githubusercontent.com/projectcalico/calico/v3.33.1/manifests/calico.yaml
curl -fsSL "$CALICO" -o /tmp/calico.yaml

kind delete cluster --name security-lab
kind create cluster --name security-lab --config kind-config.yaml

# Pull on the host, then load into the node
for img in $(awk '$1=="image:"{print $2}' /tmp/calico.yaml | sort -u) busybox:1.36 hashicorp/http-echo:1.0; do
  docker pull "$img"
  docker save "$img" | docker exec -i security-lab-control-plane ctr -n k8s.io images import -
done

kubectl apply -f /tmp/calico.yaml
kubectl rollout status ds/calico-node -n kube-system --timeout=600s
kubectl wait --for=condition=ready node --all --timeout=300s
kubectl rollout status deploy/coredns -n kube-system --timeout=300s

kubectl apply -f manifests/
kubectl wait --for=condition=ready pod --all -n security-lab --timeout=300s
