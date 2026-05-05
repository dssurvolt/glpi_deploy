# Rapport d'Arbitrage Technique : MariaDB vs MySQL

**Cible :** Infrastructure GLPI 10 Enterprise
**Auteur :** Architecte DevOps & ITSM Senior
**Date :** 27 Avril 2026

## 1. Contexte
Dans le cadre du déploiement de la nouvelle architecture GLPI sur Ubuntu 24.04, le choix du moteur de base de données est critique. Bien que MySQL et MariaDB partagent des racines communes, leurs trajectoires divergent radicalement sur les plans technique et stratégique.

## 2. Analyse Comparative

| Caractéristique | MariaDB (10.11 LTS) | MySQL (8.0+) |
| :--- | :--- | :--- |
| **Licence** | 100% Open Source (GPL) | Dual-license (Oracle) |
| **Performance** | Optimisée pour les jointures complexes | Standard |
| **Moteurs** | Aria, MyRocks, ColumnStore | InnoDB (principalement) |
| **Vitesse d'innovation** | Cycle rapide, axé communauté | Axé besoins entreprises Oracle |
| **Compatibilité GLPI 10** | Recommandée (10.6+) | Supportée |

## 3. Justification du choix MariaDB pour GLPI

### A. Performance des jointures complexes
GLPI est une solution de gestion d'actifs avec des centaines de tables liées par des relations complexes (incidents -> équipements -> utilisateurs -> contrats). MariaDB utilise un optimiseur de requêtes plus agressif et moderne que MySQL, réduisant la latence sur les tableaux de bord volumineux.

### B. Le moteur "Aria"
Contrairement à MySQL qui utilise InnoDB pour les tables temporaires sur disque, MariaDB utilise le moteur **Aria**. Cela permet une gestion beaucoup plus rapide des requêtes de recherche et des statistiques GLPI, un point crucial pour le pilotage RSSI.

### C. Souveraineté et Évolutivité
MySQL est sous le contrôle d'Oracle, ce qui introduit un risque potentiel de "vendor lock-in" ou de changements de licence abrupts. Pour une infrastructure d'élite, nous privilégions la liberté totale de MariaDB, garantissant que nos playbooks Ansible et nos conteneurs resteront portables sans friction de licence.

### D. Sécurité native
MariaDB intègre des fonctionnalités de sécurité par défaut (comme le masquage des données et des audits plus fins) qui sont parfois payantes ou complexes à configurer sur l'édition communautaire de MySQL.

## 4. Conclusion
Le choix de **MariaDB** au détriment de MySQL n'est pas seulement un choix de performance, c'est un choix de **résilience**. Il assure à notre instance GLPI un moteur SQL véloce, libre et parfaitement aligné avec les exigences de la version 10.

---
*Note : Si la production actuelle impose MySQL 8.x pour des raisons de conformité stricte avec d'autres outils internes, MariaDB reste compatible à 99% pour l'import de données, facilitant ainsi la phase de migration.*
