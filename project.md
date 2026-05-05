# Projet GLPI Enterprise - Architecture & Déploiement

## 🎯 Vision Stratégique
Transformation d'un système ITSM legacy vers une architecture moderne, conteneurisée et automatisée sous Ubuntu 24.04.

## 🏗️ Architecture Technique
- **Système Hôte** : Ubuntu 24.04 LTS
- **Orchestration** : Docker & Docker Compose
- **Services** :
    - `glpi-app` : Service applicatif GLPI (PHP 8.3/FPM)
    - `glpi-db` : Base de données MariaDB 10.11+
    - `glpi-web` : Serveur Web (Apache ou Nginx)
    - `reverse-proxy` : Traefik ou Nginx Proxy Manager (SSL/TLS Let's Encrypt)
    - `glpi-cron` : Conteneur dédié aux tâches planifiées
- **Automatisation** : Ansible (Playbooks idempotents)

## 📅 Phases du Projet

### Phase 1 : Fondations & Infrastructure (Provisioning)
- Preparation des serveurs Ubuntu 24 via Ansible.
- Durcissement (hardening) du système (SSH, Firewall, Fail2ban).
- Installation et configuration du moteur Docker.

### Phase 2 : Déploiement Applicatif
- Conception du `docker-compose.yml` avec séparation stricte.
- Gestion des volumes persistants et sécurité des réseaux Docker.
- Déploiement de GLPI et configuration initiale.

### Phase 3 : Configuration ITIL & Workflows
- Paramétrage des entités et profils (N1, N2, N3).
- Mise en place des SLA/OLA.
- Automatisation du routage des incidents critiques.

### Phase 4 : Sécurité & Gouvernance
- Tableaux de bord RSSI.
- Stratégie de sauvegarde et tests de restauration (DRP/BRP).
- Gestion granulaire des accès.

### Phase 5 : Documentation & Passation
- Rédaction des Runbooks.
- Procédures de maintenance et mise à jour.

---

## 🛠️ Structure du Dépôt
- `ansible/` : Playbooks et rôles pour la préparation de l'hôte.
- `docker/` : Fichiers Compose et Dockerfiles personnalisés.
- `config/` : Configurations GLPI et plugins.
- `docs/` : Documentation technique et fonctionnelle.
- `scripts/` : Utilitaires de backup et maintenance.