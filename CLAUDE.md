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
| VM | `srv01` — disque `srv01.qcow2` en copy-on-write, créée via `virt-install --import --cloud-init` ; dernière IP DHCP : 10.10.10.122 |

## 4. Structure du dépôt

```
homelab-as-code/
├── CLAUDE.md        # ce fichier
├── notes/           # notes de cours, récaps de journées (J01, J02…)
└── lab/
    ├── network/     # définitions XML des réseaux libvirt (lab-net…)
    └── vms/         # user-data cloud-init, scripts de création de VM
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
- 🟡 **J02 : accès SSH à srv01 (bloqué, voir §7)**
- ⬜ Durcissement SSH (`/etc/ssh/sshd_config.d/99-hardening.conf` : `PasswordAuthentication no`, `PermitRootLogin no`)
- ⬜ Script `lab/vms/create-srv01.sh` (recréation reproductible de la VM)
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

## 7. Problème en cours (à reprendre en priorité)

**Symptôme** : `ssh` vers srv01 → `Permission denied (publickey)`.

**Déjà vérifié** :
- La clé proposée par le client (SHA256:wU5oCM…) = clé du YAML cloud-init = `~/.ssh/id_ed25519.pub`.
- VM recréée deux fois : même résultat.
- Au boot : `cloud-init-local`, `cloud-init`, `cloud-config` en **failed** ; module `ssh_authkey_fingerprints` en échec → l'utilisateur `admin` n'a probablement pas été créé.

**Hypothèse principale (à prouver)** : le nom `admin` entre en conflit avec le groupe système `admin` d'Ubuntu (`useradd: group admin exists`).

**Commandes de vérification** :
```bash
sudo apt install -y libguestfs-tools
sudo virt-cat -d srv01 /var/log/cloud-init.log | grep -iE "useradd|failed to create|group admin|Traceback"
sudo virt-cat -d srv01 /etc/group | grep -E "^admin:"
```

**Correction si confirmée** : renommer l'utilisateur (ex. `sysadmin`) dans le user-data, recréer srv01, mettre à jour `~/.ssh/config`, puis `ssh-keygen -R <ancienne IP>`.

## 8. Journal des séances

| Jour | Date | Résumé |
|---|---|---|
| J01 | 29/11/2026 | Révision réseau, sous-réseaux, `lab-net`, image de base, srv01 créée. Blocage SSH. |
| — | 30/11 → 06/12 | Pause (manque de temps). |
| J02 | 07/12/2026 | Reprise : diagnostic SSH/cloud-init. |

## 9. Points à retenir

- Taille de bloc = 2^(32 − CIDR) ; les octets vont de 0 à 255 (256 n'existe pas).
- /29 = 8 adresses, 6 hôtes utilisables (réseau + broadcast exclus).
- Supprimer `noble-base.img` rend les VM en copy-on-write inutilisables.
- Commandes réseau de base : `ip -br a`, `ip r`, `resolvectl status`, `ss -tulpn`, `dig`, `tracepath`.
