# Installation

## Prérequis

Sur l'hôte (Fedora Linux recommandé) :

```bash
# Vagrant
sudo dnf install -y vagrant

# Plugin libvirt (requis)
vagrant plugin install vagrant-libvirt

# libvirt daemon (exécuté sur l'hôte)
sudo systemctl enable --now libvirtd
sudo usermod -aG libvirt $USER
# Déconnectez/reconnectez votre session pour prendre en compte le groupe libvirt
```

> **Note :** `vagrant-mutate` n'est plus requis.

## Installation des plugins Vagrant

Le `Vagrantfile` vérifie au démarrage la présence des plugins requis. Si l'un
d'eux manque, l'exécution s'arrête avec un message explicite.

```bash
# Plugin obligatoire
vagrant plugin install vagrant-libvirt

# Vérifier les plugins installés
vagrant plugin list
```

Si une dépendance est cassée :

```bash
vagrant plugin repair
```

Pour lancer la VM, voir [QUICKSTART.md](QUICKSTART.md).
