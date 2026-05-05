#!/bin/bash
# Script de vérification d'intégrité post-migration GLPI

echo "🔍 Démarrage des vérifications post-migration..."

# 1. Vérification de la connexion DB
if docker exec glpi-db mariadb-admin ping -h localhost --silent; then
    echo "✅ Base de données : Accessible"
else
    echo "❌ Base de données : Inaccessible"
    exit 1
fi

# 2. Vérification des volumes de données
PATHS=("/etc/glpi" "/var/lib/glpi" "/var/log/glpi" "/var/www/html/files")
for path in "${PATHS[@]}"; do
    if docker exec glpi-app ls -d $path > /dev/null 2>&1; then
        echo "✅ Volume $path : Présent"
    else
        echo "❌ Volume $path : Manquant ou inaccessible"
    fi
done

# 3. Vérification de la version GLPI et état du schéma
echo "📊 État du schéma GLPI :"
docker exec -it glpi-app bin/console db:check

# 4. Vérification des droits sur les fichiers
echo "🔐 Vérification des permissions (/var/www/html/files) :"
docker exec -it glpi-app find /var/www/html/files -not -user www-data -ls | head -n 5
echo "Note: Si des fichiers ne sont pas à www-data, lancez: docker exec -it glpi-app chown -R www-data:www-data /var/www/html/files"

echo "🎯 Vérifications terminées."
