#!/bin/bash

echo "📦 Création de la structure du TP Kubernetes..."

# Dossiers
mkdir -p 01-pod 02-replicaset 03-deployment 04-service 05-ingress

########################################
# 1. POD
########################################
cat <<EOF > 01-pod/pod-nginx.yml
apiVersion: v1
kind: Pod
metadata:
  name: nginx-pod-yaml
  labels:
    app: nginx
spec:
  containers:
    - name: nginx
      image: nginx:1.25
      ports:
        - containerPort: 80
EOF

########################################
# 2. REPLICASET
########################################
cat <<EOF > 02-replicaset/replicaset-nginx.yml
apiVersion: apps/v1
kind: ReplicaSet
metadata:
  name: nginx-rs
spec:
  replicas: 3
  selector:
    matchLabels:
      app: nginx-rs
  template:
    metadata:
      labels:
        app: nginx-rs
    spec:
      containers:
        - name: nginx
          image: nginx:1.25
          ports:
            - containerPort: 80
EOF

########################################
# 3. DEPLOYMENT
########################################
cat <<EOF > 03-deployment/deployment-nginx.yml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx-deployment
spec:
  replicas: 3
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxUnavailable: 1
      maxSurge: 1
  selector:
    matchLabels:
      app: nginx-deploy
  template:
    metadata:
      labels:
        app: nginx-deploy
    spec:
      containers:
        - name: nginx
          image: nginx:1.25
          ports:
            - containerPort: 80
EOF

########################################
# 4. SERVICE
########################################
cat <<EOF > 04-service/service-nginx.yml
apiVersion: v1
kind: Service
metadata:
  name: nginx-service
spec:
  selector:
    app: nginx-deploy
  ports:
    - protocol: TCP
      port: 80
      targetPort: 80
  type: ClusterIP
EOF

########################################
# 5. INGRESS
########################################
cat <<EOF > 05-ingress/ingress.yml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: nginx-ingress
spec:
  rules:
    - host: nginx.local
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: nginx-service
                port:
                  number: 80
EOF

echo "✅ Tous les fichiers YAML ont été générés avec succès."
echo "📁 Structure créée :"
echo "   01-pod/"
echo "   02-replicaset/"
echo "   03-deployment/"
echo "   04-service/"
echo "   05-ingress/"
