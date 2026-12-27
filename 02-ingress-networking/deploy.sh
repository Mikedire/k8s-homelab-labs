#!/usr/bin/env bash
set -euo pipefail

kind create cluster --name networking-lab --config kind-config.yaml
kubectl wait --for=condition=Ready node --all --timeout=90s
kubectl apply -f https://githubusercontent.com
kubectl wait --namespace ingress-nginx --for=condition=ready pod --selector=app.kubernetes.io/component=controller --timeout=120s
kubectl apply -f manifests/
kubectl rollout status deployment/frontend-app --timeout=60s
kubectl rollout status deployment/api-app --timeout=60s
echo "Ingress lab ready: test with curl -H 'Host: shop.localtest.me' http://localhost/"
