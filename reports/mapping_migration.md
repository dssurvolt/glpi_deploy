# Stratégie de Migration & Mapping des Volumes

**Cible :** Transition GLPI On-Premise vers Docker
**Statut :** Planification (Phase 3)

## 1. Analyse des Sources de Données (Instance Actuelle)
Pour une migration réussie sans perte de contexte, nous devons extraire quatre blocs critiques de votre serveur actuel :

| Bloc | Chemin Standard (On-Premise) | Description |
| :--- | :--- | :--- |
| **Base de données** | `mysqldump` | Schéma, tickets, actifs, utilisateurs. |
| **Documents / Fichiers** | `/var/www/html/glpi/files/` | Pièces jointes, logos, dumps internes, sessions. |
| **Configuration** | `/var/www/html/glpi/config/` | Clés de chiffrement, config DB. |
| **Plugins** | `/var/www/html/glpi/marketplace/` & `/plugins/` | Extensions métier installées. |

## 2. Mapping vers l'Architecture Docker Cible
Dans notre nouvelle architecture, nous suivons la norme d'arborescence GLPI 10 pour une meilleure sécurité et isolation :

| Source (Prod Actuelle) | Volume Docker (Cible) | Chemin interne Conteneur |
| :--- | :--- | :--- |
| Export SQL (`.sql`) | `glpi_db_data` | Automatisé via Import initial |
| Directory `files/` | `glpi_files` | `/var/www/html/files` |
| Directory `config/` | `glpi_etc` | `/etc/glpi` |
| Directory `marketplace/` | `glpi_lib` | `/var/lib/glpi` (partiel) |
| Logs existants | `glpi_log` | `/var/log/glpi` |

## 3. Procédure de Migration Pas à Pas

### Étape A : Préparation (Coté Production)
1. Gel des écritures (Maintenance mode sur GLPI).
2. Export DB : `mysqldump -u root -p glpi > glpi_prod_export.sql`.
3. Compression des fichiers : `tar -czvf glpi_files.tar.gz /var/www/html/glpi/files`.

### Étape B : Transfert & Import (Coté Docker)
1. Déposer le dump SQL dans un dossier accessible par Docker.
2. Injecter la base : `cat glpi_prod_export.sql | docker exec -i glpi-db mariadb -u root -p`.
3. Extraire les archives `files` dans le point de montage du volume `glpi_files`.

### Étape C : Vérification Post-Migration
Une fois les volumes montés et la DB injectée, nous devons exécuter la commande de mise à jour du schéma (au cas où la version diffère légèrement) :
```bash
docker exec -it glpi-app bin/console db:update
```

## 4. Plan de Rollback
En cas d'échec critique (incompatibilité de plugin majeure ou corruption de schéma) :
1. Arrêt de la stack Docker : `docker compose down`.
2. Suppression des volumes temporaires.
3. Réactivation du service sur l'ancien serveur On-Premise.
4. Analyse des logs dans `glpi_log` pour identifier la cause racine.

---
**Attention particulière :** La clé de chiffrement située dans `config/config_db.php` (ou `local_define.php`) doit être impérativement transférée pour permettre le déchiffrement des mots de passe des collecteurs mail et autres comptes de service.
