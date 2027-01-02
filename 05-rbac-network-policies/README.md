# Lab 05: Kubernetes RBAC and NetworkPolicy

- `pod-reader-sa` can get, list and watch Pods, but can't delete them or read Secrets.
- Only Pods labelled `role: frontend` can reach `backend-db` on TCP 80.
- Calico enforces the NetworkPolicy.

## Run
    ./deploy.sh && ./verify.sh

## Evidence
See [verification.txt](evidence/verification.txt).
