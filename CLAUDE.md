# CLAUDE.md — homelab-as-code

Contexte et mémoire du projet d'apprentissage **Administration système & réseaux, Cloud, DevOps**.
À lire au début de chaque session (Claude Code ou chat). À mettre à jour à la fin de chaque journée de travail.

---

## 1. Objectif

- Devenir opérationnel sur les tâches réelles d'un poste **DevOps / admin sys & réseau**, en tenant compte de l'IA : maîtriser les fondamentaux, ne pas perdre de temps sur ce que l'IA automatise déjà (sauf si c'est essentiel pour comprendre).
- Avoir un **projet personnel visible sur GitHub** : ce dépôt (`homelab-as-code`, public).
- Échéance perso : **quelque chose de vraiment concret avant le Nouvel An (fin 2026)**.
- Budget : **0 €** pendant la phase d'apprentissage (pas de VPS ni de cloud payant). AWS plus tard.

## 2. Profil de l'apprenant

- Vient du développement logiciel. À l'aise avec le terminal Linux.
- Se décrit comme **débutant en réseau** (notions IP/sous-réseaux/DNS à consolider).
- Pas encore de certification.
- Langue de travail : **français**.

## 3. Environnement

| Élément | Valeur |
|---|---|
| Machine hôte | Ubuntu, i7 8e gén., 16 Go RAM |
| Virtualisation | KVM / libvirt / virt-manager |
| Interface Wi-Fi hôte | `wlp3s0` — 192.168.0.81/24, passerelle 192.168.0.1 |
| Réseau libvirt par défaut | `virbr0` — 192.168.122.0/24 |
| Docker | 172.17–19.0.0/16 |
| **Réseau du lab** | `lab-net` — 10.10.10.0/24, NAT, bridge `virbr10`, passerelle 10.10.10.1, DHCP .100–.200, autostart |
| Image de base | `noble-base.img` (Ubuntu 24.04 cloud image) — **ne pas supprimer** (backing file des VM) |
| VM | `srv01` — utilisateur `sysadmin` (sudo), disque `/var/lib/libvirt/images/srv01.qcow2` en copy-on-write, recréée par `lab/vms/create-srv01.sh` ; IP DHCP variable (dernière : 10.10.10.130) |

## 4. Structure du dépôt

```
homelab-as-code/
├── CLAUDE.md        # ce fichier
├── notes/           # récaps de journées (J01.md, J02.md…)
└── lab/
    ├── network/     # définitions XML des réseaux libvirt (lab-net…)
    └── vms/         # srv01-user-data.yaml (cloud-init), create-srv01.sh
```

## 5. Méthode de travail (règles pour Claude)

1. **Nouveau sujet → à la main, dans le chat.** L'apprenant tape lui-même les commandes ; Claude explique, pose des questions, corrige. Claude ne fait pas le travail à sa place.
2. **Claude Code → seulement pour ce qui a déjà été fait une fois à la main** : relire, scripter, automatiser, documenter.
3. Toujours expliquer le **pourquoi** avant le **comment**. Un mini-quiz en fin de séance.
4. Diagnostic méthodique : hypothèse → commande qui la prouve → correction. Pas de « recréer la VM au hasard ».
5. Chaque séance se termine par un récap dans `notes/` (fait / problème en cours / prochaine étape) et un commit.
6. Rythme visé : environ 3 h par jour, 5 jours par semaine (à ajuster selon l'emploi du temps).

## 6. Feuille de route

Statut : ✅ fait · 🟡 en cours · ⬜ à faire

### Phase 1 — Fondations Linux & réseau
- ✅ J01 : révision réseau (IP/CIDR, passerelle, DNS, NAT, plages privées), calcul de sous-réseaux
- ✅ J01 : réseau libvirt `lab-net` + VM `srv01` via cloud-init
- ✅ J02 : accès SSH à srv01 (conflit avec le groupe `admin` → utilisateur `sysadmin`)
- ✅ J02 : durcissement SSH (`/etc/ssh/sshd_config.d/05-hardening.conf`), automatisé via `write_files` cloud-init
- ✅ J02 : script `lab/vms/create-srv01.sh` (recréation idempotente, testé)
- ⬜ **J03 : réservation DHCP (IP fixe pour srv01 dans `lab-net`)**
- ⬜ Utilisateurs, groupes, permissions, sudo
- ⬜ systemd (services, timers), journald, logs
- ⬜ Paquets, disques, LVM, montage
- ⬜ Pare-feu (nftables/ufw), DNS (resolver, serveur local), DHCP

### Phase 2 — Services & multi-VM
- ⬜ Plusieurs VM (srv02…), routage entre sous-réseaux
- ⬜ Serveur web + reverse proxy (nginx), TLS
- ⬜ Sauvegardes, supervision de base

### Phase 3 — Automatisation & DevOps
- ⬜ Bash avancé, Ansible (configurer les VM du lab)
- ⬜ Git workflow, CI/CD (GitHub Actions)
- ⬜ Docker / Docker Compose
- ⬜ Infrastructure as Code (Terraform/OpenTofu avec le provider libvirt)
- ⬜ Kubernetes (k3s sur le lab)
- ⬜ Observabilité (Prometheus, Grafana)

### Phase 4 — Cloud
- ⬜ AWS (VPC, EC2, IAM, S3) — quand le budget le permet

## 7. Points ouverts

- L'IP de srv01 change à chaque recréation → réservation DHCP dans `lab-net` (J03).
- 117 mises à jour en attente sur srv01 → partie « Paquets ». Ne pas lancer `do-release-upgrade`.
- Script : ajouter `cloud-init schema -c` sur le user-data et `ssh-keygen -R` de l'ancienne IP.

## 8. Journal des séances

| Jour | Date | Résumé |
|---|---|---|
| J01 | 29/11/2026 | Révision réseau, sous-réseaux, `lab-net`, image de base, srv01 créée. Blocage SSH. |
| — | 30/11 → 06/12 | Pause (manque de temps). |
| J02 | 07/12/2026 | Blocage SSH résolu (`admin` → `sysadmin`), durcissement SSH, script `create-srv01.sh` testé. Récap : `notes/J02.md`. |

## 9. Points à retenir

- Taille de bloc = 2^(32 − CIDR) ; les octets vont de 0 à 255 (256 n'existe pas).
- /29 = 8 adresses, 6 hôtes utilisables (réseau + broadcast exclus).
- Supprimer `noble-base.img` rend les VM en copy-on-write inutilisables.
- Commandes réseau de base : `ip -br a`, `ip r`, `resolvectl status`, `ss -tulpn`, `dig`, `tracepath`.
- `/etc/group` = groupes, `/etc/passwd` = utilisateurs. Ne pas nommer un utilisateur `admin` sur Ubuntu.
- Cloud-init ne s'exécute qu'une fois par instance (nouveau disque ou `cloud-init clean` pour rejouer).
- `sshd` : première valeur lue gagne ; `sshd_config.d/` lu par ordre alphabétique → préfixes à 2 chiffres. Vérifier avec `sshd -T`.
- YAML valide ≠ cloud-init valide (`writes_files` ignoré sans erreur).
- Toujours `shellcheck` avant d'exécuter un script Bash.
