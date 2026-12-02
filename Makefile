# -----------------------------------------------------------------------------
# Makefile — VM Fedora 44 sur libvirt/KVM
# -----------------------------------------------------------------------------

# Variables configurables (surchargeables via env ou cmdline)
-include .env

BOX_NAME         ?= jtarpley/fedora44_base
BOX_VERSION      ?= 2026.07.22
PROVIDER         ?= libvirt
VM_NAME          ?= fedora44-vm
MEMORY           ?= 4096
CPUS             ?= 2
DISK_SIZE        ?= 20G
EXTRA_DISK_SIZE  ?= disabled
AUTO_CONFIG      ?= false
PROVISION_SCRIPT ?= scripts/provision.sh
LOG_DIR          ?= logs
MAX_LOGS         ?= 20
BATS_CMD         ?= bats
TEST_INTEGRATION ?= test/integration.sh

# Variables passées à vagrant-up.sh
VAGRANT_PROVISION ?= false
VAGRANT_BOX       ?= $(BOX_NAME)
VAGRANT_BOX_VER   ?= $(BOX_VERSION)

# -----------------------------------------------------------------------------

.PHONY: help up up-full halt destroy reload validate status ssh provision test test-unit test-integration

.DEFAULT_GOAL := help

help: ## Affiche cette aide
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

up: validate ## Démarre la VM (provisioning désactivé par défaut)
	BOX_NAME=$(BOX_NAME) BOX_VERSION=$(BOX_VERSION) PROVIDER=$(PROVIDER) \
	VM_NAME=$(VM_NAME) MEMORY=$(MEMORY) CPUS=$(CPUS) DISK_SIZE=$(DISK_SIZE) \
	EXTRA_DISK_SIZE=$(EXTRA_DISK_SIZE) AUTO_CONFIG=$(AUTO_CONFIG) \
	LOG_DIR=$(LOG_DIR) MAX_LOGS=$(MAX_LOGS) \
	VAGRANT_PROVISION=$(VAGRANT_PROVISION) \
	./scripts/vagrant-up.sh

up-full: validate ## Démarre la VM avec provisioning activé
	BOX_NAME=$(BOX_NAME) BOX_VERSION=$(BOX_VERSION) PROVIDER=$(PROVIDER) \
	VM_NAME=$(VM_NAME) MEMORY=$(MEMORY) CPUS=$(CPUS) DISK_SIZE=$(DISK_SIZE) \
	EXTRA_DISK_SIZE=$(EXTRA_DISK_SIZE) AUTO_CONFIG=$(AUTO_CONFIG) \
	LOG_DIR=$(LOG_DIR) MAX_LOGS=$(MAX_LOGS) \
	VAGRANT_PROVISION=true \
	./scripts/vagrant-up.sh

halt: ## Arrête la VM (vagrant halt)
	vagrant halt

destroy: ## Détruit la VM et nettoie .vagrant (vagrant destroy)
	./scripts/vagrant-clean.sh -f

reload: ## Recharge la VM après modification du Vagrantfile (vagrant reload)
	vagrant reload

validate: ## Valide la syntaxe du Vagrantfile (vagrant validate)
	vagrant validate

status: ## Affiche l'état de la VM (vagrant status)
	vagrant status

ssh: ## Se connecte en SSH à la VM (vagrant ssh)
	vagrant ssh

provision: ## Relance le provisioning sur la VM déjà démarrée (vagrant provision)
	VAGRANT_PROVISION=true vagrant provision

test: test-unit test-integration ## Lance tous les tests (unit + intégration)

test-unit: ## Tests unitaires scripts (bats)
	@command -v $(BATS_CMD) >/dev/null 2>&1 || { echo "Installer bats: dnf install -y bats"; exit 1; }
	$(BATS_CMD) test/unit.bats

test-integration: ## Tests d'intégration VM (nécessite VM running)
	@echo "Vérification VM running..."
	@vagrant status | grep -q running || { echo "VM non démarrée. Lancez 'make up-full' d'abord."; exit 1; }
	bash $(TEST_INTEGRATION)

# -----------------------------------------------------------------------------
# Variables utiles pour CI/CD ou usage avancé
#
# Changer la box:
#   make up-full BOX_NAME=generic/fedora44 BOX_VERSION=latest
#
# Désactiver provisioning:
#   make up VAGRANT_PROVISION=false
#
# Utiliser un autre provider (ex: virtualbox):
#   make up PROVIDER=virtualbox
#
# Tests unitaires uniquement:
#   make test-unit
#
# Tests intégration avec script custom:
#   make test-integration TEST_INTEGRATION=./mon_test.sh
# -----------------------------------------------------------------------------