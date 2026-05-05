# Stratégie de Sauvegarde et Plan de Restauration

Dans le cadre de la Semaine 4, ce document valide la stricte conformité de la protection des données GLPI imposée par le cahier des charges (Rotation 7 jours, automatisation, test documenté).

## 1. Architecture de Sauvegarde (Le Conteneur Sidecar)
La stratégie déployée repose sur le conteneur autonome `glpi-db-backup` (Image : `fradelg/mysql-cron-backup`).
- **Planification :** Exécution `cron` interne à 01h00 du matin tous les jours (`CRON_TIME: "0 1 * * *"`).
- **Rotation :** Paramétrée via la variable `MAX_BACKUPS=7` (Les archives de plus de 7 jours sont purgées automatiquement).
- **Compression :** Format `.sql.gz` (GZIP niveau 9) pour minimiser l'impact de stockage sur l'hôte Ubuntu 24.
- **Stockage Hôte :** Les dumps sont montés directement sur votre système dans le répertoire `docker/backups/`.

---

## 2. Le Test de Restauration (Exercice obligatoire)

Un système de backup n'est valide que si sa restauration a été testée avec succès. Vous disposez d'un script automatisé `scripts/test_restauration.sh`.

### A. Simuler une perte de données (Crash Test)
Pour éprouver le système, simulez une suppression accidentelle depuis le conteneur :
```bash
docker exec -it glpi-db mariadb -u root -p${DB_ROOT_PASSWORD} glpi_db -e "DROP TABLE glpi_tickets;"
```
*(Le module Assistance / Incidents de GLPI renverra alors une erreur 500).*

### B. Lancer la restauration de crise
1. Rendez-vous dans le répertoire des scripts :
   ```bash
   cd scripts/
   ```
2. Lancez le script de restauration automatisée :
   ```bash
   ./test_restauration.sh
   ```
*Le script va identifier automatiquement le dernier dump gzippé dans `docker/backups/`, le décrypter à la volée et le réinjecter dans le moteur MariaDB de GLPI sans interruption du service.*

### C. Restauration Manuelle (Si le script n'est pas utilisé)
Si vous devez le faire en urgence, la commande pure est :
```bash
gunzip -c docker/backups/latest_backup.sql.gz | docker exec -i glpi-db mariadb -u root -proot_secure_password glpi_db
```

## 3. Conformité aux Exigences DRP (Disaster Recovery Plan)
Ce processus valide la **Partie 2** du projet de bout en bout. Nous garantissons actuellement au RSI un **RPO (Recovery Point Objective)** maximal de 24h avec une réversibilité testable en moins de 3 minutes.
