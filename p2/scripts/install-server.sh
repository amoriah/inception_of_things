#!/bin/bash

curl -sfL https://get.k3s.io | sh -s - server --node-ip "192.168.56.110" --write-kubeconfig-mode 644

until kubectl get nodes 2>/dev/null | grep -q " Ready"; do sleep 2; done

echo "alias k='k3s kubectl'" >> /home/vagrant/.bashrc

kubectl apply -f /vagrant/confs/template.yaml