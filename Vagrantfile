# -*- mode: ruby -*-
# vi: set ft=ruby :

# =============================================================================
# Vagrantfile — VM Fedora 44 sur libvirt/KVM
# =============================================================================

# -----------------------------------------------------------------------------
# 1. Vérification des plugins Vagrant requis
#    Empêche l'échec silencieux d'initialisation si un plugin est absent.
# -----------------------------------------------------------------------------
required_plugins = %w[vagrant-libvirt]
missing_plugins = required_plugins.select do |plugin|
  begin
    Gem::Specification.find_by_name(plugin)
    false
  rescue Gem::LoadError
    true
  end
end

unless missing_plugins.empty?
  abort "Plugins Vagrant manquants : #{missing_plugins.join(', ')}. " \
        "Installez-les avec : vagrant plugin install #{missing_plugins.join(' ')}"
end

# -----------------------------------------------------------------------------
# 2. Variables d'environnement Vagrant
# -----------------------------------------------------------------------------
ENV['VAGRANT_DEFAULT_PROVIDER'] = ENV.fetch('PROVIDER', 'libvirt')
ENV['LIBVIRT_DEFAULT_URI']      = 'qemu:///system'

# -----------------------------------------------------------------------------
# 3. Configuration de la VM
# -----------------------------------------------------------------------------
Vagrant.configure("2") do |config|
  # --- Box ---
  # Box tiers : jtarpley/fedora44_base (non officielle, provenance à vérifier)
  # Surchargeable via variables d'environnement BOX_NAME et BOX_VERSION
  config.vm.box         = ENV.fetch('BOX_NAME', 'jtarpley/fedora44_base')
  config.vm.box_version = ENV.fetch('BOX_VERSION', '2026.07.22')

  # --- Nom d'hôte de la VM ---
  config.vm.hostname = ENV.fetch('VM_NAME', 'fedora44-vm')

  # --- Réseau ---
  # Réseau privé DHCP (auto_config configurable via AUTO_CONFIG env var)
  # auto_config: false (défaut) → l'invité ne configure pas l'IP seul, contrôle total
  # auto_config: true → Vagrant configure l'IP automatiquement (DHCP)
  auto_config = ENV.fetch('AUTO_CONFIG', 'false') == 'true'
  config.vm.network "private_network", type: "dhcp", auto_config: auto_config
  # Note: forwarded_port ne fonctionne pas avec le provider libvirt
  # L'accès SSH se fait via l'IP privée (vagrant ssh ou ssh-config)

  # --- Dossier synchronisé ---
  config.vm.synced_folder ".", "/vagrant", type: "virtiofs"

# --- Provider libvirt / KVM ---
  config.vm.provider :libvirt do |libvirt|
    libvirt.driver        = "kvm"
    libvirt.memory        = ENV.fetch('MEMORY', '4096').to_i      # Mo
    libvirt.cpus          = ENV.fetch('CPUS', '2').to_i
    libvirt.autostart     = false
    libvirt.machine_type  = "q35"

    # Mémoire partagée avec source memfd (performance hôte)
    libvirt.memorybacking :access, mode: 'shared'
    libvirt.memorybacking :source, type: 'memfd'

    # Disque virtio secondaire (surchargeable via DISK_SIZE)
    libvirt.storage :file, size: ENV.fetch('DISK_SIZE', '20G'), bus: "virtio"

    # Disque additionnel optionnel (vdc) — surchargeable via EXTRA_DISK_SIZE
    # Mettre 'disabled' ou vide pour ne pas ajouter de disque
    extra_disk_size = ENV.fetch('EXTRA_DISK_SIZE', 'disabled')
    unless extra_disk_size.empty? || extra_disk_size == 'disabled'
      libvirt.storage :file, size: extra_disk_size, bus: "virtio", device: "vdc"
    end

    libvirt.nic_model_type = "virtio"
    libvirt.graphics_type = "spice"

    # UEFI / Secure Boot — géré par la box (jtarpley/fedora44_base)
    # Ne pas définir loader/nvram_template : la box fournit ses propres métadonnées UEFI
    # Définir ces valeurs cause des erreurs (NVRAM temp file, nvram_template not allowed)
  end

  # --- Provisioning ---
  # Contrôlé par la variable d'environnement VAGRANT_PROVISION (défaut: false)
  # Valeurs acceptées : true / false
  config.vm.provision "shell",
    path: "scripts/provision.sh",
    env: { "VAGRANT_PROVISION" => ENV.fetch('VAGRANT_PROVISION', 'false') }
end
