# 🚀 Kubernetes + Helm – TP DevOps Entreprise (Chart complet + déploiement)

## 🎯 Objectif

Ce TP permet de :

- Créer une application Kubernetes packagée avec Helm
- Comprendre la structure d’un chart Helm
- Déployer NGINX via Helm
- Personnaliser via values.yaml
- Gérer les upgrades / rollback
- Exposer via Service + Ingress

---

# 📦 1. Prérequis

```bash
kubectl version --client
helm version
minikube start
minikube addons enable ingress
```

---

# 🧱 2. Création du chart Helm

```bash
helm create nginx-chart
```

Structure générée :

```
nginx-chart/
 ├── charts/
 ├── templates/
 ├── values.yaml
 ├── Chart.yaml
```

---

# ⚙️ 3. Nettoyage du chart (simplifié TP)

Supprimer les templates inutiles :

```bash
rm -rf nginx-chart/templates/tests
rm nginx-chart/templates/hpa.yaml
rm nginx-chart/templates/serviceaccount.yaml
rm nginx-chart/templates/ingress.yaml
```

---

# 📄 4. Deployment Helm Template

## nginx-chart/templates/deployment.yaml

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
          ports:
            - containerPort: 80
```

---

# 🌐 5. Service Helm Template

## nginx-chart/templates/service.yaml

```yaml
apiVersion: v1
kind: Service
metadata:
  name: {{ .Release.Name }}-service
spec:
  selector:
    app: nginx
  ports:
    - port: 80
      targetPort: 80
  type: ClusterIP
```

---

# 🔥 6. Ingress Helm Template

## nginx-chart/templates/ingress.yaml

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: {{ .Release.Name }}-ingress
spec:
  rules:
    - host: nginx.local
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: {{ .Release.Name }}-service
                port:
                  number: 80
```

---

# ⚙️ 7. values.yaml

```yaml
replicaCount: 3

image:
  repository: nginx
  tag: "1.25"

service:
  type: ClusterIP
```

---

# 🚀 8. Installation Helm

```bash
helm install my-nginx ./nginx-chart
```

Vérification :

```bash
kubectl get pods
kubectl get svc
kubectl get ingress
```

---

# 🔄 9. Upgrade (Rolling Update via Helm)

Modifier `values.yaml` :

```yaml
image:
  tag: "1.26"
```

Appliquer :

```bash
helm upgrade my-nginx ./nginx-chart
```

---

# ⏪ 10. Rollback Helm

```bash
helm history my-nginx
helm rollback my-nginx 1
```

---

# 🌍 11. Accès via Ingress

Récupérer IP :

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

# 🧪 12. Exercice guidé

## ❓ Exercice 1
Changer le nombre de replicas à 5

### ✔️ Correction
```yaml
replicaCount: 5
```

---

## ❓ Exercice 2
Changer l’image vers nginx:1.27

### ✔️ Correction
```yaml
image:
  tag: "1.27"
```

---

## ❓ Exercice 3
Passer le service en NodePort

### ✔️ Correction

```yaml
type: NodePort
```

---

# 🧠 13. Architecture Helm

```
Helm Chart
   ↓
Deployment
   ↓
ReplicaSet
   ↓
Pods
```

---

# 🧹 14. Cleanup

```bash
helm uninstall my-nginx
```

---

# 🎓 15. Bonus (niveau entreprise)

- Ajouter ConfigMap Helm
- Ajouter Secrets Helm
- Ajouter HPA (autoscaling)
- Ajouter values per environment (dev / prod)
- Pipeline GitLab CI/CD Helm deploy
- Multi-app Helm umbrella chart