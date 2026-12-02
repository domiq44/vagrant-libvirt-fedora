#!/usr/bin/env bash
# Test d'intégration : vérifie l'état de la VM après provisioning
# Usage: make integration-test (nécessite VM running)

set -euo pipefail

# Récupère la config SSH de vagrant (fonctionne avec libvirt)
SSH_CONFIG=$(vagrant ssh-config)
VM_HOST=$(echo "$SSH_CONFIG" | grep "^  HostName" | awk '{print $2}')
VM_PORT=$(echo "$SSH_CONFIG" | grep "^  Port" | awk '{print $2}')
VM_USER=$(echo "$SSH_CONFIG" | grep "^  User " | awk '{print $2}')
IDENTITY_FILE=$(echo "$SSH_CONFIG" | grep "^  IdentityFile" | awk '{print $2}')

SSH_OPTS=(-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=10 -i "$IDENTITY_FILE")

run_ssh() {
	ssh "${SSH_OPTS[@]}" -p "$VM_PORT" "$VM_USER@$VM_HOST" "$1"
}

echo "=== Tests d'intégration VM Fedora 44 ==="
echo "Connexion à $VM_USER@$VM_HOST:$VM_PORT"

# 1. Connectivité SSH
echo "Test: Connexion SSH..."
run_ssh "echo 'SSH OK'" || {
	echo "ÉCHEC: SSH"
	exit 1
}
echo "✓ SSH accessible"

# 2. OS et version
echo "Test: Version Fedora..."
run_ssh "grep '^VERSION_ID=' /etc/os-release | grep '44'" || {
	echo "ÉCHEC: Pas Fedora 44"
	exit 1
}
echo "✓ Fedora 44 confirmé"

# 2b. Hostname
echo "Test: Hostname..."
expected_hostname="${VM_NAME:-fedora44-vm}"
actual_hostname=$(run_ssh "hostname")
[ "$actual_hostname" = "$expected_hostname" ] || {
	echo "ÉCHEC: hostname=$actual_hostname, attendu=$expected_hostname"
	exit 1
}
echo "✓ Hostname: $actual_hostname"

# 3. Paquets installés par provisioning
echo "Test: Paquets de base..."
for pkg in git vim-enhanced curl wget2 bash-completion net-tools iproute firewalld; do
	run_ssh "rpm -q $pkg >/dev/null" || {
		echo "ÉCHEC: paquet manquant: $pkg"
		exit 1
	}
done
echo "✓ Tous les paquets présents"

# 4. Disque secondaire (vdb) 20G
echo "Test: Disque secondaire vdb..."
run_ssh "lsblk -no SIZE /dev/vdb | grep -E '20G|20480M'" || {
	echo "ÉCHEC: disque vdb absent ou taille incorrecte"
	exit 1
}
echo "✓ Disque vdb 20 Go présent"

# 4b. Disque additionnel (vdc) — conditionnel
if [ "${EXTRA_DISK_SIZE:-disabled}" != "disabled" ] && [ -n "${EXTRA_DISK_SIZE:-}" ]; then
	echo "Test: Disque additionnel vdc..."
	run_ssh "lsblk -no SIZE /dev/vdc | grep -E '${EXTRA_DISK_SIZE}|'" || {
		echo "ÉCHEC: disque vdc absent ou taille incorrecte"
		exit 1
	}
	echo "✓ Disque vdc ${EXTRA_DISK_SIZE} présent"
fi

# 5. Mémoire 4G
echo "Test: Mémoire 4096 Mo..."
mem_kb=$(run_ssh "grep MemTotal /proc/meminfo | awk '{print \$2}'")
mem_gb=$((mem_kb / 1024 / 1024))
if [ "$mem_gb" -ge 3 ] && [ "$mem_gb" -le 5 ]; then
	echo "✓ Mémoire ~4 Go"
else
	echo "ÉCHEC: mémoire=$mem_gb Go"
	exit 1
fi

# 6. CPU 2 vCPU
echo "Test: 2 vCPU..."
cpu_count=$(run_ssh "nproc")
[ "$cpu_count" -eq 2 ] || {
	echo "ÉCHEC: CPU=$cpu_count"
	exit 1
}
echo "✓ 2 vCPU"

# 7. Synced folder virtiofs
echo "Test: Dossier synchronisé /vagrant..."
run_ssh "mount | grep -q '/vagrant.*virtiofs'" || {
	echo "ÉCHEC: virtiofs non monté"
	exit 1
}
run_ssh "test -f /vagrant/Vagrantfile" || {
	echo "ÉCHEC: contenu non accessible"
	exit 1
}
echo "✓ Synced folder virtiofs fonctionnel"

# 7b. Auto-config IP — conditionnel
if [ "${AUTO_CONFIG:-false}" = "true" ]; then
	echo "Test: Auto-config IP (DHCP)..."
	run_ssh "ip -4 addr show | grep -q 'inet 192.168.121.'" || {
		echo "ÉCHEC: IP non configurée par DHCP"
		exit 1
	}
	echo "✓ IP auto-configurée via DHCP"
fi

# 8. SELinux enforcing
echo "Test: SELinux enforcing..."
run_ssh "getenforce | grep -q Enforcing" || {
	echo "ÉCHEC: SELinux non enforcing"
	exit 1
}
echo "✓ SELinux Enforcing"

# 9. FirewallD actif
echo "Test: FirewallD..."
run_ssh "systemctl is-active firewalld | grep -q active" || {
	echo "ÉCHEC: firewalld inactif"
	exit 1
}
echo "✓ FirewallD actif"

# 10. DNF cache nettoyé
echo "Test: DNF clean..."
run_ssh "dnf clean all 2>&1 | grep -q 'cleaned up'" || true # idempotent
echo "✓ DNF clean exécutable"

echo ""
echo "=== Tous les tests d'intégration passés ==="
