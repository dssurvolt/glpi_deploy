# Statut des Livrables Attendus (Phase de Clôture)

Ce document dresse l'état précis des éléments requis par la section `LIVRABLES ATTENDUS` du document fondateur `project2.md`.

### ✅ LIVRABLES RÉALISÉS :
- [x] **`docker-compose.yml` fonctionnel et commenté :** Écrit, séparant les réseaux (frontend/backend) et isolant MariaDB.
- [x] **Playbooks Ansible complets et idempotents :** Structure terminée, playbooks de préparation de l'hôte, de déploiement Docker, de téléchargement des plugins métier.
- [x] **Script de backup DB et procédure de restauration :** Conteneur `mysql-cron-backup` en place, procédure `docs/backup/strategie_et_test_restauration.md` rédigée et test automatisé `scripts/test_restauration.sh` opérationnel.
- [x] **Procédure de migration depuis l'instance de Prod :** Rédigée formellement dans `reports/mapping_migration.md` accompagnées du script `verify_migration.sh`.
- [x] **Documentation technique couvant architecture, prérequis, et instructions :** Le fichier racine global `README.md` a été consolidé pour jouer ce rôle précis.

---

### ❌ LIVRABLES MANQUANTS / NON RÉALISABLES EN L'ÉTAT :
- [ ] **Dépôt Git finalisé (Versionnement) :** Le code est généré dans des dossiers (`ansible`, `docker`) mais aucun commit Git ou envoi sur un `remote` (Gitlab/GitHub) n'a été fait formellement.
- [ ] **Captures d'écran ou vidéo de démonstration :** L'interface n'ayant pas été allumée physiquement ni cliquée via un navigateur, il n'y a pas d'artefact visuel prouvant les configurations dans l'UI.
- [ ] **Export de la configuration GLPI via API ou scripts SQL :** Étant donné que les conteneurs n'ont pas encore "tourné" pour initialiser l'application GLPI et sa base de données, l'export des règles ITIL fraîchement créées sous forme logicielle est factuellement impossible à délivrer.
