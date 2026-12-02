# AGENTS.md — Conventions de développement

Conventions génériques à respecter pour contribuer à ce dépôt. Elles
s'appliquent au code, aux scripts et à la documentation Markdown.

## Principes généraux

- Suivre le style et les conventions déjà présents dans le dépôt.
- Ne pas introduire de dépendance sans vérifier qu'elle est déjà utilisée
  ou strictement nécessaire.
- Respecter le principe de responsabilité unique (SRP) : un fichier, une
  responsabilité.
- Ne jamais committer de secrets, clés ou jetons.
- Écrire des messages de commit concis et impératifs (style du dépôt).

## Scripts shell

- Ajouter `set -euo pipefail` en tête de script.
- Protéger les variables entre guillemets : `"${VAR}"`.
- Utiliser `#!/usr/bin/env bash`.
- Vérifier les prérequis (commandes, fichiers) avant exécution.
- Journaliser via un dossier dédié, avec rotation.
- Valider avec `shellcheck -x` et `shfmt -d` avant de committer.

## Tests

- Tests unitaires rapides, sans dépendance externe ni VM.
- Tests d'intégration isolés, lancés localement si non fiables en CI.
- Un test = un comportement vérifié ; nom explicite.
- Couvrir les cas limites et les chemins d'erreur.

## Documentation Markdown

La documentation doit passer `markdownlint` sans avertissement. Règles
essentielles :

- **Longueur de ligne** : ≤ 80 caractères (MD013). Couper les paragraphes
  et les puces longues ; ne pas dépasser dans les blocs de code.
- **Tableaux alignés** (MD060) : les pipes `|` de chaque colonne doivent
  s'aligner avec l'en-tête. Générer le tableau avec un script si besoin.
  Éviter les colonnes redondantes (valeur constante) pour rester sous 80.
- **Listes** (MD032) : une ligne vide avant et après chaque liste.
- **Blocs de code** (MD031) : une ligne vide avant et après chaque bloc
  ` ``` `.
- **Fin de fichier** (MD047) : terminer par un unique saut de ligne.
- **Titres** : un seul `#` de niveau 1 par fichier, hiérarchie cohérente.
- **Liens** : relatifs pour les fichiers du dépôt, absolus pour l'externe.

### Vérifier avant de committer

```bash
markdownlint README.md docs/*.md
shellcheck -x scripts/*.sh
shfmt -d scripts/*.sh
```

## Structure de documentation

- `README.md` : vue d'ensemble courte + liens vers `docs/`.
- `docs/` : un fichier `UPPERCASE.md` par sujet (installation, usage,
  tests, configuration, dépannage, limitations, structure).
- Éviter les redondances : une information = un seul emplacement, référencé
  par lien.
- Chaque fichier `docs/` commence par un titre `#` et reste autonome.
