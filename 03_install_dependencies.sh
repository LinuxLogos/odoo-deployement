#!/bin/bash
# =============================================================================
# 03_install_dependencies.sh — Dépendances système + wkhtmltopdf
# =============================================================================
# Odoo 19 + PostgreSQL 18 — Ubuntu Server 24.04 LTS
# =============================================================================

set -e

echo "=============================================="
echo "  ÉTAPE 3 — Installation des dépendances"
echo "=============================================="

# Sécurisation : fail2ban contre les attaques par force brute
echo "[1/3] Installation d'OpenSSH et fail2ban..."
sudo apt install -y openssh-server fail2ban
sudo systemctl enable fail2ban --now

# Paquets système requis par Odoo et ses composants Python
echo "[2/3] Installation des paquets système requis par Odoo..."
sudo apt install -y \
    git \
    python3-pip \
    python3-venv \
    python3-dev \
    build-essential \
    wget \
    libxml2-dev \
    libxslt1-dev \
    libldap2-dev \
    libsasl2-dev \
    libjpeg-dev \
    zlib1g-dev \
    libpq-dev \
    nodejs \
    npm \
    postgresql-client

# wkhtmltopdf 0.12.6 — version compatible avec Odoo pour la génération de PDF
echo "[3/3] Installation de wkhtmltopdf 0.12.6..."
WKHTML_DEB="wkhtmltox_0.12.6-1.bionic_amd64.deb"
WKHTML_URL="https://github.com/wkhtmltopdf/packaging/releases/download/0.12.6-1/${WKHTML_DEB}"

sudo wget -q "${WKHTML_URL}" -O "/tmp/${WKHTML_DEB}"
sudo dpkg -i "/tmp/${WKHTML_DEB}" || true
sudo apt install -f -y   # Résoudre les dépendances manquantes

# Nettoyage
rm -f "/tmp/${WKHTML_DEB}"

echo ""
echo "✅ Toutes les dépendances sont installées."
wkhtmltopdf --version
echo ""
