#!/bin/bash
# Script de Récupération - Test de Restauration de la Base de Données GLPI

echo "⚠️  DEBUT DU PLAN DE RESTAURATION D'URGENCE"
echo "----------------------------------------------"

# Paramètres (Extraits automatiquement du .env si utilisé en production, mis en dur pour ce script standalone)
DB_PATH="../docker/backups"
DB_CONTAINER="glpi-db"
DB_USER="root"
DB_NAME="glpi_db"

# Recherche du dernier fichier de backup généré par le conteneur mysql-cron-backup
LATEST_BACKUP=$(ls -t $DB_PATH/*.sql.gz 2>/dev/null | head -n 1)

if [ -z "$LATEST_BACKUP" ]; then
    echo "❌ ÉCHEC : Aucun fichier de sauvegarde (*.sql.gz) trouvé dans $DB_PATH."
    echo "Veuillez vérifier que le conteneur 'glpi-db-backup' tourne depuis au moins 24h ou forcez un dump."
    exit 1
fi

echo "🔍 Fichier de restauration sélectionné : $LATEST_BACKUP"
echo "🔄 Décompression à la volée et injection dans la base $DB_NAME en cours..."

# Execution de la restauration à la volée (extraction vers stdout, injection dans stdin de docker)
# Note: Nous forçons MARIADB_PWD via les variables système pour éviter l'invite demande de mot de passe interactif
if gunzip -c "$LATEST_BACKUP" | docker exec -i $DB_CONTAINER sh -c 'export MYSQL_PWD=${MARIADB_ROOT_PASSWORD}; mariadb -u root '"$DB_NAME"
then
    echo "✅ SUCCÈS : La base de données $DB_NAME a été restaurée avec succès !"
    echo "👉 Rendez-vous sur d'interface GLPI pour valider le retour à la normale."
else
    echo "❌ ÉCHEC : Le processus de restauration a rencontré une erreur réseau ou d'identification."
    exit 1
fi

echo "----------------------------------------------"
echo "✅ FIN DE PROCEDURE"
