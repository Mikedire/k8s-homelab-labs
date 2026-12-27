# Kubernetes Homelab Labs

Hands-on, reproducible Kubernetes labs built on a resource-constrained Linux VM (`2 vCPU`, `2 GB RAM + Swap`) using **Kind**, **kubectl**, and **Helm**.

| Lab | Focus Area | Key Kubernetes Objects |
| :--- | :--- | :--- |
| [01-multi-tier-app](./01-multi-tier-app) | Stateful Multi-Tier Architecture & Persistence | `Deployment`, `Service` (`ClusterIP` & `NodePort`), `Secret`, `PersistentVolumeClaim` |
| `02-ingress-networking` *(Next)* | Edge Routing & Internal DNS | `Ingress` (NGINX Controller), `CoreDNS`, Host/Path Routing |
| `03-helm-packaging` *(Planned)* | Chart Templating & Releases | `Helm` v4, `values.yaml`, Upgrades & Rollbacks |
| `04-troubleshooting` *(Planned)* | Incident Triage & Break-Fix Drills | `ReadinessProbe`, Endpoints, ConfigMaps, `CrashLoopBackOff` |
