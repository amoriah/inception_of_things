#!/usr/bin/env bash

ARCH="$(dpkg --print-architecture)"

sudo apt-get update

if ! command -v docker ; then

sudo apt update
sudo apt install -y ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/debian
Suites: $(. /etc/os-release && echo "$VERSION_CODENAME")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

sudo apt update

  sudo apt-get install -y docker-ce docker-ce-cli containerd.io

fi

sudo systemctl enable --now docker
sudo usermod -aG docker "${USER}"

if ! command -v kubectl >/dev/null 2>&1; then

  curl -fsSL -o /tmp/kubectl "https://dl.k8s.io/release/v1.35.5/bin/linux/${ARCH}/kubectl"
  sudo install -m 0755 /tmp/kubectl /usr/local/bin/kubectl

fi

if ! command -v k3d >/dev/null 2>&1; then

  curl -fsSL https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | bash

fi
