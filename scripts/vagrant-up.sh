#!/usr/bin/env bash

set -euo pipefail

# ---------------------------------------------------------
# Script : vagrant-up.sh
# Objectif : Lancer 'vagrant up' avec journalisation horodatée
# ---------------------------------------------------------

# shellcheck source=common.sh
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh"
check_prerequisites

# Répertoire des logs (à la racine du projet)
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
LOG_DIR="${LOG_DIR:-$PROJECT_ROOT/logs}"
[[ "$LOG_DIR" = /* ]] || LOG_DIR="$PROJECT_ROOT/$LOG_DIR"
mkdir -p "$LOG_DIR"

ts=$(date +"%Y-%m-%d_%H-%M-%S")
logfile="$LOG_DIR/vagrant_up_${ts}.log"
MAX_LOGS="${MAX_LOGS:-20}"

# Nettoyage des anciens logs (on garde les MAX_LOGS les plus récents)
mapfile -t old_logs < <(find "$LOG_DIR" -maxdepth 1 -name 'vagrant_up_*.log' -printf '%T@ %p\n' 2>/dev/null | sort -rn | tail -n +$((MAX_LOGS + 1)) | cut -d' ' -f2- || true)
if [[ ${#old_logs[@]} -gt 0 ]]; then
	rm -f "${old_logs[@]}"
fi

# En-tête du log
{
	echo "COMMAND: vagrant up"
	echo "DATE: $(date)"
	echo "----------------------------------------"
} >"$logfile"

start_ts=$(date +%s)

# --- Validation de la configuration Vagrantfile ---
if ! vagrant validate >/dev/null 2>&1; then
	echo "Erreur : le Vagrantfile contient des erreurs de configuration." >&2
	vagrant validate >&2
	exit 1
fi

# Exécution avec couleurs + affichage temps réel + log
VAGRANT_FORCE_COLOR=1 vagrant up 2>&1 |
	tee >(sed -r "s/\x1B\[[0-9;]*[mK]//g" >>"$logfile")
status=${PIPESTATUS[0]}

end_ts=$(date +%s)
duration=$((end_ts - start_ts))

printf -v duration_hms "%02d:%02d:%02d" \
	$((duration / 3600)) $(((duration % 3600) / 60)) $((duration % 60))

{
	echo "----------------------------------------"
	echo "DURATION: ${duration_hms}"
} >>"$logfile"

if [ "$status" -eq 0 ]; then
	final="$LOG_DIR/vagrant_up_${ts}_ok.log"
	mv "$logfile" "$final"
	echo "vagrant up OK — durée : ${duration_hms} — log : $final"
else
	final="$LOG_DIR/vagrant_up_${ts}_ko.log"
	mv "$logfile" "$final"
	echo "vagrant up KO — durée : ${duration_hms} — log : $final" >&2
fi

exit "$status"
