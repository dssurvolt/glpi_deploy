Je te confie une mission technique structurante qui s'inscrit dans notre projet d'amélioration de notre solution GLPI actuellement en production (on-premise). L'objectif est de construire, sur ta machine locale sous Ubuntu 24, un environnement de référence complet, documenté et reproductible, qui servira de base pour notre future mise en production.

Voici les instructions détaillées.


OBJECTIF GÉNÉRAL

Déployer GLPI en local (Ubuntu 24) via Docker avec des conteneurs séparés, le configurer conformément aux bonnes pratiques ITIL, mettre en place la gestion des incidents de sécurité, et automatiser l'ensemble de la configuration avec Ansible - en anticipant la migration vers la production.


PARTIE 1 - DÉPLOIEMENT DOCKER

Le déploiement doit reposer sur une architecture Docker multi-conteneurs, avec un conteneur dédié à GLPI (PHP/Apache), un conteneur dédié à la base de données (MariaDB ou MySQL) obligatoirement séparé, des volumes persistants pour les fichiers de données GLPI, et optionnellement un conteneur Nginx en reverse proxy.

Points de vigilance :
Utilise Docker Compose pour orchestrer l'ensemble.
Définis des volumes nommés pour la base de données ET les répertoires de données GLPI (/var/lib/glpi, /etc/glpi, /var/log/glpi).
Utilise un fichier .env pour centraliser les variables sensibles (credentials DB, ports, versions).
Veille à la séparation des réseaux Docker (réseau interne DB / GLPI, réseau externe GLPI / hôte).

Outils recommandés : Docker Engine + Docker Compose v2, Portainer (interface de gestion Docker, optionnel), documentation officielle GLPI sur glpi-install.readthedocs.io.


PARTIE 2 - BACKUP DE LA BASE DE DONNÉES

Mets en place une stratégie de sauvegarde automatisée comprenant un script mysqldump planifié via cron ou un conteneur sidecar dédié, une rotation des sauvegardes sur 7 jours glissants minimum, un stockage des backups dans un répertoire monté en volume sur l'hôte, et impérativement un test de restauration documenté.

Outils recommandés : mysql-cron-backup (image Docker dédiée), restic ou duplicati pour des sauvegardes chiffrées si nécessaire.


PARTIE 3 - PRÉPARATION À LA MIGRATION PRODUCTION

Notre instance GLPI actuelle est en production (on-premise, non dockerisée). Tu dois anticiper la migration future en préparant trois volets.

Migration de l'ancienne base de données : procédure d'export depuis l'instance de prod actuelle via mysqldump, procédure d'import dans le nouveau conteneur MariaDB, vérification de la compatibilité des versions GLPI et du schéma DB, script de vérification post-migration (intégrité des données).

Raccordement des répertoires de données : identifier les répertoires critiques de l'instance actuelle (files/, config/, marketplace/), prévoir leur montage comme volumes Docker dans le nouvel environnement, et documenter le mapping précis chemin source (prod) vers volume Docker (cible).

Dockerisation de l'instance de production : rédiger une procédure de bascule (runbook) claire avec points de rollback, et prévoir un environnement de staging intermédiaire si possible.


PARTIE 4  AUTOMATISATION ANSIBLE

L'ensemble de la configuration doit être automatisé via Ansible pour être reproductible et versionné. La structure de projet recommandée est la suivante :

    glpi-ansible/
    ├── inventory/
    │   └── hosts.yml
    ├── group_vars/
    │   └── all.yml
    ├── roles/
    │   ├── docker/
    │   ├── glpi/
    │   ├── backup/
    │   └── glpi-config/
    └── playbook.yml

Le périmètre des playbooks à couvrir inclut l'installation et la configuration de Docker sur l'hôte Ubuntu 24, le déploiement du docker-compose.yml GLPI, la configuration initiale de GLPI (paramètres de base, entités, profils), la mise en place des tâches cron de backup. L'idempotence est obligatoire : chaque playbook doit pouvoir être rejoué sans effet de bord.

Outils recommandés : Ansible >= 2.14 (installation via pip ou apt), collection community.docker, Ansible Lint pour la qualité du code, Molecule pour les tests de rôles (optionnel, apprécié).


PARTIE 5  CONFIGURATION GLPI : GESTION DES INCIDENTS (ITIL)

Une fois GLPI déployé, configure le module de gestion des incidents en conformité ITIL.

Workflows structurés : mettre en place le cycle de vie complet Déclaration / Qualification / Traitement / Clôture, configurer les statuts, les transitions autorisées et les acteurs (demandeur, technicien, valideur), et définir les règles de priorité via la matrice Impact x Urgence.

Gestion des problèmes : activer le module Problèmes dans GLPI, lier les incidents récurrents à des problèmes parents, et documenter la procédure d'identification des causes racines (méthode 5 Pourquoi ou Ishikawa).

Gestion des changements : activer le module Changements, configurer un circuit de validation (approbation N+1, comité CAB si applicable), et assurer la traçabilité des mises en production.

Playbooks opérationnels : créer dans GLPI une base de connaissances structurée pour les incidents récurrents ou critiques. Chaque playbook doit contenir le contexte, la procédure de diagnostic, les étapes de résolution et les modalités d'escalade.

Registre des incidents : configurer une vue / rapport consolidé servant de registre officiel des incidents du SI, incluant les champs ID, date, catégorie, priorité, technicien, statut et date de clôture.

Plugins recommandés :  Formcreator, Escalade, Behaviors.


PARTIE 6  GESTION DES INCIDENTS DE SÉCURITÉ

Cette partie est critique. Elle doit faire l'objet d'une configuration dédiée et cloisonnée, distincte de la gestion des incidents IT classiques.

Niveaux d'accès - 3 profils à créer :
N1 (Partenaires externes - MTN, Moov, etc.) : création et suivi de leurs propres tickets via portail web uniquement.
N2 (Personnel interne) : création, suivi et consultation de l'historique via portail web.
N3 (Administrateurs / RSSI) : accès complet aux entités, logs, workflows, SLA, profils et tableaux de bord.

Portails d'accès : configurer des interfaces adaptées par profil avec l'interface native GLPI simplifiée pour N1 et N2, et utiliser le plugin Formcreator pour des formulaires de déclaration structurés et ergonomiques.

Catégories dédiées sécurité : créer une arborescence de catégories distincte des incidents IT classiques (exemples : Compromission de compte, Malware, Phishing, Fuite de données, Accès non autorisé, DDoS).

Règles d'aiguillage automatique : configurer des règles métier GLPI pour router automatiquement les incidents de sécurité vers le groupe RSSI, et prévoir des notifications automatiques selon la criticité (P1 = alerte immédiate).

Fiche incident structurée  champs obligatoires : vecteur d'attaque, systèmes et actifs impactés, classification CID (Confidentialité / Intégrité / Disponibilité), criticité P1 (Critique) / P2 (Majeur) / P3 (Mineur), dates de détection, de déclaration et de résolution, actions correctives menées, pièces jointes (captures, logs).

Rapport de clôture (P1 / P2) : créer un template de rapport de clôture obligatoire pour les incidents P1 et P2, incluant les causes racines, la chronologie, les leçons apprises, les actions préventives et le responsable de suivi.

Tableau de bord RSSI : créer un tableau de bord temps réel dans GLPI affichant les incidents ouverts par criticité, les tendances, les SLA et les top catégories. Prévoir un archivage des incidents sur 5 ans minimum dans la politique de rétention DB, avec export PDF et Excel des rapports.

Plugins recommandés : Formcreator, Dashboard (natif GLPI 10+), PDF plugin, Data Injection.


LIVRABLES ATTENDUS

À l'issue de cette mission, les livrables suivants devront être versionnés dans un dépôt Git (GitLab ou GitHub) : le docker-compose.yml fonctionnel et commenté, les playbooks Ansible complets et idempotents, le script de backup DB accompagné d'une procédure de restauration testée, la procédure de migration (base de données + répertoires) depuis l'instance prod actuelle, la documentation technique (README.md) couvrant l'architecture, les prérequis et les instructions de déploiement, des captures d'écran ou une vidéo de démonstration des configurations GLPI (workflows, portails, dashboard RSSI), et si applicable un export de la configuration GLPI via API ou scripts SQL.


PLANNING SUGGÉRÉ

Semaine 1 : déploiement Docker et Ansible (infrastructure de base).
Semaine 2 : configuration GLPI ITIL (incidents, problèmes, changements).
Semaine 3 : configuration sécurité (profils, portails, formulaires, dashboard RSSI).
Semaine 4 : backup, procédure de migration, documentation et recette finale.

N'hésite pas à me faire des points d'avancement réguliers et à me solliciter si tu rencontres un blocage technique. Je reste disponible pour échanger.

Bonne mission.

Cordialement,