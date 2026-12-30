#!/usr/bin/env bash

CLUSTER="iot"

CONFS_DIR="$(cd "$(dirname "$0")/../confs" && pwd)"

k3d cluster create "${CLUSTER}" -p "8888:8888@loadbalancer"
kubectl wait --for=condition=Ready node --all --timeout=180s

kubectl create namespace argocd
kubectl create namespace dev

kubectl apply -n argocd --server-side --force-conflicts \
  -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl wait -n argocd --for=condition=Available deployment --all --timeout=300s

kubectl apply -f "${CONFS_DIR}/argocd-application.yaml"

kubectl get ns
kubectl get pods -n argocd
echo
echo "Пароль admin для Argo CD:"
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo
echo "Интерфейс:  kubectl port-forward --address 0.0.0.0 svc/argocd-server -n argocd 8080:443"
echo "            затем https://<IP VM>:8080 (логин admin)"
