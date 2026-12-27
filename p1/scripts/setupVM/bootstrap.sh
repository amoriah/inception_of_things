#!/bin/bash
set -e
export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get -y upgrade

apt-get install -y xorg xfce4 xfce4-goodies lightdm lightdm-gtk-greeter firefox
echo /usr/sbin/lightdm > /etc/X11/default-display-manager
systemctl set-default graphical.target
systemctl enable lightdm

apt-get install -y git curl build-essential dkms linux-headers-$(uname -r) \
  cloud-guest-utils docker.io virtualbox

if ! id rtire >/dev/null 2>&1; then
  useradd -m -s /bin/bash -G sudo,docker rtire
  echo "rtire:rtire" | chpasswd
fi

curl -fsSL https://apt.releases.hashicorp.com/gpg | gpg --dearmor -o /usr/share/keyrings/hashicorp.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp.gpg] https://apt.releases.hashicorp.com $(. /etc/os-release && echo $VERSION_CODENAME) main" \
  > /etc/apt/sources.list.d/hashicorp.list
apt-get update && apt-get install -y vagrant
usermod -aG vboxusers rtire

ROOT_DEV=$(findmnt -n -o SOURCE /)
if [[ "$ROOT_DEV" == /dev/mapper/* ]]; then
  lvextend -r -l +100%FREE "$ROOT_DEV" || true
else
  PART=$(basename "$ROOT_DEV"); DISK=${PART%%[0-9]*}
  growpart "/dev/$DISK" "${PART#$DISK}" || true
  resize2fs "$ROOT_DEV" || true
fi