# Structure du projet

```text
vagrant-libvirt-fedora/
├── .github/workflows/validate.yml   # CI GitHub Actions
├── .env.example                     # Variables d'environnement
├── .gitignore
├── LICENSE                          # Licence MIT
├── Makefile                         # Commandes simplifiées
├── README.md
├── Vagrantfile                      # Définition de la VM (Ruby)
├── docs/                            # Documentation
├── logs/                            # Journaux d'exécution (gitignored)
│   └── vagrant_up_*.log
├── scripts/
│   ├── common.sh                    # Prérequis partagés
│   ├── provision.sh                 # Provisioning (Bash)
│   ├── vagrant-up.sh                # Lancement de la VM
│   └── vagrant-clean.sh             # Nettoyage de la VM
└── test/
    ├── unit.bats                    # Tests unitaires (Bats)
    ├── integration.sh               # Tests d'intégration (VM running)
    └── test_helper.bash             # Helpers pour tests Bats
```

## Fichiers clés

| Fichier | Rôle |
| ------- | ---- |
| `.github/workflows/validate.yml` | Pipeline CI/CD (lint, validate) |
| `Vagrantfile` | Déclare la box, le réseau, le provider, le provisioning |
| `scripts/provision.sh` | Commandes exécutées dans le guest |
| `scripts/vagrant-up.sh` | Lance `vagrant up` avec log horodaté et rotation |
| `scripts/vagrant-clean.sh` | Arrête, détruit et nettoie la VM |
| `test/unit.bats` | Tests unitaires scripts (Bats) |
| `test/integration.sh` | Tests d'intégration VM (nécessite VM running) |
