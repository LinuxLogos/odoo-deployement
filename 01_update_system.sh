#!/bin/bash
# =============================================================================
# 01_update_system.sh — Mise à jour et nettoyage du système
# =============================================================================
# Odoo 19 + PostgreSQL 18 — Ubuntu Server 24.04 LTS
# =============================================================================

set -e

echo "=============================================="
echo "  ÉTAPE 1 — Mise à jour du système"
echo "=============================================="

# Nettoyage du cache APT
echo "[1/7] Nettoyage du cache APT..."
sudo apt clean

# Mise à jour de la liste des paquets
echo "[2/7] Mise à jour de la liste des paquets..."
sudo apt update

# Résolution des paquets en attente de configuration
echo "[3/7] Reconfiguration des paquets en attente..."
sudo dpkg --configure -a

# Réparation des dépendances cassées
echo "[4/7] Réparation des dépendances cassées..."
sudo apt install -f -y

# Mise à niveau complète du système
echo "[5/7] Mise à niveau complète du système..."
sudo apt full-upgrade -y

# Suppression des paquets inutiles
echo "[6/7] Suppression des paquets obsolètes..."
sudo apt autoremove --purge -y

# Rechargement final de la liste des paquets
echo "[7/7] Rechargement de la liste des paquets..."
sudo apt update

echo ""
echo "✅ Système mis à jour avec succès."
echo ""
