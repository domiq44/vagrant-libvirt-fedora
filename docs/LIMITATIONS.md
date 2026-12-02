# Limitations & Architecture

## Limitations connues

- **Box tierce** `jtarpley/fedora44_base` : provenance non officielle.
  Auditer / builder sa propre box.
- **Disque système (vda)** non redimensionnable : taille figée par la
  box. Ajouter des disques via `libvirt.storage` (vdc+).
- **`auto_config: false`** sur private_network : pas d'IP auto-configurée.
  Utiliser `AUTO_CONFIG=true` ou une IP statique.
- **UEFI / Secure Boot désactivé** : pas de Secure Boot guest. Bénin ;
  workaround SELinux hôte documenté.
- **Tests d'intégration non exécutés en CI** : pas de validation VM réelle
  sur PR. Lancer `make test-integration` en local.
- **IP statique non supportée** : Vagrant ignore `ip:` sur Fedora ≥ 36
  (bug ifcfg). Utiliser DHCP ou `nmcli` dans l'invité. Détails dans
  [TROUBLESHOOTING.md](TROUBLESHOOTING.md).

## Sécurité & Choix d'architecture

- **UEFI/Secure Boot** : firmware OVMF fourni par la box (métadonnées
  UEFI). Secure Boot désactivé. Contournement de l'alerte SELinux
  `relabelfrom` sur hôte Fedora 45 (bug connu
  `selinux-policy-targeted-45.26`).
- **SELinux Enforcing** : vérifié dans les tests d'intégration
  (`getenforce`).
- **Rotation clé SSH** : clé Vagrant insécurisée remplacée automatiquement
  à la première connexion.
- **Réseau explicite** : `auto_config: false` (défaut) → l'invité ne
  configure pas l'IP seul, contrôle total. `AUTO_CONFIG=true` pour DHCP
  auto.
- **Mémoire partagée memfd** : performance hôte, isolation préservée.

## Métriques qualité

| Métrique | Valeur |
| --- | --- |
| Scripts couverts (tests unitaires) | 4/4 |
| Tests unitaires | 6 (100% pass) |
| Tests d'intégration | 11 base + 2 conditionnels |
| Jobs CI/CD | 2 (lint, validate) |
| Lignes code (scripts) | ~180 |
| Lignes tests | ~230 |
| Documentation | 8 fichiers docs |
| Dépendances externes | Vagrant, libvirt, bats, shellcheck, shfmt |
