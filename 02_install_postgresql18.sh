#!/bin/bash
# =============================================================================
# 02_install_postgresql18.sh — Installation de PostgreSQL 18 (dépôt PGDG)
# =============================================================================
# Odoo 19 + PostgreSQL 18 — Ubuntu Server 24.04 LTS
# =============================================================================

set -e

echo "=============================================="
echo "  ÉTAPE 2 — Installation de PostgreSQL 18"
echo "=============================================="

# Installation des outils de base nécessaires au dépôt PGDG
echo "[1/6] Installation des prérequis (curl, ca-certificates)..."
sudo apt install -y curl ca-certificates

# Création du répertoire pour le dépôt PGDG
echo "[2/6] Création du répertoire PGDG..."
sudo install -d /usr/share/postgresql-common/pgdg

# Téléchargement de la clé GPG officielle PostgreSQL
echo "[3/6] Téléchargement de la clé GPG PostgreSQL..."
sudo curl -o /usr/share/postgresql-common/pgdg/apt.postgresql.org.asc \
    --fail https://www.postgresql.org/media/keys/ACCC4CF8.asc

# Ajout du dépôt PGDG pour la version Ubuntu en cours
echo "[4/6] Ajout du dépôt PGDG..."
. /etc/os-release
sudo sh -c "echo 'deb [signed-by=/usr/share/postgresql-common/pgdg/apt.postgresql.org.asc] \
https://apt.postgresql.org/pub/repos/apt ${VERSION_CODENAME}-pgdg main' \
> /etc/apt/sources.list.d/pgdg.list"

# Mise à jour de la liste des paquets avec le nouveau dépôt
echo "[5/6] Mise à jour des sources APT..."
sudo apt update

# Installation de PostgreSQL 18
echo "[6/6] Installation de PostgreSQL 18..."
sudo apt install -y postgresql-18

echo ""
echo "✅ PostgreSQL 18 installé avec succès."
sudo systemctl status postgresql --no-pager
echo ""
