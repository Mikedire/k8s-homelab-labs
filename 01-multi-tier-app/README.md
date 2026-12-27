# Lab 01: Stateful Multi-Tier WordPress & MariaDB on Kind

## Architecture
~~~mermaid
flowchart LR
    Host["Host VM (:8080)"] -->|extraPortMappings| NP["NodePort (:30080)"]
    NP --> WP["WordPress Pod (6.7-apache)"]
    WP -->|ClusterIP DNS db-svc:3306| DB["MariaDB Pod (11.4)"]
    WP --> WPPVC[("wp-pvc (1Gi)")]
    DB --> DBPVC[("db-pvc (1Gi)")]
    DB -.-> SEC["Secret (db-secret)"]
    WP -.-> SEC
~~~

## Quick Start
~~~bash
./deploy.sh
~~~

## Proof of Execution
* Full resource and HTTP verification output: [`evidence/verification.txt`](evidence/verification.txt)
* Verified PVC persistence by deleting the MariaDB Pod (`kubectl delete pod -l app=mariadb`) and confirming the ReplicaSet automatically recreated the Pod and reattached the existing `Bound` PV without data loss.

## Troubleshooting & Lessons Learned
1. **Startup Race Condition (`HTTP 500` on initial `curl`)**
   * **Symptom:** `curl -I http://localhost:8080` initially returned `500 Internal Server Error` even though `wordpress-svc` was reachable.
   * **Root Cause:** WordPress started serving HTTP requests before MariaDB finished initializing its first-run system tables on `db-pvc`.
   * **Fix:** Verified MariaDB readiness via `kubectl logs -l app=mariadb` (`mariadbd: ready for connections`), after which WordPress returned `302 Found` (`/wp-admin/install.php`).
2. **Resource Tuning on a 2 GB RAM VM**
   * **Symptom:** Tight host memory (~1.9 GiB RAM) risked `OOMKilled` container evictions.
   * **Fix:** Added a 2 GiB swapfile on the host, swapped heavy MySQL 8 for MariaDB 11.4, and enforced explicit `128Mi` requests / `384Mi` memory limits on both Deployments.
