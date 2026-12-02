#!/usr/bin/env bash
set -euo pipefail

check_prerequisites() {
	if ! command -v vagrant >/dev/null 2>&1; then
		echo "Erreur : vagrant n'est pas installé ou introuvable dans le PATH." >&2
		exit 1
	fi

	if [[ ! -f "Vagrantfile" ]]; then
		echo "Erreur : aucun Vagrantfile trouvé dans ce dossier." >&2
		exit 1
	fi
}
