#!/usr/bin/env bash
echo "=== 1. SYSTEM & HARDWARE CHECK ==="
echo "Architecture: \$(uname -m)"
TOTAL_RAM_MB=\$(free -m | awk '/^Mem:/{print \$2}')
AVAIL_DISK_GB=\$(df -BG / | awk 'NR==2 {print \$4}' | tr -d 'G')
CPU_CORES=\$(nproc)
echo "CPU Cores: \${CPU_CORES} (Recommended: >= 2)"
echo "Total RAM: \${TOTAL_RAM_MB} MB (Recommended: >= 4096 MB, or 2048 MB + Swap)"
echo "Free Disk: \${AVAIL_DISK_GB} GB (Recommended: >= 15 GB)"

echo -e "\n=== 2. REQUIRED TOOLS CHECK ==="
for cmd in curl git docker kubectl kind helm; do
  if command -v "\$cmd" >/dev/null 2>&1; then
    VER=\$(\(cmd version --short 2>/dev/null \vert{}\vert{}\)cmd --version 2>/dev/null | head -n 1)
    echo "[OK]      cmd -> VER"
  else
    echo "[MISSING] \$cmd"
  fi
done

echo -e "\n=== 3. DOCKER DAEMON & PERMISSIONS ==="
if docker info >/dev/null 2>&1; then
  echo "[OK]      Docker daemon is running and accessible without sudo"
else
  echo "[FAIL]    Cannot run 'docker info' without sudo"
fi

echo -e "\n=== 4. PORT AVAILABILITY (80, 443, 8080) ==="
for port in 80 443 8080; do
  if ss -tuln | grep -q ":\${port} "; then
    echo "[IN USE]  Port \$port is already occupied"
  else
    echo "[OK]      Port \$port is free"
  fi
done
