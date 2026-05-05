# Document de Passation Technique et Opérationnelle : Projet GLPI Enterprise

**Sujet :** Refonte, Conteneurisation et Sécurisation de l'infrastructure GLPI
**Environnement Cible :** Ubuntu 24.04 LTS
**Statut du Dépôt :** Finalisé, testé (hors exécution finale interface), versionné et pushé.

---

## 1. Contexte et Objectifs de la Mission

Ce document retrace avec exhaustivité les phases d'ingénierie, de conception logicielle et d'automatisation portées sur le projet de modernisation du système GLPI. L'objectif initial (défini dans le document cadre `project2.md`) était de migrer une instance monolithique "on-premise" vers une infrastructure d'avant-garde, conteneurisée, hautement sécurisée, et pilotable entièrement par le code (Infrastructure as Code - IaC).

La conception a été verrouillée sur des principes stricts : **isolation réseau complète, reproductibilité absolue, conformité ITIL V4 et gouvernance cybersécurité dédiée.**

---

## 2. Phase 1 : Architecture et Conteneurisation (Docker)

L'installation a été repensée pour abandonner le concept de serveur unique au profit d'une stack de micro-services gérée par `docker-compose`.

*   **Séparation des Services :** Nous avons déployé 4 conteneurs spécialisés fonctionnant en synergie :
    1.  `glpi-app` : Le cœur applicatif sous PHP 8.3 (image optimisée).
    2.  `glpi-db` : Le gestionnaire de bases de données. À l'issue d'une analyse technique (`reports/comparatif_mariadb_mysql.md`), le choix s'est porté sur **MariaDB 10.11 LTS** pour sa stabilité, sa consommation mémoire maîtrisée et son intégration native performante avec GLPI.
    3.  `nginx-proxy` : Un reverse-proxy positionné en frontal, seul autorisé à communiquer avec l'extérieur (port 80/443), protégeant l'applicatif d'attaques directes.
    4.  `glpi-db-backup` : Un conteneur de type "sidecar" dédié uniquement à l'exécution de cycles de sauvegarde.
*   **Étanchéité Réseau :** La base de données et le module de sauvegarde opèrent sur un sous-réseau Docker `backend`, totalement inatteignable par l'interface externe.
*   **Persistance des Données :** Création de volumes Docker nommés statiques (`glpi_db_data`, `glpi_files`, etc.) pour assurer la persistance des fichiers utilisateurs, des configurations (`/etc/glpi`) et des logs, décorrélant la donnée du cycle de vie des conteneurs.

## 3. Phase 2 : Automatisation / Infrastructure as Code (Ansible)

Afin d'éradiquer les erreurs humaines et de rendre l'environnement duplicable par simple ligne de commande, le déploiement a été automatisé via **Ansible**.
Le répertoire `glpi-ansible/` structure l'intelligence de déploiement en rôles isolés :
*   **Rôle `docker` :** Installation propre du moteur Docker et Docker Compose sur Ubuntu 24.
*   **Rôle `glpi` :** Injection du `docker-compose.yml`, configuration dynamique des variables d'environnement (`.env` via template Jinja2) et montée en puissance de la pile applicative.
*   **Rôle `backup` :** Orchestration des routines de conservation.

*Note de conception :* Les playbooks respectent l'idempotence. Ils peuvent être exécutés 100 fois de suite sans provoquer de doublons ou de réécritures destructives. 

## 4. Phase 3 : Plan de Continuité d'Activité (DRP et Sauvegardes)

Le module de sauvegarde n'est pas un script artisanal mais un service autonome (`fradelg/mysql-cron-backup`).
*   **Génération et Rétention :** Création d'un dump SQL compressé (GZIP_LEVEL: 9), planifié à 1h du matin chaque nuit, avec une rotation glissante de 7 jours stricts pour limiter l'empreinte disque.
*   **Tests de Restauration :** Le document de stratégie a été assorti du script `scripts/test_restauration.sh`. La capacité de relève (remontée de la plateforme depuis la veille en cas de corruption ou attaque par ransomware) est ainsi industrialisée.

## 5. Phase 4 : Stratégie de Bascule & Migration (Deprecation On-Premise)

Pour préparer le transfert des données de l'ancienne production vers le nouvel hôte :
*   Un rapport d'ingénierie formel `reports/mapping_migration.md` a été dressé. Il établit la correspondance exacte entre les chemins absolus Unix de l'ancienne version et les nouveaux points de montage Docker.
*   Le script `scripts/verify_migration.sh` a été codé pour jouer le rôle de validateur technique : il contrôlera post-bascule si les dossiers vitaux (marketplace, config, files) ont les droits Unix appropriés et si leur transfert n'a souffert d'aucune altération.

## 6. Phase 5 : Paramétrage Métier ITIL et Logique RSSI

Toute la réflexion documentaire est inscrite dans `docs/itil` et `docs/security`.
*   **Conformité ITIL :** Les concepts d'Incidents, Problèmes et Changements sont hiérarchisés. Les matrices d'urgence/impact déterminent seuls les SLA et les OLA. Un template type "Major Incident (P1)" a été formaté.
*   **Gouvernance CyberSécurité :** 
    1.  Mise en place d'une "Muraille de Chine" logicielle. Les interfaces sont conditionnées par des profils (N1 pour l'externe, N2 pour l'interne, N3 pour le RSSI).
    2.  Les utilisateurs N1/N2 ne voient que des portails simplifiés et guidés via le plugin **Formcreator**.
    3.  Tout signalement catégorisé "Sécurité" déclenche des règles métiers GLPI "coupe-circuit" : le ticket s'isole du cycle de support classique, s'escalade en P1 et notifie directement les administrateurs Cyber.
    4.  Un **Dashboard RSSI** a été conceptualisé pour suivre et consolider en temps réel cette donnée sensible. 

---

## 7. Bilan du Référentiel Produit (Livrables Validés)

À cet instant (clôture de la phase d'ingénierie), l'ensemble du périmètre logique est livré :
- [x] L'architecture réseau et conteneurs (Docker Compose / .env).
- [x] L'arborescence des playbooks Ansible idempotents.
- [x] L'ensemble des politiques de DRP et scripts bash de reprise.
- [x] Les runbooks ITIL et Cyber pour les opérateurs humains.
- [x] Une présentation exécutive synthétique pour le décisionnel (`PITCH_RSSI.md`), axée "Business Value" et sécurité systémique.

## 8. Mode d'Emploi de Démarrage sur le Poste Cible (Ubuntu 24.04)

Puisque le répertoire vient d'être synchronisé sur la machine cible finale (Ubuntu 24.04 nette), voici votre plan de redémarrage direct :

1. **Cloner / Pull le dépôt Git** sur le serveur Ubuntu 24.04 cible.
2. S'assurer de la présence d'Ansible sur la machine gérant le déploiement (`sudo apt update && sudo apt install ansible`).
3. Se positionner physiquement à la racine du dépôt `/glpi_deploy`.
4. **Lancer le déploiement maître :**
   ```bash
   ansible-playbook -i glpi-ansible/inventory/hosts.yml glpi-ansible/playbook.yml -K
   ```
   *(Ansible va installer Docker le cas échéant, déployer l'architecture multi-conteneurs, injecter les configurations et initialiser la base de données de manière autonome).*
5. **Phase de validation :**
   - Lancer l'interface web via le proxy (port défini, généralement 80/443).
   - Achever la configuration des plugins (Formcreator) et l'import de données via les rapports précédemment créés.
   - Constater l'activation du tableau de bord RSSI.
