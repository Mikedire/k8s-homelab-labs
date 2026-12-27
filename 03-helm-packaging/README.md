# Lab 03: Helm Chart Packaging, Upgrades & Rollbacks

## Architecture
~~~mermaid
flowchart LR
    CLI["Helm v4 CLI"] -->|"values/redis-values.yaml"| BIT["Bitnami Redis Chart"]
    CLI -->|"--set replicaCount=2"| CUST["Custom Chart (charts/my-webapp)"]
    BIT -->|"Revision 1 -> 2 -> Rollback 1"| REDIS["Redis Standalone Pod"]
    CUST -->|"Go Templates -> YAML"| WEB["my-webapp Deployment & Service"]
~~~

## Quick Start
~~~bash
./deploy.sh
~~~

## Proof of Execution
* Live `helm list`, `helm history` (upgrade + rollback), `helm lint`, and Pod states: [`evidence/verification.txt`](evidence/verification.txt)

## Key Takeaways
* **Declarative Overrides:** Used `values/redis-values.yaml` to run Bitnami Redis in standalone mode with strict memory caps (`192Mi`) suitable for a 2 GB RAM VM.
* **Zero-Downtime Rollbacks:** Practiced `helm upgrade` to Revision 2 and reverted back to Revision 1 via `helm rollback my-cache 1`.
* **Custom Chart Scaffolding:** Created, linted (`helm lint`), and rendered (`helm template`) a reusable chart under `charts/my-webapp`.
