#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p evidence
SA=system:serviceaccount:security-lab:pod-reader-sa
can() { kubectl auth can-i "$@" -n security-lab --as=$SA || true; }
get() { kubectl exec -n security-lab "$1" -- wget -qO- -T 3 http://backend-db-svc 2>/dev/null; }

list=$(can list pods); del=$(can delete pods); sec=$(can get secrets)
front=$(get frontend || echo FAILED)
if get intruder >/dev/null; then intr=ALLOWED; else intr=BLOCKED; fi

printf 'list pods: %s\ndelete pods: %s\nget secrets: %s\nfrontend: %s\nintruder: %s\n' \
  "$list" "$del" "$sec" "$front" "$intr" | tee evidence/verification.txt

[[ $list == yes && $del == no && $sec == no && $front == DB_QUERY_SUCCESS && $intr == BLOCKED ]] \
  && echo PASS || { echo FAIL; exit 1; }
