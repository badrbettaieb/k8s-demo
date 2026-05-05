# 🚀 Kubernetes + Helm – TP DevOps Entreprise (Production Ready)

## 🎯 Objectif

Ce TP couvre :

- Déploiement Helm production-ready
- Gestion des templates sécurisés (anti nil pointer)
- Ingress HTTP
- HTTPRoute (Gateway API optionnel)
- Rolling update via Helm
- Rollback Helm
- Gestion des environnements (dev / prod)

---

# 📁 1. Structure du chart

```
nginx-chart/
├── Chart.yaml
├── values.yaml
├── templates/
│   ├── deployment.yaml
│   ├── service.yaml
│   ├── ingress.yaml
│   └── httproute.yaml
```

---

# ⚙️ 2. Chart.yaml

```yaml
apiVersion: v2
name: nginx-chart
description: Production-ready NGINX Helm Chart
type: application
version: 1.0.0
appVersion: "1.25"
```

---

# ⚙️ 3. values.yaml (safe default)

```yaml
replicaCount: 2

image:
  repository: nginx
  tag: "1.25"
  pullPolicy: IfNotPresent

service:
  type: ClusterIP
  port: 80

ingress:
  enabled: true
  host: nginx.local

httpRoute:
  enabled: false

resources:
  requests:
    cpu: "100m"
    memory: "128Mi"
  limits:
    cpu: "500m"
    memory: "256Mi"
```

---

# 🚀 4. Deployment (production safe)

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ .Release.Name }}-nginx
spec:
  replicas: {{ .Values.replicaCount }}
  selector:
    matchLabels:
      app: nginx
  template:
    metadata:
      labels:
        app: nginx
    spec:
      containers:
        - name: nginx
          image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"
          imagePullPolicy: {{ .Values.image.pullPolicy }}
          ports:
            - containerPort: 80
          resources:
{{ toYaml .Values.resources | nindent 12 }}
```

---

# 🌐 5. Service

```yaml
apiVersion: v1
kind: Service
metadata:
  name: {{ .Release.Name }}-service
spec:
  type: {{ .Values.service.type }}
  selector:
    app: nginx
  ports:
    - port: {{ .Values.service.port }}
      targetPort: 80
```

---

# 🌍 6. Ingress (safe condition)

```yaml
{{- if .Values.ingress.enabled }}
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: {{ .Release.Name }}-ingress
spec:
  rules:
    - host: {{ .Values.ingress.host }}
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: {{ .Release.Name }}-service
                port:
                  number: {{ .Values.service.port }}
{{- end }}
```

---

# ⚡ 7. HTTPRoute (safe anti-crash)

👉 Correction du problème initial (nil pointer fixé)

```yaml
{{- if and .Values.httpRoute .Values.httpRoute.enabled }}
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: {{ .Release.Name }}-httproute
spec:
  parentRefs:
    - name: gateway
  rules:
    - backendRefs:
        - name: {{ .Release.Name }}-service
          port: {{ .Values.service.port }}
{{- end }}
```

---

# 🚀 8. Installation Helm

```bash
helm install nginx-prod ./nginx-chart
```

---

# 🔍 9. Vérification

```bash
kubectl get pods
kubectl get svc
kubectl get ingress
```

---

# 🔄 10. Upgrade (Rolling Update)

Modifier image :

```yaml
image:
  tag: "1.26"
```

Appliquer :

```bash
helm upgrade nginx-prod ./nginx-chart
```

---

# ⏪ 11. Rollback

```bash
helm history nginx-prod
helm rollback nginx-prod 1
```

---

# 🧪 12. Dry-run (bonne pratique production)

```bash
helm template nginx-prod ./nginx-chart
```

```bash
helm install nginx-prod ./nginx-chart --dry-run --debug
```

---

# 🌍 13. Accès Ingress

```bash
minikube ip
```

Ajouter dans `/etc/hosts` :

```
<MINIKUBE_IP> nginx.local
```

Accès :

```
http://nginx.local
```

---

# 🧠 14. Bonnes pratiques appliquées

✔ Protection nil pointer (`and .Values.x .Values.x.enabled`)  
✔ Ingress optionnel  
✔ HTTPRoute désactivable  
✔ Resources CPU/MEM définies  
✔ ImagePullPolicy explicite  
✔ Séparation des environnements possible  
✔ Helm upgrade/rollback maîtrisé  
✔ Dry-run obligatoire en production  

---

# 🧪 15. Exercices DevOps

## Exercice 1
Passer replicas à 5

## Correction
```yaml
replicaCount: 5
```

---

## Exercice 2
Activer HTTPRoute

## Correction
```yaml
httpRoute:
  enabled: true
```

---

## Exercice 3
Changer image en nginx:1.27

## Correction
```yaml
image:
  tag: "1.27"
```

---

# 🧹 16. Cleanup

```bash
helm uninstall nginx-prod
```

---