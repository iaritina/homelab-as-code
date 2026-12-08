#!/usr/bin/env bash
# Recrée la VM srv01 de zéro (idempotent) : à lancer en tant qu'utilisateur normal.
set -euo pipefail ## -e arrête le script dès qu'une commande échoue, -u transforme les variables non définies en erreur

export LIBVIRT_DEFAULT_URI="qemu:///system"

VM="srv01"
NETWORK="lab-net"
IMAGES_DIR="/var/lib/libvirt/images"
BASE_IMG="$IMAGES_DIR/noble-base.img"
DISK="$IMAGES_DIR/$VM.qcow2"
DISK_SIZE="20G"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
USER_DATA="$SCRIPT_DIR/$VM-user-data.yaml"
MAC_ADDRESS="52:54:00:10:10:0a"
EXPECTED_IP="10.10.10.10"

# --- 1. Prérequis ---
if [[ ! -f "$BASE_IMG" ]]; then
  echo "ERREUR : image de base introuvable : $BASE_IMG" >&2
  exit 1
fi

if [[ ! -f "$USER_DATA" ]]; then
  echo "ERREUR : user-data introuvable : $USER_DATA" >&2
  exit 1
fi

if ! virsh net-info "$NETWORK" &>/dev/null; then
  echo "ERREUR : réseau $NETWORK absent" >&2
  exit 1
fi

# --- 2. Suppression de l'ancienne VM (si elle existe) ---
if virsh dominfo "$VM" &>/dev/null; then
  virsh destroy "$VM" || true   # échoue si la VM est déjà éteinte : ce n'est pas grave
  virsh undefine "$VM"
fi
sudo rm -f "$DISK"              # -f : pas d'erreur si le disque n'existe pas

# --- 3. Nouveau disque (copy-on-write sur l'image de base) ---
sudo qemu-img create -f qcow2 \
  -b "$BASE_IMG" -F qcow2 \
  "$DISK" "$DISK_SIZE"

# --- 4. Création de la VM ---
virt-install --name "$VM" --memory 2048 --vcpus 2 \
  --disk path="$DISK",format=qcow2 --import --os-variant ubuntu24.04 \
  --network network="$NETWORK",model=virtio,mac="$MAC_ADDRESS" \
  --cloud-init user-data="$USER_DATA" --noautoconsole

  # --- 5. Nettoyage de l'ancienne empreinte SSH (la clé d'hôte change à chaque recréation) ---
ssh-keygen -R "$EXPECTED_IP" >/dev/null 2>&1 || true

# --- 6. Attente de l'IP (60 s maximum) ---
for _ in $(seq 1 30); do
  IP=$(virsh domifaddr "$VM" | awk '/ipv4/ {print $4}' | cut -d/ -f1)
  if [[ -n "$IP" ]]; then
    if [[ "$IP" == "$EXPECTED_IP" ]]; then
      echo "$VM est prête : $IP"
      exit 0
    else
      echo "ERREUR : réservation DHCP non appliquée : reçu $IP, attendu $EXPECTED_IP" >&2
      exit 1
    fi
  fi
  sleep 2
done
echo "ERREUR : pas d'IP après 60 s" >&2
exit 1
