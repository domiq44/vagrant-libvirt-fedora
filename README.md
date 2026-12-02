# Fedora 44 Base VM — Vagrant + libvirt/KVM

Définition et automatisation d'une machine virtuelle Fedora 44 basée sur le
provider **libvirt (KVM/QEMU)** via Vagrant.

## Démarrage rapide

```bash
# Prérequis
sudo dnf install -y vagrant
vagrant plugin install vagrant-libvirt
sudo systemctl enable --now libvirtd
sudo usermod -aG libvirt $USER

# Lancer la VM
make up-full

# Se connecter
make ssh
```

## Documentation

| Document | Description |
| -------- | ----------- |
| [QUICKSTART.md](docs/QUICKSTART.md) | Démarrage en 30 secondes |
| [INSTALL.md](docs/INSTALL.md) | Prérequis, plugins, installation |
| [USAGE.md](docs/USAGE.md) | Commandes Make, variables, provisioning, workflow |
| [CONFIGURATION.md](docs/CONFIGURATION.md) | Personnalisation Vagrantfile, `.env` |
| [TESTING.md](docs/TESTING.md) | Tests unitaires, intégration, CI/CD |
| [STRUCTURE.md](docs/STRUCTURE.md) | Arborescence et fichiers clés |
| [TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md) | Erreurs courantes, SELinux, OVMF |
| [LIMITATIONS.md](docs/LIMITATIONS.md) | Limitations, sécurité, architecture, métriques |

## Caractéristiques de la VM

| Paramètre | Valeur |
| --------- | ------ |
| Box | `jtarpley/fedora44_base` |
| Provider | libvirt / KVM |
| Processeurs | 2 vCPU |
| Mémoire | 4096 Mo |
| Disque système (vda) | Selon la box (non redimensionné) |
| Disque secondaire (vdb) | 20 Go, virtio |
| Firmware | OVMF (UEFI, Secure Boot désactivé) — fourni par la box |
| Graphique | SPICE |
| Machine type | q35 |
| Mémoire backing | memfd (shared) |
| Réseau | private_network (DHCP, auto_config: false) |
| Dossier synchronisé | virtiofs (`. → /vagrant`) |

## Ressources externes

| Ressource | Lien |
| --------- | ---- |
| Box `jtarpley/fedora44_base` sur Vagrant Cloud | [Vagrant Cloud](https://app.vagrantup.com/jtarpley/boxes/fedora44_base) |
| Documentation Fedora 44 | [Fedora Docs](https://docs.fedoraproject.org/en-US/fedora-44/) |
| libvirt | [libvirt.org](https://libvirt.org/) |
| Plugin `vagrant-libvirt` | [GitHub](https://github.com/vagrant-libvirt/vagrant-libvirt) |
| Documentation Vagrant | [HashiCorp](https://developer.hashicorp.com/vagrant/docs) |

## Licence

Ce projet est sous licence [MIT](LICENSE).

## Auteur

dcretel — 2026
