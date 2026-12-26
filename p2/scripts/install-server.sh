#!/bin/bash

# curl -sfL https://get.k3s.io | sh -
# curl -sfL https://get.k3s.io | \
#   INSTALL_K3S_EXEC="--node-ip=192.168.56.110 --advertise-address=192.168.56.110" sh -

curl -sfL https://get.k3s.io | sh -s - server --node-ip "192.168.56.110" --write-kubeconfig-mode 644

until kubectl get nodes 2>/dev/null | grep -q " Ready"; do sleep 2; done

echo "alias k='k3s kubectl'" >> /home/vagrant/.bashrc

kubectl apply -f /vagrant/confs/template.yaml

# grep -q "app1.com" /etc/hosts || echo "192.168.56.110 app1.com app2.com" >> /etc/hosts