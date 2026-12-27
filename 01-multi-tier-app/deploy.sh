#!/usr/bin/env bash
set -euo pipefail

kind create cluster --name multitier-lab --config kind-config.yaml
kubectl wait --for=condition=Ready node --all --timeout=90s
kubectl apply -f manifests/
kubectl rollout status deployment/mariadb --timeout=120s
kubectl rollout status deployment/wordpress --timeout=120s
echo "Lab ready at http://localhost:8080"
