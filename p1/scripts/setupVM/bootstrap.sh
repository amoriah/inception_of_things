#!/bin/bash

export DEBIAN_FRONTEND=noninteractive

apt-get update

# apt-get install -y xorg xfce4 lightdm lightdm-gtk-greeter firefox

# systemctl set-default graphical.target

systemctl set-default multi-user.target

apt-get install -y git curl wget gpg lsb-release dkms build-essential linux-headers-$(uname -r) docker.io virtualbox

sudo -u vagrant bash -c '[ -d ~/iot ] || git clone https://github.com/amoriah/inception_of_things.git ~/iot'

# vagrant official installation
#------------------
wget -O - https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(grep -oP '(?<=UBUNTU_CODENAME=).*' /etc/os-release || lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install vagrant
#---------------------

usermod -aG vboxusers,docker vagrant