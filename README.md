# 🛡️ GLPI Enterprise - Déploiement ITSM & Cybersécurité (Projet Reference)

Ce dépôt contient l'Infrastructure as Code (IaC) et la base documentaire complète pour le déploiement de **GLPI 10** en version conteneurisée sur Ubuntu 24. Il inclut une configuration avancée respectant les normes **ITIL V4** et des workflows dédiés à la **Cybersécurité**.

## 🏗️ Architecture

Le déploiement repose sur une stack Docker multi-conteneurs pour une forte isolation :
- **glpi-app** : Serveur web / PHP 8.3 applicatif (Image communautaire).
- **glpi-db** : Base de données **MariaDB 10.11 LTS** isolée sur le backend network.
- **nginx-proxy** : Reverse proxy pour gérer le trafic HTTP sécurisé.
- **glpi-db-backup** : Conteneur "sidecar" exécutant des dumps SQL chiffrés avec rotation sur 7 jours.

---

## 🚀 Prérequis et Déploiement

### Prérequis
- Un hôte **Ubuntu 24.04 LTS**.
- Un utilisateur avec privilèges `sudo`.
- `ansible` installé sur la machine exécutant le playbook.

### Exécution du Déploiement
Le projet est packagé via **Ansible** pour garantir une idempotence stricte.

1. Clonez ce dépôt.
2. Naviguez à la racine du projet.
3. Lancez le playbook (sur la machine locale) :
```bash
ansible-playbook -i glpi-ansible/inventory/hosts.yml glpi-ansible/playbook.yml -K
```
*Le playbook installera Docker, configurera les volumes, déploiera le `docker-compose` et injectera les scripts d'initialisation.*

---

## 📚 Base Documentaire & Runbooks

L'ensemble des procédures opérationnelles et des règles métier sont documentées dans leurs répertoires respectifs :

### 1. ITSM & ITIL (Semaine 2)
> Paramétrage des cycles de vie techniques.
- 📖 [Guide de Configuration ITIL (Incidents, Problèmes, Changements)](docs/itil/configuration_itil.md)
- 🚑 [Playbook (KB) - Résolution Incident Majeur (P1)](docs/playbooks/template_kb_p1.md)

### 2. Gouvernance Cyber Sécurité (Semaine 3)
> Isolation stricte des flux de sécurité.
- 🔒 [Architecture de Sécurité, Profils et Dashboard RSSI](docs/security/gouvernance_securite.md)
- 📝 [Template Post-Mortem : Rapport de clôture Sécurité](docs/security/rapport_cloture_p1_p2.md)

### 3. Migration & Backups (Semaine 4)
> Opérations de bascule depuis l'ancien cluster On-Premise.
- 🔄 [Stratégie de Bascule & Mapping des volumes natifs vers Docker](reports/mapping_migration.md)
- 💾 **Sauvegarde** : Rotation automatique (7 jours) dans `./docker/backups`.
- 🧪 **Test de Migration** : Lancer le script `./scripts/verify_migration.sh` post-déploiement.

---

## 🛠️ Extensions & Plugins inclus
La stack Ansible provisionne et installe de base les plugins GLPI suivants :
- **Formcreator** : Création de portails N1/N2 "User-friendly".
- **Behaviors** : Obligation de remplissage documentaire (ITIL).
- **PDF & Datainjection** : Export RSSI et intégration de parc externe.

---
*Maintenu par : Architecte DevOps & ITSM*
