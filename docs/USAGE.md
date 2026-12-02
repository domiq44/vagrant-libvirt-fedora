# Utilisation

## Commandes Make

| Commande | Action |
| -------- | ------ |
| `make help` | Affiche l'aide |
| `make up` | Démarre la VM (provisioning désactivé) |
| `make up-full` | Démarre la VM avec provisioning |
| `make halt` | Arrête la VM |
| `make destroy` | Détruit la VM et nettoie `.vagrant` |
| `make reload` | Recharge la VM |
| `make validate` | Valide le `Vagrantfile` |
| `make status` | Affiche l'état de la VM |
| `make ssh` | Se connecte en SSH |
| `make provision` | Relance le provisioning |
| `make test-unit` | Tests unitaires (bats) |
| `make test-integration` | Tests d'intégration (VM running) |
| `make test` | Tous les tests |

## Variables d'environnement

| Variable | Défaut | Description |
| -------- | ------ | ----------- |
| `BOX_NAME` | `jtarpley/fedora44_base` | Box Vagrant |
| `BOX_VERSION` | `2026.07.22` | Version de la box |
| `PROVIDER` | `libvirt` | Provider Vagrant |
| `VM_NAME` | `fedora44-vm` | Nom d'hôte |
| `MEMORY` | `4096` | RAM en Mo |
| `CPUS` | `2` | Nombre de vCPU |
| `DISK_SIZE` | `20G` | Disque secondaire (vdb) |
| `EXTRA_DISK_SIZE` | `disabled` | Disque additionnel (vdc) |
| `AUTO_CONFIG` | `false` | `true` pour DHCP auto-config |
| `VAGRANT_PROVISION` | `false` | `true` pour activer le provisioning |
| `PROVISION_SCRIPT` | `scripts/provision.sh` | Script de provisioning |
| `LOG_DIR` | `logs` | Dossier des logs |
| `MAX_LOGS` | `20` | Nombre max de logs |
| `BATS_CMD` | `bats` | Commande pour tests unitaires |
| `TEST_INTEGRATION` | `test/integration.sh` | Script de tests d'intégration |

### Exemples

```bash
# Démarrage standard avec provisioning
make up-full

# Changer de box
make up-full BOX_NAME=generic/fedora44 BOX_VERSION=latest

# Redimensionner la RAM
make up-full MEMORY=8192 CPUS=4

# Ajouter un disque vdc de 50G
make up-full EXTRA_DISK_SIZE=50G

# Activer auto-config DHCP
make up-full AUTO_CONFIG=true

# Désactiver provisioning
make up VAGRANT_PROVISION=false
```

## Provisioning

Le provisioning est contrôlé par `VAGRANT_PROVISION`.

| Valeur | Comportement |
| ------ | ------------ |
| `false` (défaut) | Provisioning ignoré |
| `true` | Exécute `scripts/provision.sh` |

Script : `scripts/provision.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

if [[ "${VAGRANT_PROVISION:-false}" != "true" ]]; then
    echo "Provisioning ignoré (VAGRANT_PROVISION=false)."
    exit 0
fi

echo "Provisioning Fedora VM..."
dnf install -y git vim-enhanced curl wget2 bash-completion net-tools iproute firewalld
dnf clean all
echo "Provisioning terminé."
```

Pour exécuter le provisioning sans relancer la VM :

```bash
VAGRANT_PROVISION=true vagrant provision
```

## Gestion de la VM

```bash
# Arrêt
vagrant halt

# Suspension
vagrant suspend

# Reprise
vagrant resume

# Rechargement (après modification du Vagrantfile)
vagrant reload

# Destruction complète
./scripts/vagrant-clean.sh -f
# (ou simplement : make destroy)
```

Le script `vagrant-clean.sh` :

1. Vérifie la présence de Vagrant et du `Vagrantfile`
2. Arrête la VM si elle est running
3. Demande confirmation (sauf avec `-f`)
4. Détruit la VM (`vagrant destroy -f`)
5. Supprime le dossier `.vagrant`

Sans `-f`, le script refuse de s'exécuter en mode non-interactif (pas de TTY).

## Fichier `.env`

Copiez `.env.example` en `.env` et modifiez les valeurs ; le `Makefile` charge
automatiquement `.env` au démarrage :

```bash
cp .env.example .env
make up-full
```

> Les variables `MEMORY`, `CPUS`, `DISK_SIZE` sont transmises au `Vagrantfile`
> via l'environnement et appliquées automatiquement.

## Workflow développeur

```bash
# Cycle complet
make test-unit        # 1. Tests rapides (sans VM)
make up-full          # 2. VM provisionnée
make test-integration # 3. Validation complète
make ssh              # 4. Développement

# Itération sur provisioning
make provision        # Re-jouer provision.sh sur VM running
make test-integration # Re-valider
```
