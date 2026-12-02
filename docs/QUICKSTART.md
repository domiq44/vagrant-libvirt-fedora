# Quick Start

## 1. Prérequis

```bash
sudo dnf install -y vagrant
vagrant plugin install vagrant-libvirt
sudo systemctl enable --now libvirtd
sudo usermod -aG libvirt $USER
# Déconnectez/reconnectez votre session
```

> Détails et vérification des plugins : [INSTALL.md](INSTALL.md).

## 2. Démarrer la VM

```bash
# VM sans provisioning (rapide)
make up

# VM avec provisioning (paquets de base)
make up-full
```

## 3. Se connecter

```bash
make ssh
```

## 4. Nettoyer

```bash
make destroy
```

---

Pour plus de détails, voir [INSTALL.md](INSTALL.md) et [USAGE.md](USAGE.md).
