#!/bin/bash
# =============================================================================
# 05_install_odoo19.sh — Clonage des sources Odoo 19 + environnement Python
# =============================================================================
# Odoo 19 + PostgreSQL 18 — Ubuntu Server 24.04 LTS
# =============================================================================

set -e

echo "=============================================="
echo "  ÉTAPE 5 — Installation d'Odoo 19"
echo "=============================================="

ODOO_HOME="/opt/odoo"
ODOO_SERVER_DIR="${ODOO_HOME}/odoo-server"
ODOO_VENV="${ODOO_HOME}/venv"
ODOO_USER="odoo"
ODOO_BRANCH="19.0"
ODOO_REPO="https://github.com/odoo/odoo.git"

# ─── Création et sécurisation du répertoire /opt/odoo ─────────────────────────
echo "[1/4] Préparation du répertoire ${ODOO_HOME}..."
sudo mkdir -p "${ODOO_HOME}"
sudo chown "${ODOO_USER}:${ODOO_USER}" "${ODOO_HOME}"
sudo chmod 755 "${ODOO_HOME}"

# ─── Clonage du dépôt Odoo 19 ─────────────────────────────────────────────────
if [ -d "${ODOO_SERVER_DIR}/.git" ]; then
    echo "[2/4] Le dépôt Odoo existe déjà — mise à jour..."
    sudo -u "${ODOO_USER}" git -C "${ODOO_SERVER_DIR}" pull
else
    echo "[2/4] Clonage du dépôt Odoo ${ODOO_BRANCH} (shallow clone)..."
    echo "      Source : ${ODOO_REPO}"
    sudo -u "${ODOO_USER}" git clone \
        --depth 1 \
        --branch "${ODOO_BRANCH}" \
        "${ODOO_REPO}" \
        "${ODOO_SERVER_DIR}"
fi

# ─── Création de l'environnement virtuel Python ────────────────────────────────
echo "[3/4] Création de l'environnement virtuel Python..."
sudo -u "${ODOO_USER}" python3 -m venv "${ODOO_VENV}"

# ─── Installation des dépendances Python d'Odoo ───────────────────────────────
echo "[4/4] Installation des dépendances Python (requirements.txt)..."
echo "      Cela peut prendre plusieurs minutes..."
sudo -u "${ODOO_USER}" bash -c "
    source ${ODOO_VENV}/bin/activate
    pip install --upgrade pip
    pip install -r ${ODOO_SERVER_DIR}/requirements.txt
"

echo ""
echo "✅ Odoo 19 installé dans ${ODOO_SERVER_DIR}"
echo "   Environnement Python : ${ODOO_VENV}"
echo ""
