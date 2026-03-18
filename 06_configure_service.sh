#!/bin/bash
# =============================================================================
# 06_configure_service.sh — Permissions, logs, service systemd + optimisations
# =============================================================================
# Odoo 19 + PostgreSQL 18 — Ubuntu Server 24.04 LTS
# =============================================================================

set -e

echo "=============================================="
echo "  ÉTAPE 6 — Configuration du service Odoo"
echo "=============================================="

ODOO_USER="odoo"
ODOO_LOG_DIR="/var/log/odoo"
ODOO_CONF_SRC="$(dirname "$0")/../config/odoo-server.conf"
ODOO_SERVICE_SRC="$(dirname "$0")/../config/odoo.service"
LIMITS_SRC="$(dirname "$0")/../config/limits.conf"
SYSCTL_SRC="$(dirname "$0")/../config/sysctl.conf"
PGSQL_PERF_SRC="$(dirname "$0")/../config/postgresql-perf.conf"

# ─── Répertoire de logs ────────────────────────────────────────────────────────
echo "[1/7] Création du répertoire de logs ${ODOO_LOG_DIR}..."
sudo mkdir -p "${ODOO_LOG_DIR}"
sudo chown "${ODOO_USER}:${ODOO_USER}" "${ODOO_LOG_DIR}"

# ─── Fichier de configuration Odoo ────────────────────────────────────────────
echo "[2/7] Déploiement de la configuration Odoo..."
sudo cp "${ODOO_CONF_SRC}" /etc/odoo-server.conf
sudo chown "${ODOO_USER}:${ODOO_USER}" /etc/odoo-server.conf
sudo chmod 640 /etc/odoo-server.conf

# ─── Service systemd ──────────────────────────────────────────────────────────
echo "[3/7] Installation du service systemd Odoo..."
sudo cp "${ODOO_SERVICE_SRC}" /etc/systemd/system/odoo.service
sudo systemctl daemon-reload

# ─── Limites système (ulimit) ─────────────────────────────────────────────────
echo "[4/7] Application des limites système (limits.conf)..."
# Ajout ou mise à jour dans /etc/security/limits.conf
if ! grep -q "odoo soft nofile" /etc/security/limits.conf; then
    sudo cat "${LIMITS_SRC}" | sudo tee -a /etc/security/limits.conf > /dev/null
    echo "  → Limites ajoutées."
else
    echo "  → Limites déjà présentes, étape ignorée."
fi

# ─── Paramètres noyau (sysctl) ────────────────────────────────────────────────
echo "[5/7] Application des paramètres noyau (sysctl.conf)..."
if ! grep -q "net.core.somaxconn" /etc/sysctl.conf; then
    sudo cat "${SYSCTL_SRC}" | sudo tee -a /etc/sysctl.conf > /dev/null
    echo "  → Paramètres ajoutés."
else
    echo "  → Paramètres déjà présents, étape ignorée."
fi
sudo sysctl -p

# ─── Optimisations PostgreSQL ─────────────────────────────────────────────────
echo "[6/7] Application des optimisations PostgreSQL..."
PG_CONF=$(find /etc/postgresql -name "postgresql.conf" 2>/dev/null | head -1)
if [ -n "${PG_CONF}" ]; then
    # Sauvegarde de la configuration originale
    sudo cp "${PG_CONF}" "${PG_CONF}.bak"
    # Ajout des paramètres en fin de fichier
    echo "# === Optimisations Odoo Production ===" | sudo tee -a "${PG_CONF}" > /dev/null
    sudo cat "${PGSQL_PERF_SRC}" | sudo tee -a "${PG_CONF}" > /dev/null
    sudo systemctl restart postgresql
    echo "  → PostgreSQL optimisé et redémarré."
else
    echo "  ⚠️ Fichier postgresql.conf introuvable, optimisation ignorée."
fi

# ─── Démarrage et activation du service Odoo ──────────────────────────────────
echo "[7/7] Démarrage et activation du service Odoo..."
sudo systemctl enable odoo.service
sudo systemctl start odoo.service

echo ""
echo "✅ Service Odoo configuré et démarré."
echo ""
sudo systemctl status odoo.service --no-pager
echo ""
echo "🌐 Accès à l'interface Odoo :"
IFACE_IP=$(grep xmlrpc_interface /etc/odoo-server.conf | cut -d'=' -f2 | tr -d ' ')
echo "   http://${IFACE_IP}:8069"
echo ""
echo "📋 Commandes utiles :"
echo "   sudo systemctl status odoo.service"
echo "   sudo tail -f /var/log/odoo/odoo-server.log"
echo ""
