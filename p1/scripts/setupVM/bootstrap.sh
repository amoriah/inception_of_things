#!/bin/bash
set -e
export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get install -y -q curl wget git gnupg ca-certificates lsb-release dkms \
  build-essential linux-image-generic linux-headers-generic

# HashiCorp (Vagrant)
wget -O- https://apt.releases.hashicorp.com/gpg | \
  gpg --dearmor --yes -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" \
  > /etc/apt/sources.list.d/hashicorp.list

# Oracle (VirtualBox 7.2, под версию Guest Additions в боксе)
wget -O- https://www.virtualbox.org/download/oracle_vbox_2016.asc | \
  gpg --dearmor --yes -o /usr/share/keyrings/oracle-virtualbox-2016.gpg
echo "deb [arch=amd64 signed-by=/usr/share/keyrings/oracle-virtualbox-2016.gpg] https://download.virtualbox.org/virtualbox/debian $(lsb_release -cs) contrib" \
  > /etc/apt/sources.list.d/virtualbox.list

apt-get update
apt-get install -y -q virtualbox-7.2 vagrant xfce4 lightdm lightdm-gtk-greeter dbus-x11
apt-get remove -y -q light-locker xfce4-screensaver || true

groupadd -rf nopasswdlogin
usermod -aG vboxusers,nopasswdlogin vagrant

mkdir -p /etc/lightdm/lightdm.conf.d
cat > /etc/lightdm/lightdm.conf.d/50-autologin.conf <<EOF
[Seat:*]
autologin-user=vagrant
autologin-session=xfce
EOF

systemctl set-default graphical.target

echo "Done. Now run: vagrant halt -f && vagrant up"