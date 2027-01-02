# Kubernetes Homelab Labs

Hands-on, reproducible Kubernetes labs built on a resource-constrained Linux VM (`2 vCPU`, `2 GB RAM + Swap`) using **Kind**, **kubectl**, and **Helm**.

## Lab Index

| Lab | Focus Area | Key Kubernetes Objects |
| :--- | :--- | :--- |
| [01-multi-tier-app](./01-multi-tier-app) | Stateful Multi-Tier Architecture & Persistence | `Deployment`, `Service` (`ClusterIP` & `NodePort`), `Secret`, `PersistentVolumeClaim` |
| [02-ingress-networking](./02-ingress-networking) | Edge Routing & Internal DNS | `Ingress` (NGINX Controller), `CoreDNS`, Host/Path Routing |
| [03-helm-packaging](./03-helm-packaging) | Chart Templating & Releases | `Helm` v4, `values.yaml`, Upgrades & Rollbacks |
| [04-troubleshooting](./04-troubleshooting) | Incident Triage & Break-Fix Drills | `ReadinessProbe`, Endpoints, ConfigMaps, `CrashLoopBackOff` |
| [05-rbac-network-policies](./05-rbac-network-policies) | Cluster Security | RBAC, NetworkPolicy, Calico |

---

## Prerequisites & Host Setup

### 1. Pre-Flight Environment Audit
Run the included audit script to verify CPU, RAM/Swap, free disk, Docker group permissions, and free host ports (`80`, `443`, `8080`):
~~~bash
./scripts/k8s-preflight.sh
~~~

### 2. Install Core CLI Tools (`x86_64` Linux)
~~~bash
# kubectl (with SHA256 checksum verification)
cd /tmp
K8S=$(curl -fsSL https://k8s.io)
curl -fLO "https://k8s.io"
curl -fLO "https://k8s.io"
echo "$(cat kubectl.sha256)  kubectl" | sha256sum --check && \
  sudo install -m 0755 kubectl /usr/local/bin/kubectl

# kind (Kubernetes in Docker)
curl -fLo kind https://github.com && \
  sudo install -m 0755 kind /usr/local/bin/kind

# Helm v4
curl -fsSL -o get_helm.sh https://githubusercontent.com && \
  bash get_helm.sh

rm -f /tmp/kubectl /tmp/kubectl.sha256 /tmp/kind /tmp/get_helm.sh
~~~

### 3. Host Tuning for Low-RAM VMs & Kind Stability
* **Kernel `inotify` limits** (prevents `Too many open files` errors across multi-pod clusters):
  ~~~bash
  echo -e "fs.inotify.max_user_watches=524288\nfs.inotify.max_user_instances=512" | sudo tee /etc/sysctl.d/99-kind.conf
  sudo sysctl --system
  ~~~
* **Swap safety net** (prevents `OOMKilled` container evictions on 2 GB RAM VMs):
  ~~~bash
  sudo fallocate -l 2G /swapfile && sudo chmod 600 /swapfile
  sudo mkswap /swapfile && sudo swapon /swapfile
  echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
  ~~~
