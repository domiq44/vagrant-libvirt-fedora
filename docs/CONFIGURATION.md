# Configuration

Les variables d'environnement et exemples `make` sont documentés dans
[USAGE.md](USAGE.md). Ce document couvre la modification directe du `Vagrantfile`.

## Changer la box

```ruby
config.vm.box = "jtarpley/fedora44_base"
config.vm.box_version = "2026.07.22"  # verrouille la version
```

## Ajuster les ressources

Dans le bloc `config.vm.provider :libvirt` :

```ruby
libvirt.memory = 8192   # Mo
libvirt.cpus   = 4
```

## Ajouter un disque supplémentaire

```bash
make up-full EXTRA_DISK_SIZE=50G
```

Ou dans le `Vagrantfile` :

```ruby
libvirt.storage :file, size: "50G", bus: "virtio", device: "vdc"
```

## Redimensionner le disque système (vda)

Non supporté par vagrant-libvirt : la box définit déjà le disque `vda` et un
second `libvirt.storage` avec `device: "vda"` provoque une erreur de duplication.
Pour contourner, ajouter un disque supplémentaire (`vdc`) ou builder sa propre box.

## Désactiver le synced folder

```ruby
config.vm.synced_folder ".", "/vagrant", type: "virtiofs", disabled: true
```
