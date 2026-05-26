#!/usr/bin/env bash
# =============================================================================
# k8s-lab-generator.sh — CKA/CKAD/CKS Exam Training Lab
# Génère des scénarios Kubernetes cassés réalistes pour l'entraînement examen
# Compatibilité : kind, k3s, minikube, kubeadm
# =============================================================================

set -euo pipefail

# ─────────────────────────────────────────────────────────────────────────────
# CONFIGURATION
# ─────────────────────────────────────────────────────────────────────────────
SCRIPT_VERSION="2.0.0"
LAB_PREFIX="cka-lab"
TIMER_DEFAULT=120  # minutes
LOG_FILE="/tmp/cka-lab-$(date +%Y%m%d-%H%M%S).log"
SCENARIOS_ENABLED=(1 2 3 4 5 6 7 8 9 10 11 12 13 14 15)

# Couleurs terminal
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'

# ─────────────────────────────────────────────────────────────────────────────
# HELPERS
# ─────────────────────────────────────────────────────────────────────────────
log()  { echo -e "${CYAN}[INFO]${RESET}  $*" | tee -a "$LOG_FILE"; }
ok()   { echo -e "${GREEN}[OK]${RESET}    $*" | tee -a "$LOG_FILE"; }
warn() { echo -e "${YELLOW}[WARN]${RESET}  $*" | tee -a "$LOG_FILE"; }
err()  { echo -e "${RED}[ERROR]${RESET} $*" | tee -a "$LOG_FILE"; exit 1; }

banner() {
  echo -e "${BOLD}${BLUE}"
  cat <<'EOF'
 ██████╗██╗  ██╗ █████╗     ██╗      █████╗ ██████╗
██╔════╝██║ ██╔╝██╔══██╗    ██║     ██╔══██╗██╔══██╗
██║     █████╔╝ ███████║    ██║     ███████║██████╔╝
██║     ██╔═██╗ ██╔══██║    ██║     ██╔══██║██╔══██╗
╚██████╗██║  ██╗██║  ██║    ███████╗██║  ██║██████╔╝
 ╚═════╝╚═╝  ╚═╝╚═╝  ╚═╝    ╚══════╝╚═╝  ╚═╝╚═════╝
 Kubernetes Troubleshooting Lab  v2.0  CKA/CKAD/CKS
EOF
  echo -e "${RESET}"
}

check_deps() {
  log "Vérification des dépendances..."
  for cmd in kubectl; do
    command -v "$cmd" &>/dev/null || err "Commande manquante : $cmd"
  done
  kubectl cluster-info &>/dev/null || err "Impossible de joindre le cluster Kubernetes. Vérifiez votre kubeconfig."
  ok "Cluster Kubernetes accessible."
}

ns_create() {
  local ns="$1"
  if ! kubectl get namespace "$ns" &>/dev/null; then
    kubectl create namespace "$ns" --dry-run=client -o yaml | kubectl apply -f - &>/dev/null
    log "Namespace créé : $ns"
  else
    warn "Namespace existant, recycling : $ns"
  fi
}

wait_for_apply() {
  sleep 1  # Laisser le temps à l'API server de traiter
}

# ─────────────────────────────────────────────────────────────────────────────
# RESET COMPLET DU LAB
# ─────────────────────────────────────────────────────────────────────────────
reset_lab() {
  warn "⚠️  RESET COMPLET DU LAB en cours..."
  echo -e "${YELLOW}Suppression de tous les namespaces du lab...${RESET}"
  for i in $(seq 1 15); do
    local ns="${LAB_PREFIX}-sc$(printf '%02d' $i)"
    if kubectl get namespace "$ns" &>/dev/null; then
      kubectl delete namespace "$ns" --grace-period=0 --force &>/dev/null && \
        log "Supprimé : $ns" || warn "Impossible de supprimer : $ns"
    fi
  done
  ok "Lab resetté. Vous pouvez relancer ./k8s-lab-generator.sh deploy"
}

# ─────────────────────────────────────────────────────────────────────────────
# MODE TIMER EXAMEN
# ─────────────────────────────────────────────────────────────────────────────
start_timer() {
  local duration="${1:-$TIMER_DEFAULT}"
  local end_time=$(( $(date +%s) + duration * 60 ))

  echo -e "${BOLD}${RED}"
  echo "╔══════════════════════════════════════════╗"
  echo "║       ⏱  MODE EXAMEN ACTIVÉ              ║"
  printf "║  Durée : %-32s ║\n" "${duration} minutes"
  echo "╚══════════════════════════════════════════╝"
  echo -e "${RESET}"

  # Timer en arrière-plan
  (
    while true; do
      now=$(date +%s)
      remaining=$(( end_time - now ))
      if (( remaining <= 0 )); then
        echo -e "\n${RED}${BOLD}⛔ TEMPS ÉCOULÉ — FIN DE L'EXAMEN${RESET}"
        kill $$ 2>/dev/null
        exit 0
      fi
      mins=$(( remaining / 60 ))
      secs=$(( remaining % 60 ))
      printf "\r${YELLOW}⏱  Temps restant : %02d:%02d${RESET}  " "$mins" "$secs"
      sleep 5

      # Alertes à 30 et 10 minutes
      if (( remaining == 1800 )); then
        echo -e "\n${YELLOW}⚠️  30 minutes restantes !${RESET}"
      fi
      if (( remaining == 600 )); then
        echo -e "\n${RED}⚠️  10 minutes restantes !${RESET}"
      fi
    done
  ) &
  TIMER_PID=$!
  echo "Timer démarré (PID: $TIMER_PID). Ctrl+C pour arrêter."
  echo "Arrêt timer : kill $TIMER_PID"
}

# ─────────────────────────────────────────────────────────────────────────────
# SCÉNARIOS — DÉPLOIEMENT
# ─────────────────────────────────────────────────────────────────────────────

# SC01 — ImagePullBackOff (mauvais tag d'image)
deploy_sc01() {
  local ns="${LAB_PREFIX}-sc01"
  ns_create "$ns"
  kubectl apply -n "$ns" -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: web-frontend
  labels:
    app: web-frontend
    env: production
spec:
  containers:
  - name: nginx
    image: nginx:1.99.99-broken
    ports:
    - containerPort: 80
    resources:
      requests:
        memory: "64Mi"
        cpu: "50m"
      limits:
        memory: "128Mi"
        cpu: "100m"
EOF
  wait_for_apply
  ok "SC01 déployé : ${ns}"
}

# SC02 — CrashLoopBackOff (mauvaise commande)
deploy_sc02() {
  local ns="${LAB_PREFIX}-sc02"
  ns_create "$ns"
  kubectl apply -n "$ns" -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: app-backend
  labels:
    app: backend
spec:
  containers:
  - name: backend
    image: busybox:1.35
    command: ["/bin/sh", "-c"]
    args: ["exit 1"]
    resources:
      requests:
        memory: "32Mi"
        cpu: "25m"
EOF
  wait_for_apply
  ok "SC02 déployé : ${ns}"
}

# SC03 — Pod Pending (resources insuffisantes)
deploy_sc03() {
  local ns="${LAB_PREFIX}-sc03"
  ns_create "$ns"
  kubectl apply -n "$ns" -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: resource-hungry-pod
  labels:
    app: heavy-compute
spec:
  containers:
  - name: compute
    image: nginx:1.25
    resources:
      requests:
        memory: "999Gi"
        cpu: "9999"
      limits:
        memory: "999Gi"
        cpu: "9999"
EOF
  wait_for_apply
  ok "SC03 déployé : ${ns}"
}

# SC04 — Service avec selector incorrect
deploy_sc04() {
  local ns="${LAB_PREFIX}-sc04"
  ns_create "$ns"
  kubectl apply -n "$ns" -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: api-server
  labels:
    app: api-server
    version: v2
spec:
  containers:
  - name: api
    image: nginx:1.25
    ports:
    - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: api-service
spec:
  selector:
    app: api-server
    version: v1
  ports:
  - protocol: TCP
    port: 80
    targetPort: 8080
  type: ClusterIP
EOF
  wait_for_apply
  ok "SC04 déployé : ${ns}"
}

# SC05 — Deployment avec replicas=0
deploy_sc05() {
  local ns="${LAB_PREFIX}-sc05"
  ns_create "$ns"
  kubectl apply -n "$ns" -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payment-service
  labels:
    app: payment
spec:
  replicas: 0
  selector:
    matchLabels:
      app: payment
  template:
    metadata:
      labels:
        app: payment
    spec:
      containers:
      - name: payment
        image: nginx:1.25
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: payment-svc
spec:
  selector:
    app: payment
  ports:
  - port: 80
    targetPort: 80
EOF
  wait_for_apply
  ok "SC05 déployé : ${ns}"
}

# SC06 — Pod avec ConfigMap manquant (envFrom)
deploy_sc06() {
  local ns="${LAB_PREFIX}-sc06"
  ns_create "$ns"
  kubectl apply -n "$ns" -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: config-app
  labels:
    app: config-app
spec:
  containers:
  - name: app
    image: busybox:1.35
    command: ["/bin/sh", "-c", "env && sleep 3600"]
    envFrom:
    - configMapRef:
        name: app-config
EOF
  wait_for_apply
  ok "SC06 déployé : ${ns}"
}

# SC07 — Pod avec Secret manquant (volume)
deploy_sc07() {
  local ns="${LAB_PREFIX}-sc07"
  ns_create "$ns"
  kubectl apply -n "$ns" -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: secure-app
  labels:
    app: secure
spec:
  containers:
  - name: app
    image: nginx:1.25
    volumeMounts:
    - name: secret-vol
      mountPath: /etc/secrets
      readOnly: true
  volumes:
  - name: secret-vol
    secret:
      secretName: db-credentials
EOF
  wait_for_apply
  ok "SC07 déployé : ${ns}"
}

# SC08 — Liveness Probe qui échoue (mauvais port)
deploy_sc08() {
  local ns="${LAB_PREFIX}-sc08"
  ns_create "$ns"
  kubectl apply -n "$ns" -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: probe-victim
  labels:
    app: probe-app
spec:
  containers:
  - name: app
    image: nginx:1.25
    ports:
    - containerPort: 80
    livenessProbe:
      httpGet:
        path: /healthz
        port: 9999
      initialDelaySeconds: 3
      periodSeconds: 5
      failureThreshold: 3
    readinessProbe:
      httpGet:
        path: /ready
        port: 9998
      initialDelaySeconds: 5
      periodSeconds: 5
EOF
  wait_for_apply
  ok "SC08 déployé : ${ns}"
}

# SC09 — InitContainer qui échoue
deploy_sc09() {
  local ns="${LAB_PREFIX}-sc09"
  ns_create "$ns"
  kubectl apply -n "$ns" -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: init-broken
  labels:
    app: init-app
spec:
  initContainers:
  - name: init-db-check
    image: busybox:1.35
    command: ['sh', '-c', 'until nc -z db-service 5432; do echo "Waiting for DB..."; sleep 2; done']
  containers:
  - name: main-app
    image: nginx:1.25
    ports:
    - containerPort: 80
EOF
  wait_for_apply
  ok "SC09 déployé : ${ns}"
}

# SC10 — NodeSelector impossible (label de nœud inexistant)
deploy_sc10() {
  local ns="${LAB_PREFIX}-sc10"
  ns_create "$ns"
  kubectl apply -n "$ns" -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: gpu-workload
  labels:
    app: ml-inference
spec:
  nodeSelector:
    hardware: gpu-v100
    zone: gpu-only
  containers:
  - name: inference
    image: nginx:1.25
    resources:
      requests:
        memory: "256Mi"
        cpu: "500m"
EOF
  wait_for_apply
  ok "SC10 déployé : ${ns}"
}

# SC11 — Deployment avec mauvais containerPort + Service port mismatch
deploy_sc11() {
  local ns="${LAB_PREFIX}-sc11"
  ns_create "$ns"
  kubectl apply -n "$ns" -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: webapp
  labels:
    app: webapp
spec:
  replicas: 3
  selector:
    matchLabels:
      app: webapp
  template:
    metadata:
      labels:
        app: webapp
    spec:
      containers:
      - name: webapp
        image: nginx:1.25
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: webapp-svc
spec:
  selector:
    app: webapp
  ports:
  - protocol: TCP
    port: 80
    targetPort: 8080
  type: NodePort
EOF
  wait_for_apply
  ok "SC11 déployé : ${ns}"
}

# SC12 — PersistentVolumeClaim en Pending (StorageClass inexistante)
deploy_sc12() {
  local ns="${LAB_PREFIX}-sc12"
  ns_create "$ns"
  kubectl apply -n "$ns" -f - <<'EOF'
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: data-pvc
spec:
  accessModes:
  - ReadWriteOnce
  storageClassName: premium-ssd-v2
  resources:
    requests:
      storage: 50Gi
---
apiVersion: v1
kind: Pod
metadata:
  name: stateful-app
  labels:
    app: stateful
spec:
  containers:
  - name: db
    image: postgres:15
    env:
    - name: POSTGRES_PASSWORD
      value: "testpassword"
    volumeMounts:
    - name: data
      mountPath: /var/lib/postgresql/data
  volumes:
  - name: data
    persistentVolumeClaim:
      claimName: data-pvc
EOF
  wait_for_apply
  ok "SC12 déployé : ${ns}"
}

# SC13 — CrashLoopBackOff (OOMKilled simulé avec limits trop basses)
deploy_sc13() {
  local ns="${LAB_PREFIX}-sc13"
  ns_create "$ns"
  kubectl apply -n "$ns" -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: memory-hog
  labels:
    app: memory-app
spec:
  containers:
  - name: stress
    image: busybox:1.35
    command: ["/bin/sh", "-c"]
    args:
    - |
      while true; do
        dd if=/dev/zero of=/tmp/fill bs=1M count=200 2>/dev/null || true
        sleep 1
      done
    resources:
      requests:
        memory: "16Mi"
        cpu: "10m"
      limits:
        memory: "16Mi"
        cpu: "10m"
EOF
  wait_for_apply
  ok "SC13 déployé : ${ns}"
}

# SC14 — Deployment avec image privée sans imagePullSecret
deploy_sc14() {
  local ns="${LAB_PREFIX}-sc14"
  ns_create "$ns"
  kubectl apply -n "$ns" -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: private-app
  labels:
    app: private
spec:
  replicas: 2
  selector:
    matchLabels:
      app: private
  template:
    metadata:
      labels:
        app: private
    spec:
      containers:
      - name: app
        image: private-registry.company.internal/myapp:latest
        ports:
        - containerPort: 3000
EOF
  wait_for_apply
  ok "SC14 déployé : ${ns}"
}

# SC15 — Pod avec Taint/Toleration manquante
deploy_sc15() {
  local ns="${LAB_PREFIX}-sc15"
  ns_create "$ns"
  # Récupérer le premier nœud disponible
  local node
  node=$(kubectl get nodes --no-headers -o custom-columns=":metadata.name" | head -1)

  if [[ -z "$node" ]]; then
    warn "Aucun nœud trouvé, SC15 partiel."
  else
    # Appliquer un taint sur le nœud (sera nettoyé au reset)
    kubectl taint node "$node" dedicated=critical:NoSchedule --overwrite &>/dev/null || \
      warn "Taint déjà présent ou impossible à appliquer sur ${node}"
  fi

  kubectl apply -n "$ns" -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: critical-service
  labels:
    app: critical
    tier: backend
spec:
  containers:
  - name: critical
    image: nginx:1.25
    ports:
    - containerPort: 443
    resources:
      requests:
        memory: "64Mi"
        cpu: "50m"
EOF
  wait_for_apply
  ok "SC15 déployé : ${ns}"
}

# ─────────────────────────────────────────────────────────────────────────────
# DÉPLOIEMENT DE TOUS LES SCÉNARIOS
# ─────────────────────────────────────────────────────────────────────────────
deploy_all() {
  log "Déploiement de ${#SCENARIOS_ENABLED[@]} scénarios CKA..."
  echo ""

  local count=0
  for sc in "${SCENARIOS_ENABLED[@]}"; do
    local fn="deploy_sc$(printf '%02d' $sc)"
    if declare -f "$fn" > /dev/null; then
      printf "${BOLD}[%02d/%02d]${RESET} Déploiement SC%02d... " \
        "$((count+1))" "${#SCENARIOS_ENABLED[@]}" "$sc"
      $fn
      (( count++ ))
    else
      warn "Scénario SC$(printf '%02d' $sc) non défini, ignoré."
    fi
  done

  echo ""
  echo -e "${GREEN}${BOLD}════════════════════════════════════════${RESET}"
  echo -e "${GREEN}${BOLD}  ✓ ${count} scénarios déployés avec succès  ${RESET}"
  echo -e "${GREEN}${BOLD}════════════════════════════════════════${RESET}"
  echo ""
  echo -e "Namespaces créés :"
  kubectl get namespaces | grep "${LAB_PREFIX}" | awk '{printf "  • %s\n", $1}'
  echo ""
  echo -e "${YELLOW}Fichiers de référence :${RESET}"
  echo -e "  📋 Questions  → cka-lab-questions.md"
  echo -e "  ✅ Corrections → cka-lab-corrections.md"
  echo ""
}

# ─────────────────────────────────────────────────────────────────────────────
# STATUS DU LAB
# ─────────────────────────────────────────────────────────────────────────────
status_lab() {
  echo -e "${BOLD}${BLUE}═══════════════════════════════════════════${RESET}"
  echo -e "${BOLD}         STATUS DES SCÉNARIOS CKA          ${RESET}"
  echo -e "${BOLD}${BLUE}═══════════════════════════════════════════${RESET}"

  for i in $(seq 1 15); do
    local ns="${LAB_PREFIX}-sc$(printf '%02d' $i)"
    if kubectl get namespace "$ns" &>/dev/null; then
      local pods_total pods_running pods_error
      pods_total=$(kubectl get pods -n "$ns" --no-headers 2>/dev/null | wc -l | tr -d ' ')
      pods_running=$(kubectl get pods -n "$ns" --no-headers 2>/dev/null | grep -c "Running" || true)
      pods_error=$(kubectl get pods -n "$ns" --no-headers 2>/dev/null | grep -vE "Running|Completed" | wc -l | tr -d ' ')

      local status_icon
      if (( pods_error > 0 )); then
        status_icon="${RED}🔴 BROKEN${RESET}"
      elif (( pods_running > 0 )); then
        status_icon="${GREEN}🟢 OK${RESET}"
      else
        status_icon="${YELLOW}🟡 PENDING${RESET}"
      fi

      printf "  SC%02d  %-30s  pods: %s/%s  %b\n" \
        "$i" "$ns" "$pods_running" "$pods_total" "$status_icon"
    else
      printf "  SC%02d  ${YELLOW}%-30s  [non déployé]${RESET}\n" "$i" "${ns}"
    fi
  done
  echo ""
}

# ─────────────────────────────────────────────────────────────────────────────
# VALIDATION D'UN SCÉNARIO SPÉCIFIQUE
# ─────────────────────────────────────────────────────────────────────────────
validate_sc() {
  local sc_num="$1"
  local ns="${LAB_PREFIX}-sc$(printf '%02d' $sc_num)"

  echo -e "${BOLD}Validation du scénario SC$(printf '%02d' $sc_num) — Namespace: ${ns}${RESET}"
  echo "───────────────────────────────────────────"

  case "$sc_num" in
    1)
      echo -n "  Pod web-frontend Running ? "
      kubectl get pod web-frontend -n "$ns" --no-headers 2>/dev/null | grep -q "Running" \
        && echo -e "${GREEN}✓ OUI${RESET}" || echo -e "${RED}✗ NON${RESET}"
      ;;
    2)
      echo -n "  Pod app-backend Running (pas CrashLoop) ? "
      kubectl get pod app-backend -n "$ns" --no-headers 2>/dev/null | grep -q "Running" \
        && echo -e "${GREEN}✓ OUI${RESET}" || echo -e "${RED}✗ NON${RESET}"
      ;;
    3)
      echo -n "  Pod resource-hungry-pod Scheduled ? "
      kubectl get pod resource-hungry-pod -n "$ns" --no-headers 2>/dev/null | grep -qv "Pending" \
        && echo -e "${GREEN}✓ OUI${RESET}" || echo -e "${RED}✗ NON (toujours Pending)${RESET}"
      ;;
    4)
      echo -n "  Service api-service a des Endpoints ? "
      local ep
      ep=$(kubectl get endpoints api-service -n "$ns" --no-headers 2>/dev/null | awk '{print $2}')
      [[ "$ep" != "<none>" && -n "$ep" ]] \
        && echo -e "${GREEN}✓ OUI ($ep)${RESET}" || echo -e "${RED}✗ NON (aucun endpoint)${RESET}"
      ;;
    5)
      echo -n "  Deployment payment-service replicas > 0 ? "
      local replicas
      replicas=$(kubectl get deployment payment-service -n "$ns" --no-headers 2>/dev/null | awk '{print $4}')
      (( replicas > 0 )) \
        && echo -e "${GREEN}✓ OUI (replicas: ${replicas})${RESET}" \
        || echo -e "${RED}✗ NON (replicas: ${replicas})${RESET}"
      ;;
    6)
      echo -n "  ConfigMap app-config existe ? "
      kubectl get configmap app-config -n "$ns" &>/dev/null \
        && echo -e "${GREEN}✓ OUI${RESET}" || echo -e "${RED}✗ NON${RESET}"
      echo -n "  Pod config-app Running ? "
      kubectl get pod config-app -n "$ns" --no-headers 2>/dev/null | grep -q "Running" \
        && echo -e "${GREEN}✓ OUI${RESET}" || echo -e "${RED}✗ NON${RESET}"
      ;;
    7)
      echo -n "  Secret db-credentials existe ? "
      kubectl get secret db-credentials -n "$ns" &>/dev/null \
        && echo -e "${GREEN}✓ OUI${RESET}" || echo -e "${RED}✗ NON${RESET}"
      echo -n "  Pod secure-app Running ? "
      kubectl get pod secure-app -n "$ns" --no-headers 2>/dev/null | grep -q "Running" \
        && echo -e "${GREEN}✓ OUI${RESET}" || echo -e "${RED}✗ NON${RESET}"
      ;;
    8)
      echo -n "  Pod probe-victim Running et stable ? "
      local restarts
      restarts=$(kubectl get pod probe-victim -n "$ns" --no-headers 2>/dev/null | awk '{print $4}')
      kubectl get pod probe-victim -n "$ns" --no-headers 2>/dev/null | grep -q "Running" \
        && echo -e "${GREEN}✓ Running (restarts: ${restarts:-?})${RESET}" \
        || echo -e "${RED}✗ NON${RESET}"
      ;;
    9)
      echo -n "  Pod init-broken Running (init terminé) ? "
      kubectl get pod init-broken -n "$ns" --no-headers 2>/dev/null | grep -q "Running" \
        && echo -e "${GREEN}✓ OUI${RESET}" || echo -e "${RED}✗ NON (init bloqué)${RESET}"
      ;;
    10)
      echo -n "  Pod gpu-workload schedulé (pas Pending) ? "
      kubectl get pod gpu-workload -n "$ns" --no-headers 2>/dev/null | grep -qv "Pending" \
        && echo -e "${GREEN}✓ OUI${RESET}" || echo -e "${RED}✗ NON (toujours Pending)${RESET}"
      ;;
    11)
      echo -n "  Service webapp-svc targetPort correct (80) ? "
      local tp
      tp=$(kubectl get service webapp-svc -n "$ns" -o jsonpath='{.spec.ports[0].targetPort}' 2>/dev/null)
      [[ "$tp" == "80" ]] \
        && echo -e "${GREEN}✓ OUI (targetPort: 80)${RESET}" \
        || echo -e "${RED}✗ NON (targetPort: ${tp})${RESET}"
      ;;
    12)
      echo -n "  PVC data-pvc Bound ? "
      local pvc_status
      pvc_status=$(kubectl get pvc data-pvc -n "$ns" --no-headers 2>/dev/null | awk '{print $2}')
      [[ "$pvc_status" == "Bound" ]] \
        && echo -e "${GREEN}✓ OUI${RESET}" || echo -e "${RED}✗ NON (${pvc_status:-absent})${RESET}"
      ;;
    13)
      echo -n "  Pod memory-hog Running sans OOMKill ? "
      kubectl get pod memory-hog -n "$ns" --no-headers 2>/dev/null | grep -q "Running" \
        && echo -e "${GREEN}✓ OUI${RESET}" || echo -e "${RED}✗ NON${RESET}"
      ;;
    14)
      echo -n "  Deployment private-app a des pods Running ? "
      local ready
      ready=$(kubectl get deployment private-app -n "$ns" --no-headers 2>/dev/null | awk '{print $4}')
      (( ready > 0 )) \
        && echo -e "${GREEN}✓ OUI (ready: ${ready})${RESET}" \
        || echo -e "${RED}✗ NON (ready: ${ready:-0})${RESET}"
      ;;
    15)
      echo -n "  Pod critical-service Running (taint toléré) ? "
      kubectl get pod critical-service -n "$ns" --no-headers 2>/dev/null | grep -q "Running" \
        && echo -e "${GREEN}✓ OUI${RESET}" || echo -e "${RED}✗ NON (Pending ou éviction)${RESET}"
      ;;
    *)
      warn "Scénario inconnu : SC${sc_num}"
      ;;
  esac
  echo ""
}

validate_all() {
  echo -e "${BOLD}${BLUE}═══════════════════════════════════════════${RESET}"
  echo -e "${BOLD}       VALIDATION DE TOUS LES SCÉNARIOS     ${RESET}"
  echo -e "${BOLD}${BLUE}═══════════════════════════════════════════${RESET}"
  echo ""
  local passed=0 failed=0
  for i in $(seq 1 15); do
    local ns="${LAB_PREFIX}-sc$(printf '%02d' $i)"
    kubectl get namespace "$ns" &>/dev/null && validate_sc "$i"
  done
}

# ─────────────────────────────────────────────────────────────────────────────
# NETTOYAGE DES TAINTS (pour reset propre)
# ─────────────────────────────────────────────────────────────────────────────
cleanup_taints() {
  log "Nettoyage des taints sur les nœuds..."
  for node in $(kubectl get nodes --no-headers -o custom-columns=":metadata.name"); do
    kubectl taint node "$node" dedicated:NoSchedule- &>/dev/null || true
    kubectl taint node "$node" dedicated=critical:NoSchedule- &>/dev/null || true
  done
  ok "Taints nettoyés."
}

# ─────────────────────────────────────────────────────────────────────────────
# USAGE & MAIN
# ─────────────────────────────────────────────────────────────────────────────
usage() {
  echo -e "${BOLD}Usage:${RESET} $0 <commande> [options]"
  echo ""
  echo -e "${BOLD}Commandes:${RESET}"
  echo "  deploy              Déploie tous les scénarios cassés"
  echo "  deploy sc<N>        Déploie uniquement le scénario N (ex: deploy sc03)"
  echo "  reset               Supprime tous les namespaces du lab"
  echo "  status              Affiche l'état de chaque scénario"
  echo "  validate            Valide toutes les corrections"
  echo "  validate sc<N>      Valide uniquement le scénario N"
  echo "  timer [minutes]     Lance le timer examen (défaut: 120 min)"
  echo "  help                Affiche cette aide"
  echo ""
  echo -e "${BOLD}Exemples:${RESET}"
  echo "  $0 deploy               # Déploie tout le lab"
  echo "  $0 deploy sc01          # Déploie uniquement SC01"
  echo "  $0 timer 90             # Timer de 90 minutes"
  echo "  $0 validate sc04        # Valide votre correction du SC04"
  echo "  $0 reset                # Remet à zéro le lab"
  echo ""
}

main() {
  banner
  check_deps

  local cmd="${1:-help}"
  shift || true

  case "$cmd" in
    deploy)
      if [[ $# -gt 0 && "$1" =~ ^sc([0-9]+)$ ]]; then
        local sc_num="${BASH_REMATCH[1]}"
        local fn="deploy_sc$(printf '%02d' "$sc_num")"
        declare -f "$fn" > /dev/null || err "Scénario SC${sc_num} non défini."
        $fn
      else
        deploy_all
      fi
      ;;
    reset)
      cleanup_taints
      reset_lab
      ;;
    status)
      status_lab
      ;;
    validate)
      if [[ $# -gt 0 && "$1" =~ ^sc([0-9]+)$ ]]; then
        validate_sc "${BASH_REMATCH[1]}"
      else
        validate_all
      fi
      ;;
    timer)
      start_timer "${1:-$TIMER_DEFAULT}"
      ;;
    help|--help|-h)
      usage
      ;;
    *)
      warn "Commande inconnue : $cmd"
      usage
      exit 1
      ;;
  esac
}

main "$@"
