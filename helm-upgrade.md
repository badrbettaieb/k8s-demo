# 🚀 Helm – Déploiement d’une nouvelle version (Rolling Update)

## 🎯 Objectif

Simuler une montée de version applicative avec Helm et comprendre le cycle complet :

- modification de version image
- upgrade Helm
- rolling update Kubernetes
- rollback en cas de problème

---

# 📦 1. Installation initiale

```bash
helm install my-nginx ./nginx-chart
```

Version initiale :

```yaml
image:
  repository: nginx
  tag: "1.25"

replicaCount: 2
```

---

# 🔄 2. Nouvelle version à déployer

On veut passer à :

- nginx 1.26
- 3 replicas

## Modification values.yaml

```yaml
replicaCount: 3

image:
  repository: nginx
  tag: "1.26"
```

---

# 🚀 3. Déploiement de la mise à jour

```bash
helm upgrade my-nginx ./nginx-chart -f values.yaml
```

---

# 🧠 4. Ce que fait Helm

Helm exécute automatiquement :

1. Compare ancienne version vs nouvelle version
2. Génère les nouveaux manifests YAML
3. Envoie les changements à Kubernetes
4. Kubernetes applique un Rolling Update

---

# 🔄 5. Ce que fait Kubernetes (Rolling Update)

- Création de nouveaux Pods (nginx:1.26)
- Suppression progressive des anciens Pods (nginx:1.25)
- Aucun arrêt de service

---

# 📊 6. Vérification

```bash
kubectl get pods
kubectl rollout status deployment my-nginx-nginx
```

---

# ⏪ 7. Rollback en cas de problème

Si la nouvelle version est instable :

```bash
helm rollback my-nginx 1
```

---

# 🧠 8. Résumé du flux Helm

```
values.yaml modifié
        ↓
helm upgrade
        ↓
Helm compare les versions
        ↓
Kubernetes Deployment mis à jour
        ↓
Rolling Update des Pods
        ↓
Service reste disponible
```

---

# ⚠️ 9. Bonnes pratiques

- Toujours utiliser `helm upgrade` (jamais delete + install)
- Tester avant déploiement :

```bash
helm upgrade --dry-run --debug my-nginx ./nginx-chart
```

- Versionner les values :
  - values-dev.yaml
  - values-prod.yaml

---

# 🚀 10. Résultat final

- Nouvelle version déployée sans interruption
- Pods remplacés progressivement
- Possibilité de rollback instantané