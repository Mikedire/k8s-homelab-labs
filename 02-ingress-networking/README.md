# Lab 02: NGINX Ingress Routing & CoreDNS Networking

## Architecture
~~~mermaid
flowchart LR
    Client["Host VM (:80)"] -->|"extraPortMappings"| ING["NGINX Ingress Controller"]
    ING -->|"Host: shop.localtest.me (/)"| FESVC["frontend-svc (ClusterIP)"]
    ING -->|"Host: shop.localtest.me (/api)"| APISVC["api-svc (ClusterIP)"]
    ING -->|"Host: api.localtest.me (/)"| APISVC
    FESVC --> FEPOD["frontend-app Pod"]
    APISVC --> APIPOD["api-app Pod"]
    FEPOD -.->|"DNS Lookup"| DNS["CoreDNS (*.svc.cluster.local)"]
~~~

## Quick Start
~~~bash
./deploy.sh
~~~

## Proof of Execution
* Live Ingress rules, `curl` host/path routing checks, and CoreDNS `nslookup` output: [`evidence/verification.txt`](evidence/verification.txt)

## Key Takeaways
* **Single Entry Point:** Replaced per-service `NodePort` mappings with a single `Ingress` resource listening on port `80` while keeping backend workloads strictly private (`ClusterIP`).
* **Host-Header & Regex Path Rewriting:** Configured `nginx.ingress.kubernetes.io/rewrite-target: /$2` so requests to `/api` are stripped and forwarded cleanly to `/` on `api-svc`.
* **Service Discovery:** Verified internal FQDN resolution (`api-svc.default.svc.cluster.local` -> `10.96.99.14`) via Kubernetes `CoreDNS`.
