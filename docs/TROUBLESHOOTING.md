# Dépannage

## Erreur : Box introuvable (404)

La box `generic/fedora44` ou `generic/fedora45` n'existe pas sur Vagrant Cloud
sous ce nom. La box par défaut `jtarpley/fedora44_base` est utilisée.

## Erreur : dépendance plugin `vagrant-mutate`

Ce plugin n'est plus requis. Si une ancienne version de `Vagrantfile` le
référence, mettez à jour le fichier.

## Avertissement OVMF (chemin loader)

```text
Libvirt failed to fully update the domain... /usr/share/OVMF/... →
/usr/share/edk2/ovmf/...
```

C'est bénin : sur Fedora, `/usr/share/OVMF/OVMF_CODE.secboot.fd` est un
symlink vers `/usr/share/edk2/ovmf/OVMF_CODE.secboot.fd`. Libvirt résout le
lien, ce qui génère une différence d'XML sans impact fonctionnel. La VM
démarre normalement.

## Erreur : plugins non initialisés

```bash
vagrant plugin repair
```

## Accès SSH impossible

Vérifiez que la VM a obtenu une adresse IP via DHCP sur le `private_network`
(ou que l'auto-config est activée avec `AUTO_CONFIG=true`).

```bash
vagrant ssh
```

## Permission denied sur socket libvirt

```text
Error while connecting to Libvirt: Error making a connection to libvirt URI qemu:///system:
Call to virConnectOpen failed: Failed to connect socket to
'/var/run/libvirt/libvirt-sock': Permission denied
```

**Cause** : L'utilisateur n'appartient pas au groupe `libvirt` ou la
session n'a pas été renouvelée.

**Solution** (hôte local) :

```bash
sudo usermod -aG libvirt $USER
# Déconnexion/reconnexion requise
```

**Solution** (CI/CD GitHub Actions) :

```bash
sudo vagrant up
sudo vagrant destroy
```

## IP statique ignorée (DHCP à la place)

**Symptôme** : `config.vm.network "private_network", ip: "192.168.121.50"`
est bien défini, mais la VM reçoit une adresse DHCP (ex. `.185`).

**Cause** : bug connu de Vagrant sur Fedora ≥ 36. Vagrant écrit des fichiers
`ifcfg` dans `/etc/sysconfig/network-scripts/`, que Fedora n'utilise plus
(NetworkManager emploie des *keyfiles*). L'IP statique est donc ignorée.
Références : `hashicorp/vagrant#12762`, `vagrant-libvirt#1541`.

**Contournement** : appliquer l'IP dans l'invité via `nmcli` dans le
provisioning, ou réserver l'IP côté DHCP libvirt. Ce projet n'implémente
pas l'IP statique pour cette raison.

## Alertes SELinux sur l'hôte (Fedora 45)

L'explorateur d'alertes SELinux peut signaler un refus d'accès `relabelfrom`
par `rpc-virtqemud` sur un fichier `.fd` temporaire dans `tmpfs`. C'est un
**problème connu de l'hôte Fedora 45** (`selinux-policy-targeted-45.26`),
non lié à ce projet.

**Ne générez pas de policy SELinux personnalisée** (cela affaiblit la
sécurité du système).

Ce refus n'empêche pas le bon fonctionnement de la VM.
