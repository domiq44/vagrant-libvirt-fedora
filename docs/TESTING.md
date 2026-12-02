# Tests

## Tests unitaires (`make test-unit`)

- Framework : **Bats** (Bash Automated Testing System)
- Fichier : `test/unit.bats`
- Teste : logique des scripts shell (`common.sh`, `provision.sh`,
  `vagrant-up.sh`, `vagrant-clean.sh`)
- Installation : `sudo dnf install -y bats`
- S'exécutent sans VM (mock `vagrant` dans `$MOCK_BIN_DIR`)
- 6 tests : check_prerequisites (mock OK + sans Vagrantfile),
  provision.sh, vagrant-up.sh, vagrant-clean.sh

## Tests d'intégration (`make test-integration`)

- Fichier : `test/integration.sh`
- Nécessite : VM **running** et provisionnée (`make up-full`)
- Vérifie l'état réel de la VM :
  - Connexion SSH (via `vagrant ssh-config`, pas de port-forward avec libvirt)
  - OS Fedora 44
  - Hostname (VM_NAME)
  - Paquets installés par provisioning
  - Disque secondaire vdb 20 Go
  - Disque additionnel vdc (conditionnel : `EXTRA_DISK_SIZE`)
  - Mémoire ~4 Go, 2 vCPU
  - Synced folder virtiofs
  - Auto-config IP DHCP (conditionnel : `AUTO_CONFIG=true`)
  - SELinux Enforcing
  - FirewallD actif
  - DNF cache nettoyable

> **Tests conditionnels** : les tests vdc et auto-config ne s'exécutent
> que si les variables correspondantes sont définies.

## Exécution complète

```bash
# Tests unitaires seuls (rapides, sans VM)
make test-unit

# Tests d'intégration (VM doit être running)
make up-full
make test-integration

# Tous les tests
make test
```

## Intégration Continue (CI/CD)

Le projet utilise **GitHub Actions** (`.github/workflows/validate.yml`) :

| Job          | Description                                       |
| ------------ | ------------------------------------------------- |
| **lint**     | `shellcheck` + `shfmt` sur tous les scripts shell |
| **validate** | `vagrant validate` + tests unitaires (Bats)       |

### Détails des jobs

**lint** (parallèle) :

- `shellcheck -x` : analyse statique Bash (détecte bugs, quotes, patterns dangereux)
- `shfmt -d` : vérification formatage (indentation, alignement, style)

**validate** (parallèle) :

- Installation Vagrant + libvirt + QEMU/KVM sur `ubuntu-22.04`
- Plugin `vagrant-libvirt` installé via gem (pas le package système obsolète)
- `vagrant validate` : syntaxe Vagrantfile
- `make test-unit` : 6 tests unitaires Bats (mock, sans VM)

### Tests d'intégration (local uniquement)

Les tests d'intégration nécessitent KVM nested et un réseau `private_network`
DHCP qui ne fonctionne pas de manière fiable sur les runners GitHub Actions. Ils
sont donc **exclus du CI** et doivent être lancés en local :

```bash
make up-full
make test-integration
make destroy
```

### Exécution locale équivalente

```bash
# Lint (shellcheck + shfmt)
shellcheck -x scripts/*.sh test/integration.sh
shfmt -d scripts/*.sh test/integration.sh

# Validate
vagrant validate
make test-unit

# Integration (nécessite VM running, local)
make up-full
make test-integration
```

> **Note CI :** Sur GitHub Actions, les commandes Vagrant/libvirt nécessitent
> `sudo` pour accéder au socket libvirt (`/var/run/libvirt/libvirt-sock`). Le
> runner a `sudo` sans mot de passe.
