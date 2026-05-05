# Playbook Opérationnel : Incident GLPI Majeur (P1) - Déni de Service ou Crash BD

**Niveau technique requis :** Expert (N3 / Sysadmin Senior / Architecte)
**Criticité de l'incident :** P1 (Majeure) - Impact Global sur l'entreprise

---

## 📌 ÉTAPE 1 : Confirmation et Analyse Périmétrique (T0)
Les premiers intervenants (N1/N2) n'ont pas pu rétablir le service via les actions de base (relance conteneurs, nettoyage inodes/disk space).

1. **Vérification de l'intégrité de l'hôte Docker :**
   ```bash
   ssh root@IP_DU_SERVEUR_GLPI
   dmesg -T | tail -n 50 | grep -i 'oom\|kill\|error'
   # Objectif : Détecter si le noyau ou le OOM Killer a sacrifié les conteneurs GLPI par manque de RAM.
   ```

2. **Analyse des journaux du proxy frontal (Nginx) :**
   ```bash
   cd /home/st4rk_18/glpi_deploy/docker/
   docker compose logs --tail=100 nginx-proxy
   # Objectif : Identifier si c'est un problème de réseau externe (502 Bad Gateway),
   # de socket PHP ou d'attaque DDoS ciblée.
   ```

## 📌 ÉTAPE 2 : Diagnostic Intra-Applicatif (T+10 min)
Le routage fonctionne mais l'application plante (Error 500 ou Page Blanche).

1. **Vérification des logs PHP/FPM et Applicatifs :**
   ```bash
   docker exec -it glpi-app tail -f /var/log/glpi/php-errors.log
   docker exec -it glpi-app tail -f /var/log/glpi/sql-errors.log
   # Identifiez une corruption de table, une boucle infinie ou un plugin récemment mis à jour ayant cassé FPM.
   ```

2. **Contrôle d'intégrité de la Base de Données (MariaDB) :**
   Si la base de données est suspectée (Lock SQL, Corruption) :
   ```bash
   docker exec -it glpi-db mariadb-admin -u root -p${DB_ROOT_PASSWORD} processlist
   # Vérifiez la présence de verrous mortels (Deadlocks) ou de processus bloquants.
   ```

## 📌 ÉTAPE 3 : Stratégies de Remédiation (Disaster Recovery)

- **Scénario A : Faille ou Plugin Défectueux (Application crashée)**
  Désactiver tous les plugins via la console CLI pour rétablir une "Safe Mode" :
  ```bash
  docker exec -it glpi-app bin/console plugin:deactivate --all
  docker compose restart glpi-app
  ```

- **Scénario B : Corruption Sévère de la Base de Données**
  Si le moteur InnoDB est corrompu ou qu'une migration a détruit le schéma. Vous devez opter pour un Rollback :
  1. Fermez le frontal Nginx pour couper les connexions entrantes.
  2. Lancez le plan de restauration validé (qui injectera le dernier `.sql.gz` de la nuit précédente) :
     ```bash
     cd ../scripts/
     ./test_restauration.sh
     ```

## 📌 ÉTAPE 4 : Cellule de Crise et Communication (T+30 min)
1. Activez le canal #Crise_IT avec la Direction des Systèmes d'Information.
2. Si le RTO (Time Objective) dépasse 45 minutes, préparez une bascule vers le serveur de contingence à froid.
3. **À la résolution complète :** Un ticket "Problème" et un "Post-Mortem" détaillé sont obligatoires (Voir modèle de rapport de clôture sécurité/infra).
