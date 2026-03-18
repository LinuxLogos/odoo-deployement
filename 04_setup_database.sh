#!/bin/bash
# =============================================================================
# 04_setup_database.sh — Création de l'utilisateur PostgreSQL pour Odoo
# =============================================================================
# Odoo 19 + PostgreSQL 18 — Ubuntu Server 24.04 LTS
# =============================================================================

set -e

echo "=============================================="
echo "  ÉTAPE 4 — Configuration de la base de données"
echo "=============================================="

# ─── Variables ────────────────────────────────────────────────────────────────
# ⚠️  Modifiez ce mot de passe avant d'exécuter ce script en production !
DB_USER="odoo"
DB_PASSWORD="PIAannex%2025%"

# ─── Création de l'utilisateur système odoo (si absent) ───────────────────────
echo "[1/3] Création de l'utilisateur système 'odoo'..."
if id "$DB_USER" &>/dev/null; then
    echo "  → L'utilisateur '$DB_USER' existe déjà, étape ignorée."
else
    sudo useradd --system --create-home --home-dir /opt/odoo --shell /bin/bash "$DB_USER"
    echo "  → Utilisateur '$DB_USER' créé."
fi

# ─── Création de l'utilisateur PostgreSQL ─────────────────────────────────────
echo "[2/3] Création de l'utilisateur PostgreSQL '$DB_USER'..."
sudo -u postgres psql -tc "SELECT 1 FROM pg_roles WHERE rolname='${DB_USER}'" | grep -q 1 && {
    echo "  → L'utilisateur PostgreSQL '$DB_USER' existe déjà, étape ignorée."
} || {
    sudo -u postgres psql -c "CREATE USER ${DB_USER} WITH PASSWORD '${DB_PASSWORD}';"
    echo "  → Utilisateur PostgreSQL '$DB_USER' créé."
}

# ─── Attribution des droits superuser ─────────────────────────────────────────
echo "[3/3] Attribution des droits SUPERUSER à '$DB_USER'..."
sudo -u postgres psql -c "ALTER USER ${DB_USER} WITH SUPERUSER;"

echo ""
echo "✅ Utilisateur PostgreSQL '$DB_USER' configuré avec succès."
sudo -u postgres psql -c "\du ${DB_USER}"
echo ""
echo "⚠️  Rappel : changez le mot de passe dans config/odoo-server.conf (db_password)."
echo ""
