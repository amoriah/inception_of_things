### Part 1

```bash
vagrant up 
```
 ```bash
vagrant status
 ```
```bash
vagrant ssh <machine name>
```
```bash
k get nodes -o wide
```
interface_name - ip a
ip a show <interface name> - показывает IP-адреса и параметры только сетевого интерфейса eth1


### Part 2

на ветке наташа мак

curl -H "Host:app2.com" 192.168.56.110

### Part 3

    # Инструменты и кластер на защите запускаем вручную (см. README):
    #   vagrant ssh -c "bash /vagrant/scripts/install-tools.sh"
    #   vagrant ssh -c "bash /vagrant/scripts/bootstrap.sh"

### ENV and VM settings

move env to goinfree:
```bash
mkdir -p /sgoinfre/goinfre/Perso/amoriah/vagrant.d
echo 'export VAGRANT_HOME=/sgoinfre/goinfre/Perso/amoriah/vagrant.d' >> ~/.bashrc   # или ~/.zshrc
source ~/.bashrc
VBoxManage setproperty machinefolder /sgoinfre/goinfre/Perso/amoriah/VMs
```
clean memory:
```bash
rm -rf ~/.vagrant.d/tmp/*
rm -rf ~/.cache/*
rm -rf ~/.local/share/Trash/*
rm -rf ~/.var/app/*/cache/*

VBoxManage list vms
VBoxManage unregistervm <имя> --delete
```
