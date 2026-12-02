#!/usr/bin/env bash

set -euo pipefail

# ---------------------------------------------------------
# Script : vagrant-clean.sh
# Objectif : Arrêter, détruire et nettoyer une VM Vagrant
# ---------------------------------------------------------

# shellcheck source=common.sh
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh"
check_prerequisites

FORCE=0

# --- Analyse des options ---
while [[ "$#" -gt 0 ]]; do
	case $1 in
	-f | --force) FORCE=1 ;;
	*)
		echo "Option inconnue : $1" >&2
		exit 1
		;;
	esac
	shift
done

# --- Vérification de l'état de la VM ---
VM_STATE=$(vagrant status --machine-readable 2>/dev/null | grep ",state," | cut -d',' -f4 || true)

if [[ -z "${VM_STATE:-}" ]]; then
	echo "Aucune machine Vagrant définie dans cet environnement."
	exit 0
fi

echo "Etat actuel de la VM : $VM_STATE"

# --- Arrêt de la VM si nécessaire ---
if [[ "$VM_STATE" == "running" ]]; then
	echo "Arret de la VM..."
	vagrant halt
else
	echo "La VM n'est pas en cours d'exécution."
fi

# --- Confirmation si pas en mode force ---
if [[ $FORCE -eq 0 ]]; then
	if [[ ! -t 0 ]]; then
		echo "Mode non interactif detecte : l'option -f/--force est requise pour detruire la VM." >&2
		exit 1
	fi
	read -rp "Voulez-vous vraiment detruire la VM et supprimer .vagrant ? (o/N) " confirm
	if [[ "$confirm" != "o" && "$confirm" != "O" ]]; then
		echo "Operation annulee."
		exit 0
	fi
fi

# --- Destruction de la VM ---
echo "Destruction de la VM..."
vagrant destroy -f

# --- Suppression du dossier .vagrant ---
if [[ -d ".vagrant" ]]; then
	echo "Suppression du dossier .vagrant..."
	rm -rf .vagrant
else
	echo "Aucun dossier .vagrant a supprimer."
fi

echo "Nettoyage termine."
