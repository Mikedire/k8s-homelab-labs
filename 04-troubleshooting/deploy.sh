#!/usr/bin/env bash
set -euo pipefail

kind create cluster --name troubleshoot-lab
kubectl wait --for=condition=Ready node --all --timeout=90s
echo "Applying broken stack first for triage practice..."
kubectl apply -f manifests/broken-stack.yaml
kubectl get pods,endpoints -n troubleshoot-lab || true
