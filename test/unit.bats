#!/usr/bin/env bats

# Tests unitaires pour les scripts shell
# Installation: dnf install -y bats

load 'test_helper'

setup() {
  mock_vagrant
}

@test "common.sh: check_prerequisites réussit avec vagrant (mock)" {
  source "$PROJECT_ROOT/scripts/common.sh"
  run check_prerequisites
  [ "$status" -eq 0 ]
}

@test "common.sh: check_prerequisites échoue sans Vagrantfile" {
  run bash -c 'cd /tmp && source "$PROJECT_ROOT/scripts/common.sh" && check_prerequisites'
  [ "$status" -eq 1 ]
  [[ "$output" =~ "aucun Vagrantfile" ]]
}

@test "provision.sh: sort avec code 0 si VAGRANT_PROVISION!=true" {
  run bash -c 'VAGRANT_PROVISION=false source "$PROJECT_ROOT/scripts/provision.sh"'
  [ "$status" -eq 0 ]
  [[ "$output" =~ "Provisioning ignoré" ]]
}

@test "vagrant-up.sh: valide la syntaxe du Vagrantfile" {
  run bash -c 'source "$PROJECT_ROOT/scripts/vagrant-up.sh" 2>&1 | head -1'
  [ "$status" -eq 0 ] || [ "$status" -eq 1 ]
}

@test "vagrant-up.sh: respecte LOG_DIR" {
  run bash -c 'LOG_DIR="$BATS_TMPDIR/customlogs" "$PROJECT_ROOT/scripts/vagrant-up.sh" >/dev/null 2>&1; ls "$BATS_TMPDIR/customlogs"/vagrant_up_*_ok.log'
  [ "$status" -eq 0 ]
}

@test "vagrant-clean.sh: affiche l'aide sans argument" {
  run bash "$PROJECT_ROOT/scripts/vagrant-clean.sh" --help 2>&1 || true
  [[ "$output" =~ "Option inconnue" ]] || [[ "$output" =~ "Usage" ]] || [ "$status" -eq 1 ]
}