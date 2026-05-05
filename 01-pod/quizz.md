# 🧠 QUIZ — Kubernetes (avec correction masquée)

---

## ❓ Question 1
Quelle est la différence principale entre un Pod et un Deployment ?

A. Un Pod gère le réseau  
B. Un Deployment gère les Pods et leurs mises à jour  
C. Un Pod remplace un Service  
D. Un Deployment est un type de Node  

<details>
<summary>✔️ Correction</summary>

Réponse : **B**

Un Deployment gère les Pods, les Rolling Updates et les Rollbacks.
</details>

---

## ❓ Question 2
Que se passe-t-il si un Pod géré par un ReplicaSet est supprimé ?

A. Rien  
B. Le cluster redémarre  
C. Un nouveau Pod est automatiquement recréé  
D. Le Service est supprimé  

<details>
<summary>✔️ Correction</summary>

Réponse : **C**

Le ReplicaSet maintient le nombre de replicas et recrée automatiquement les Pods supprimés.
</details>

---

## ❓ Question 3
Quel type de Service est utilisé pour la communication interne dans le cluster ?

A. NodePort  
B. LoadBalancer  
C. ClusterIP  
D. Ingress  

<details>
<summary>✔️ Correction</summary>

Réponse : **C**

ClusterIP est utilisé pour la communication interne entre Pods.
</details>

---

## ❓ Question 4
Que permet un Rolling Update ?

A. Supprimer tous les Pods  
B. Mettre à jour sans interruption de service  
C. Redémarrer le cluster  
D. Supprimer un Deployment  

<details>
<summary>✔️ Correction</summary>

Réponse : **B**

Les Pods sont remplacés progressivement sans downtime.
</details>

---

## ❓ Question 5
Quel objet expose une application HTTP/HTTPS vers l’extérieur ?

A. Service ClusterIP  
B. ReplicaSet  
C. Ingress  
D. Pod  

<details>
<summary>✔️ Correction</summary>

Réponse : **C**

Ingress gère le routage HTTP/HTTPS vers les services internes.
</details>

---

## ❓ Question 6
Quel composant gère le DNS interne Kubernetes ?

A. kube-proxy  
B. CoreDNS  
C. etcd  
D. kube-scheduler  

<details>
<summary>✔️ Correction</summary>

Réponse : **B**

CoreDNS gère la résolution DNS des services dans le cluster.
</details>

---

## ❓ Question 7
Quelle commande permet de suivre un déploiement ?

A. kubectl logs  
B. kubectl get nodes  
C. kubectl rollout status deployment <name>  
D. kubectl describe pod  

<details>
<summary>✔️ Correction</summary>

Réponse : **C**

Permet de suivre l’état du Rolling Update.
</details>

---

## ❓ Question 8
Quel est le rôle d’un Ingress Controller ?

A. Stocker les données  
B. Gérer les images Docker  
C. Appliquer les règles Ingress et router le trafic  
D. Créer des Pods  

<details>
<summary>✔️ Correction</summary>

Réponse : **C**

Il applique les règles Ingress et route le trafic HTTP/HTTPS.
</details>