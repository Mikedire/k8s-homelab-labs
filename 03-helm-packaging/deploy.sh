#!/usr/bin/env bash
set -euo pipefail

kind create cluster --name helm-lab
kubectl wait --for=condition=Ready node --all --timeout=90s
helm repo add bitnami https://bitnami.com || true
helm repo update
helm install my-cache bitnami/redis -f values/redis-values.yaml --wait --timeout 120s
helm install web-release ./charts/my-webapp --set replicaCount=2 --wait --timeout 90s
helm list
