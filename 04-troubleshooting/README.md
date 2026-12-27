# Lab 04: Kubernetes Incident Triage & Break-Fix Drills

## Architecture & Failure Points
~~~mermaid
flowchart TD
    NS["Namespace: troubleshoot-lab"]
    NS --> FE["web-frontend (Bug 1: Missing ConfigMap)"]
    NS --> FESVC["web-frontend-svc (Bug 4: Label & TargetPort Mismatch)"]
    NS --> WK["worker-service (Bug 2: Exit Code 1 -> CrashLoopBackOff)"]
    NS --> AUTH["auth-api (Bug 3: /healthz 404 -> Readiness Fail)"]
    AUTHSVC["auth-api-svc"] -->|"No Endpoints until 1/1 Ready"| AUTH
    FESVC -.->|"Fixed Selector + Port 80"| FE
~~~

## Root Cause Analysis Summary

| Drill | Symptom | Diagnostic Command | Root Cause & Fix |
| :--- | :--- | :--- | :--- |
| **1. ConfigMap** | `CreateContainerConfigError` | `kubectl describe pod -l app=frontend-web -n troubleshoot-lab` | Referenced non-existent `webapp-config`; updated `configMapRef.name` to `app-config`. |
| **2. Worker Crash** | `CrashLoopBackOff` | `kubectl logs -l app=worker -n troubleshoot-lab` | Missing `/data/license.key` caused `exit 1`; created `/data/license.key` before loop. |
| **3. Probe Failure** | `0/1 Ready`, `<none>` Endpoints | `kubectl describe pod -l app=auth-api -n troubleshoot-lab` | `httpGet.path: /healthz` returned `404`; updated readiness probe path to `/`. |
| **4. Silent Blackhole** | Service unreachable despite `Running` Pod | `kubectl get endpoints` & `kubectl describe svc` | Service selector (`app: web-frontend`) missed Pod label (`app: frontend-web`) and `targetPort` was `8080` instead of `80`. |

## Proof of Execution
* Initial broken state & diagnostic logs: [`evidence/01-broken-state.txt`](evidence/01-broken-state.txt)
* Post-fix `1/1 Running` Pods, populated Endpoints, and `wget` verification: [`evidence/02-fixed-state.txt`](evidence/02-fixed-state.txt)
