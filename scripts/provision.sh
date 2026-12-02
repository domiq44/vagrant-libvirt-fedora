#!/usr/bin/env bash
set -euo pipefail

if [[ "${VAGRANT_PROVISION:-false}" != "true" ]]; then
	echo "Provisioning ignoré (VAGRANT_PROVISION=false)."
	exit 0
fi

echo "Provisioning Fedora VM..."

# Installation de paquets de base (idempotent : dnf saute les déjà installés)
# Noms de paquets Fedora 44 corrects
dnf install -y \
	git \
	vim-enhanced \
	curl \
	wget2 \
	bash-completion \
	net-tools \
	iproute \
	firewalld

dnf clean all

echo "Provisioning terminé."
