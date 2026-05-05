# Guide de Configuration ITIL V4 pour GLPI

**Auteur :** Architecte DevOps & ITSM Senior
**Phase :** Semaine 2 - Gestion des Services IT

Ce document détaille l'intégration des processus ITIL dans GLPI. Ces configurations seront appliquées via l'interface UI et/ou automatisées via les plugins dédiés.

## 1. Gestion des Incidents (Incident Management)

### 1.1 Matrice Priorité (Impact x Urgence)
Dans GLPI, naviguer vers **Configuration > Intitulés > Autre > Matrice de calcul des priorités**.
Configurez la matrice pour automatiser la priorité selon la criticité métier :
- **Urgence Haute + Impact Haut** = Priorité 1 (Critique)
- **Urgence Haute + Impact Moyen** = Priorité 2 (Majeur)
- **Urgence Moyenne + Impact Moyen** = Priorité 3 (Modéré)

### 1.2 Cycle de vie & Workflows
Naviguer vers **Assistance > Incidents**. Les statuts doivent refléter le standard ITIL :
1. **Nouveau** : Incident déclaré (Self-service N1/N2).
2. **En cours (Attribué)** : Qualifié et assigné à un technicien.
3. **En attente** : Dans l'attente d'un retour utilisateur ou fournisseur.
4. **Résolu** : Solution de contournement ou résolution définitive appliquée.
5. **Clos** : Validé par le demandeur (ou auto-clos après 7 jours).

## 2. Gestion des Problèmes (Problem Management)

Un **Problème** est la cause sous-jacente d'un ou plusieurs incidents.
1. Naviguer vers **Assistance > Problèmes**.
2. **Liaison** : Dans les incidents récurrents, utiliser l'onglet *Liaisons* pour attacher le ticket à un "Problème parent".
3. **Méthodologie Documentée** : Le champ description du Problème doit comporter une structure stricte :
   - *Symptômes initiaux*
   - *Analyse (5 Pourquoi / Ishikawa)*
   - *Cause Racine (Root Cause)*
   - *Solution de contournement (Workaround)*
   - *Solution définitive (Permanent Fix)*

## 3. Gestion des Changements (Change Management)

1. Naviguer vers **Assistance > Changements**.
2. Définir des **Gabarits de Changement** :
   - **Changement Standard** : Pré-autorisé, risque faible (ex: reset de mot de passe massif).
   - **Changement Normal** : Nécessitant une évaluation et une approbation via le **Comité Consultatif des Changements (CAB)**.
   - **Changement d'Urgence (Emergency)** : Pour résoudre un incident P1/Critique.
3. **Workflows de Validation** : Configurer les règles métier pour demander automatiquement l'approbation du N+1 du demandeur ou du groupe CAB selon l'impact.

## 4. Registre Officiel des Incidents
Utiliser une "Vue Personnalisée" partagée :
- **Colonnes obligatoires** : ID, Date d'ouverture, Catégorie, Priorité, Demandeur, Titre, Technicien assigné, Statut, Date de résolution.
- **Marque-page** : Enregistrer cette vue comme vue par défaut pour les managers IT et le RSSI.

## 5. Plugins Indispensables
Les plugins suivants sont automatisés via notre playbook Ansible (`glpi-config`) ou installables manuellement :
- **Formcreator** : Pour créer le portail de service (Catalogues de demandes structurés).
- **Behaviors** : Pour forcer la saisie de champs obligatoires (ex: Vecteur d'attaque pour un incident de sécurité).
