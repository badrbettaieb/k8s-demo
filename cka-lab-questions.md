# 📋 CKA Troubleshooting Lab — Questions

> **Instructions examen** : Travaillez de façon autonome, sans aide extérieure.
> Utilisez uniquement `kubectl`, `vi`/`nano`, et la documentation officielle Kubernetes (`kubernetes.io/docs`).
> Chaque scénario est isolé dans son propre namespace.
> Durée recommandée : **120 minutes** pour les 15 scénarios.

---

## 🚀 Démarrage du lab

```bash
# Déployer tous les scénarios
./k8s-lab-generator.sh deploy

# Lancer le timer examen (120 min par défaut)
./k8s-lab-generator.sh timer 120

# Valider une correction spécifique
./k8s-lab-generator.sh validate sc01
```

---

## Scénario SC01 — Namespace : `cka-lab-sc01`

**Poids estimé : 4%**

Un pod applicatif a été déployé en production mais ne démarre pas.
L'équipe de développement a récemment mis à jour la version de l'image Docker.

### Tâches

1. Identifiez pourquoi le pod `web-frontend` est en erreur dans le namespace `cka-lab-sc01`.
2. Corrigez le problème pour que le pod soit dans l'état `Running`.
3. Utilisez l'image `nginx:1.25` comme version stable de référence.

### Commandes de validation

```bash
kubectl get pod web-frontend -n cka-lab-sc01
./k8s-lab-generator.sh validate sc01
```

---

## Scénario SC02 — Namespace : `cka-lab-sc02`

**Poids estimé : 4%**

Un service backend est en `CrashLoopBackOff`. Les développeurs signalent qu'il n'a jamais démarré correctement depuis son déploiement ce matin.

### Tâches

1. Diagnostiquez la cause du `CrashLoopBackOff` sur le pod `app-backend`.
2. Corrigez la commande du conteneur pour qu'il reste actif (la tâche du pod est de rester en vie indéfiniment).
3. La commande finale doit maintenir le pod en état `Running` sans sortie d'erreur.

### Commandes de validation

```bash
kubectl get pod app-backend -n cka-lab-sc02
kubectl logs app-backend -n cka-lab-sc02
./k8s-lab-generator.sh validate sc02
```

---

## Scénario SC03 — Namespace : `cka-lab-sc03`

**Poids estimé : 5%**

Un pod de calcul est bloqué en état `Pending` depuis 30 minutes. Aucun nœud ne l'accepte.

### Tâches

1. Identifiez précisément pourquoi le pod `resource-hungry-pod` ne peut pas être schedulé.
2. Corrigez le pod pour qu'il puisse être déployé sur le cluster avec des ressources réalistes : `memory: 64Mi` / `cpu: 100m` en requests, et `memory: 128Mi` / `cpu: 200m` en limits.
3. Vérifiez qu'il passe à l'état `Running` après la correction.

### Commandes de validation

```bash
kubectl describe pod resource-hungry-pod -n cka-lab-sc03
./k8s-lab-generator.sh validate sc03
```

---

## Scénario SC04 — Namespace : `cka-lab-sc04`

**Poids estimé : 6%**

Un service Kubernetes est incapable de router le trafic vers le pod correspondant. Les utilisateurs reçoivent des erreurs de connexion refusée.

### Tâches

1. Vérifiez le service `api-service` dans le namespace `cka-lab-sc04`.
2. Identifiez les deux problèmes qui empêchent le routage du trafic vers le pod `api-server`.
3. Corrigez le service pour qu'il ait des Endpoints valides et que le port soit correct (`80`).

> **Indice** : Examinez attentivement les labels du pod et la configuration du service.

### Commandes de validation

```bash
kubectl get endpoints api-service -n cka-lab-sc04
kubectl describe service api-service -n cka-lab-sc04
./k8s-lab-generator.sh validate sc04
```

---

## Scénario SC05 — Namespace : `cka-lab-sc05`

**Poids estimé : 4%**

Le service `payment-service` est complètement indisponible. Aucun pod n'est en cours d'exécution.

### Tâches

1. Identifiez pourquoi aucun pod du Deployment `payment-service` n'est actif.
2. Corrigez le Deployment pour que **3 réplicas** soient en cours d'exécution.
3. Confirmez que le service `payment-svc` possède des endpoints actifs.

### Commandes de validation

```bash
kubectl get deployment payment-service -n cka-lab-sc05
kubectl get endpoints payment-svc -n cka-lab-sc05
./k8s-lab-generator.sh validate sc05
```

---

## Scénario SC06 — Namespace : `cka-lab-sc06`

**Poids estimé : 5%**

Un pod applicatif refuse de démarrer. Il dépend d'une configuration externe qui semble manquante.

### Tâches

1. Diagnostiquez pourquoi le pod `config-app` ne passe pas à l'état `Running`.
2. Créez la ressource manquante avec les données de configuration suivantes :
   - `APP_ENV=production`
   - `APP_PORT=8080`
   - `LOG_LEVEL=info`
3. Vérifiez que le pod démarre correctement et que les variables d'environnement sont bien injectées.

### Commandes de validation

```bash
kubectl get pod config-app -n cka-lab-sc06
kubectl exec config-app -n cka-lab-sc06 -- env | grep APP
./k8s-lab-generator.sh validate sc06
```

---

## Scénario SC07 — Namespace : `cka-lab-sc07`

**Poids estimé : 5%**

Un pod sécurisé ne démarre pas. Il a besoin de monter des credentials de base de données depuis un stockage sécurisé.

### Tâches

1. Identifiez la ressource manquante qui bloque le démarrage du pod `secure-app`.
2. Créez cette ressource avec les données suivantes (encodage Base64 obligatoire) :
   - `username: admin`
   - `password: S3cur3P@ss!`
   - `host: postgres.internal`
3. Vérifiez que le pod démarre et que les fichiers sont bien montés dans `/etc/secrets`.

### Commandes de validation

```bash
kubectl get pod secure-app -n cka-lab-sc07
kubectl exec secure-app -n cka-lab-sc07 -- ls /etc/secrets
./k8s-lab-generator.sh validate sc07
```

---

## Scénario SC08 — Namespace : `cka-lab-sc08`

**Poids estimé : 6%**

Un pod nginx est en état `Running` mais se redémarre régulièrement sans raison apparente. Les utilisateurs signalent des interruptions de service toutes les quelques secondes.

### Tâches

1. Analysez les health checks du pod `probe-victim` et identifiez les problèmes.
2. Corrigez la **liveness probe** pour qu'elle vérifie le port `80` (HTTP GET `/`).
3. Corrigez la **readiness probe** pour qu'elle vérifie le port `80` (HTTP GET `/`).
4. Le pod doit rester stable sans redémarrages intempestifs.

### Commandes de validation

```bash
kubectl describe pod probe-victim -n cka-lab-sc08
kubectl get pod probe-victim -n cka-lab-sc08 -w
./k8s-lab-generator.sh validate sc08
```

---

## Scénario SC09 — Namespace : `cka-lab-sc09`

**Poids estimé : 5%**

Un pod est bloqué en état `Init:0/1`. Le conteneur principal ne démarre jamais car l'initContainer attend indéfiniment.

### Tâches

1. Identifiez ce que l'initContainer `init-db-check` attend et pourquoi il échoue.
2. Le service qu'il attend n'existe pas et n'existera pas. Modifiez l'initContainer pour qu'il vérifie simplement que le fichier `/tmp/ready` existe (créez ce fichier dans le même script).
3. Vérifiez que le pod `init-broken` passe finalement à l'état `Running`.

### Commandes de validation

```bash
kubectl get pod init-broken -n cka-lab-sc09
kubectl logs init-broken -n cka-lab-sc09 -c init-db-check
./k8s-lab-generator.sh validate sc09
```

---

## Scénario SC10 — Namespace : `cka-lab-sc10`

**Poids estimé : 5%**

Un pod de workload ML est en `Pending` depuis sa création. Aucun nœud ne le prend en charge.

### Tâches

1. Identifiez pourquoi le pod `gpu-workload` ne peut pas être schedulé.
2. Corrigez le pod en supprimant les contraintes de `nodeSelector` impossibles.
3. Ajoutez à la place une simple annotation `description: "gpu-simulation"` sur le pod.
4. Le pod doit être schedulé et passer en `Running`.

### Commandes de validation

```bash
kubectl describe pod gpu-workload -n cka-lab-sc10
./k8s-lab-generator.sh validate sc10
```

---

## Scénario SC11 — Namespace : `cka-lab-sc11`

**Poids estimé : 6%**

Un Deployment de 3 réplicas est en cours d'exécution mais les utilisateurs ne peuvent pas accéder à l'application via le service. Le trafic ne parvient pas aux pods.

### Tâches

1. Vérifiez que le Deployment `webapp` et ses pods sont bien en `Running`.
2. Identifiez le problème de configuration du service `webapp-svc`.
3. Corrigez le service pour qu'il route correctement le trafic vers les pods nginx (port `80`).
4. Vérifiez que les endpoints sont bien populés après correction.

### Commandes de validation

```bash
kubectl get endpoints webapp-svc -n cka-lab-sc11
kubectl describe service webapp-svc -n cka-lab-sc11
./k8s-lab-generator.sh validate sc11
```

---

## Scénario SC12 — Namespace : `cka-lab-sc12`

**Poids estimé : 7%**

Une application stateful ne démarre pas. Son pod est en `Pending` à cause d'un problème de stockage persistant.

### Tâches

1. Analysez pourquoi le pod `stateful-app` est en `Pending`.
2. Identifiez la cause racine au niveau du PersistentVolumeClaim `data-pvc`.
3. Recréez le PVC avec une `storageClassName` disponible sur votre cluster (utilisez `standard` ou `local-path` selon votre environnement).
4. Vérifiez que le PVC passe à l'état `Bound` et que le pod démarre.

> **Note** : Listez les StorageClasses disponibles avec `kubectl get storageclass`

### Commandes de validation

```bash
kubectl get pvc -n cka-lab-sc12
kubectl get pod stateful-app -n cka-lab-sc12
./k8s-lab-generator.sh validate sc12
```

---

## Scénario SC13 — Namespace : `cka-lab-sc13`

**Poids estimé : 5%**

Un pod est en `CrashLoopBackOff` ou subit des redémarrages répétés. L'analyse indique des problèmes de ressources mémoire.

### Tâches

1. Analysez le pod `memory-hog` et identifiez le problème de ressources.
2. Vérifiez la raison des redémarrages avec les outils appropriés (incluez les pods précédents).
3. Corrigez les limites mémoire du pod : `requests: 256Mi` et `limits: 512Mi`.
4. Le pod doit se stabiliser en `Running`.

### Commandes de validation

```bash
kubectl describe pod memory-hog -n cka-lab-sc13
kubectl get pod memory-hog -n cka-lab-sc13
./k8s-lab-generator.sh validate sc13
```

---

## Scénario SC14 — Namespace : `cka-lab-sc14`

**Poids estimé : 6%**

Un Deployment utilisant une image depuis un registry privé ne parvient pas à pull l'image. Les pods sont en `ImagePullBackOff`.

### Tâches

1. Identifiez pourquoi les pods du Deployment `private-app` ne peuvent pas démarrer.
2. Créez un Secret de type `docker-registry` nommé `registry-secret` avec les credentials suivants :
   - Server : `private-registry.company.internal`
   - Username : `devops-bot`
   - Password : `MyR3g1stryP@ss`
   - Email : `devops@company.internal`
3. Mettez à jour le Deployment pour utiliser ce secret via `imagePullSecrets`.

> **Note** : Pour cet exercice, le registry n'existe pas réellement. L'objectif est de démontrer la configuration correcte de `imagePullSecrets`. Utilisez une image publique accessible (`nginx:1.25`) après avoir ajouté le secret.

### Commandes de validation

```bash
kubectl get secret registry-secret -n cka-lab-sc14
kubectl describe deployment private-app -n cka-lab-sc14
./k8s-lab-generator.sh validate sc14
```

---

## Scénario SC15 — Namespace : `cka-lab-sc15`

**Poids estimé : 7%**

Un pod critique est en `Pending`. Les événements du cluster suggèrent un problème lié à la politique de scheduling des nœuds.

### Tâches

1. Analysez pourquoi le pod `critical-service` ne peut pas être schedulé.
2. Identifiez le(s) Taint(s) présent(s) sur le(s) nœud(s) du cluster.
3. Ajoutez la Toleration appropriée au pod `critical-service` pour qu'il puisse être schedulé sur les nœuds taintés.
4. Vérifiez que le pod passe à l'état `Running`.

### Commandes de validation

```bash
kubectl describe node | grep -A3 Taints
kubectl describe pod critical-service -n cka-lab-sc15
./k8s-lab-generator.sh validate sc15
```

---

## 📊 Récapitulatif des scénarios

| Scénario | Problème | Namespace | Poids |
|----------|----------|-----------|-------|
| SC01 | ImagePullBackOff — mauvais tag d'image | `cka-lab-sc01` | 4% |
| SC02 | CrashLoopBackOff — commande invalide | `cka-lab-sc02` | 4% |
| SC03 | Pod Pending — resources impossibles | `cka-lab-sc03` | 5% |
| SC04 | Service sans Endpoints — selector + port KO | `cka-lab-sc04` | 6% |
| SC05 | Deployment à 0 replicas | `cka-lab-sc05` | 4% |
| SC06 | ConfigMap manquant (envFrom) | `cka-lab-sc06` | 5% |
| SC07 | Secret manquant (volume mount) | `cka-lab-sc07` | 5% |
| SC08 | Liveness/Readiness Probe incorrectes | `cka-lab-sc08` | 6% |
| SC09 | InitContainer bloqué indéfiniment | `cka-lab-sc09` | 5% |
| SC10 | NodeSelector impossible | `cka-lab-sc10` | 5% |
| SC11 | Service targetPort incorrect | `cka-lab-sc11` | 6% |
| SC12 | PVC Pending — StorageClass inexistante | `cka-lab-sc12` | 7% |
| SC13 | OOMKill — memory limits trop basses | `cka-lab-sc13` | 5% |
| SC14 | ImagePullBackOff — registry privé sans secret | `cka-lab-sc14` | 6% |
| SC15 | Pod Pending — Taint sans Toleration | `cka-lab-sc15` | 7% |
| **Total** | | | **80%** |

---

*Bonne chance ! — `kubectl get pods --all-namespaces` pour avoir une vue globale.*
