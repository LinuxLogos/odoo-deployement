# 🚀 Odoo 19 + PostgreSQL 18 — Déploiement sur Ubuntu Server 24.04 LTS

> Guide complet et scripts de déploiement pour une installation **production-ready** d'Odoo 19 avec PostgreSQL 18, optimisée pour la haute charge sur Ubuntu Server 24.04 LTS.

---

## 📋 Table des matières

- [Objectif](#-objectif)
- [Prérequis](#-prérequis)
- [Architecture](#-architecture)
- [Structure du dépôt](#-structure-du-dépôt)
- [Installation rapide](#-installation-rapide)
- [Installation détaillée](#-installation-détaillée)
- [Configuration](#-configuration)
- [Optimisation performances](#-optimisation-performances)
- [Gestion du service](#-gestion-du-service)
- [Accès à l'interface](#-accès-à-linterface)
- [Dépannage](#-dépannage)

---

## 🎯 Objectif

Ce dépôt fournit un ensemble de scripts et de fichiers de configuration permettant de déployer **Odoo 19** (ERP open source) avec **PostgreSQL 18** sur un serveur **Ubuntu 24.04 LTS**, en suivant les meilleures pratiques :

- ✅ Installation depuis les sources officielles GitHub d'Odoo
- ✅ Base de données PostgreSQL 18 depuis les dépôts officiels PGDG
- ✅ Environnement Python isolé via `venv`
- ✅ Gestion du service via **systemd**
- ✅ Paramètres d'optimisation pour environnements à **haute charge**
- ✅ Sécurisation de base (fail2ban, permissions fichiers)
- ✅ Génération PDF avec **wkhtmltopdf 0.12.6**

---

## 🖥️ Prérequis

| Composant         | Version recommandée |
|-------------------|---------------------|
| OS                | Ubuntu Server 24.04 LTS |
| PostgreSQL        | 18                  |
| Python            | 3.10+               |
| RAM               | 8 Go minimum (16 Go recommandé) |
| Stockage          | 50 Go SSD minimum   |
| Accès             | sudo / root         |

---

## 🏗️ Architecture

```
Ubuntu Server 24.04 LTS
│
├── PostgreSQL 18          (port 5432 — base de données)
├── Odoo 19                (port 8069 — application)
│   ├── /opt/odoo/odoo-server   ← code source
│   ├── /opt/odoo/venv          ← environnement Python
│   └── /var/log/odoo/          ← logs
└── systemd                (gestionnaire de service)
```

---

## 📁 Structure du dépôt

```
odoo19-deploy/
│
├── README.md                        ← Ce fichier
│
├── scripts/
│   ├── 01_update_system.sh          ← Mise à jour et nettoyage du système
│   ├── 02_install_postgresql18.sh   ← Installation PostgreSQL 18 (PGDG)
│   ├── 03_install_dependencies.sh   ← Dépendances système + wkhtmltopdf
│   ├── 04_setup_database.sh         ← Création utilisateur PostgreSQL
│   ├── 05_install_odoo19.sh         ← Clonage sources + environnement Python
│   └── 06_configure_service.sh      ← Permissions, logs, service systemd
│
└── config/
    ├── odoo-server.conf             ← Configuration Odoo (à personnaliser)
    ├── odoo.service                 ← Unité systemd
    ├── postgresql-perf.conf         ← Paramètres d'optimisation PostgreSQL
    ├── limits.conf                  ← Limites système (ulimit)
    └── sysctl.conf                  ← Paramètres noyau réseau/mémoire
```

---

## ⚡ Installation rapide

```bash
# 1. Cloner ce dépôt
git clone https://github.com/VOTRE_USERNAME/odoo19-deploy.git
cd odoo19-deploy

# 2. Rendre les scripts exécutables
chmod +x scripts/*.sh

# 3. Éditer la configuration avant de lancer
nano config/odoo-server.conf   # Modifier les mots de passe !

# 4. Exécuter les scripts dans l'ordre
sudo bash scripts/01_update_system.sh
sudo bash scripts/02_install_postgresql18.sh
sudo bash scripts/03_install_dependencies.sh
sudo bash scripts/04_setup_database.sh
sudo bash scripts/05_install_odoo19.sh
sudo bash scripts/06_configure_service.sh
```

> ⚠️ **Important :** Modifiez impérativement `admin_passwd` et `db_password` dans `config/odoo-server.conf` avant toute installation en production.

---

## 📖 Installation détaillée

Consultez les scripts individuels dans le dossier `scripts/` — chacun est commenté et correspond à une étape spécifique du déploiement.

---

## ⚙️ Configuration

Le fichier principal de configuration est `config/odoo-server.conf`. Les paramètres clés à adapter :

| Paramètre         | Description                              | Valeur par défaut         |
|-------------------|------------------------------------------|---------------------------|
| `admin_passwd`    | Mot de passe maître Odoo                 | **À changer absolument**  |
| `db_password`     | Mot de passe PostgreSQL de l'utilisateur | **À changer absolument**  |
| `xmlrpc_interface`| IP d'écoute de l'interface web           | `172.16.126.10`           |
| `workers`         | Nombre de workers HTTP                   | `20`                      |
| `db_maxconn`      | Pool de connexions DB                    | `64`                      |

---

## 🔧 Optimisation performances

Ce déploiement inclut des réglages avancés pour la haute charge :

**PostgreSQL** (`config/postgresql-perf.conf`) :
- `shared_buffers = 2GB`
- `effective_cache_size = 4GB`
- `max_connections = 200`
- `max_parallel_workers = 8`

**Noyau Linux** (`config/sysctl.conf`) :
- `net.core.somaxconn = 65536`
- `vm.swappiness = 10`

**Limites système** (`config/limits.conf`) :
- `nofile = 65536` pour les utilisateurs `odoo` et `postgres`

---

## 🛠️ Gestion du service

```bash
# Démarrer Odoo
sudo systemctl start odoo.service

# Arrêter Odoo
sudo systemctl stop odoo.service

# Redémarrer Odoo
sudo systemctl restart odoo.service

# Vérifier le statut
sudo systemctl status odoo.service

# Suivre les logs en temps réel
sudo tail -f /var/log/odoo/odoo-server.log
```

---

## 🌐 Accès à l'interface

Une fois le service démarré, accédez à Odoo via :

```
http://<IP_SERVEUR>:8069
```

Exemple avec l'IP par défaut de ce guide :
```
http://172.16.126.10:8069
```

---

## 🔍 Dépannage

**Le service ne démarre pas :**
```bash
sudo journalctl -u odoo.service -n 50 --no-pager
sudo tail -f /var/log/odoo/odoo-server.log
```

**Erreur de connexion PostgreSQL :**
```bash
sudo -u postgres psql -c "\du"   # Vérifier les utilisateurs
sudo systemctl status postgresql  # Vérifier que PostgreSQL tourne
```

**Permissions incorrectes :**
```bash
sudo chown -R odoo:odoo /opt/odoo /var/log/odoo
sudo chmod 640 /etc/odoo-server.conf
```

---

## 📄 Licence

Ce projet est distribué sous licence **MIT**. Vous êtes libre de l'utiliser, modifier et redistribuer.

---

## 🤝 Contributions

Les contributions sont les bienvenues ! N'hésitez pas à ouvrir une *issue* ou soumettre une *pull request*.
