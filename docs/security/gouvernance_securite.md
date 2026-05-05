# Guide d'Implémentation : Paramétrage de la Sécurité dans GLPI

Ce document est un mode opératoire. Il s'adresse à l'administrateur chargé de configurer GLPI. Suivez ces étapes dans l'interface pour configurer le système.

> **💡 Objectif Stratégique (La Vision) :** Pourquoi faire cela ? Par défaut, dans GLPI, un incident cyber (comme le vol du PC du PDG) est traité comme un simple incident technique (comme une imprimante en panne). Notre but ici est de créer une muraille de Chine technique. Nous allons brider au maximum ce que les profils de base (N1/N2) peuvent voir, et créer des règles qui interceptent les mots clés "Sécurité" pour les envoyer de force dans un coffre-fort que seul le Responsable Sécurité (N3) peut ouvrir.

---

## ÉTAPE 1 : Créer les 3 Profils d'accès (Groupes)
*Menu GLPI : `Administration` > `Profils`*

### 1. Profil N1 (Partenaires et Prestataires)
> *Vision :* Un prestataire externe (comme un réparateur) ne s'occupe que de ce qu'on lui confie. S'il accède à la liste de nos incidents, il pourrait fuiter des failles de sécurité de notre entreprise. On le rend donc "aveugle" au reste du système.

1. Cliquez sur **Ajouter**. Nommez-le : `Partenaire Externe (N1)`.
2. Allez dans l'onglet **Assistance**.
3. Cochez uniquement : **Créer un ticket** et **Ajouter un suivi à ses tickets**.
4. Décochez tout le reste (Lecture de tous les tickets, modification).
5. *Résultat : L'utilisateur externe ne verra qu'une page simple pour ouvrir un ticket et ne pourra voir que ses propres demandes.*

### 2. Profil N2 (Employé de l'entreprise)
1. Cliquez sur **Ajouter**. Nommez-le : `Personnel Interne (N2)`.
2. Allez dans l'onglet **Assistance**.
3. Cochez : **Créer un ticket**, **Ajouter un suivi**, et **Fermer ses tickets (Résolu)**.
4. Dans l'onglet **Outils**, accordez le droit de lecture sur la **Base de connaissances**.

### 3. Profil N3 (RSSI / Direction Sécurité)
1. Prenez le profil `Super-Admin` existant et dupliquez-le.
2. Nommez-le : `Superviseur Sécurité (N3)`.
3. Allez dans l'onglet **Assistance**. Assurez-vous qu'il a le droit de lire, modifier, assigner et supprimer **tous** les tickets.

---

## ÉTAPE 2 : Créer les catégories de Sécurité
*Menu GLPI : `Configuration` > `Intitulés` > `Catégories de tickets`*

1. Cliquez sur **Ajouter** et créez une catégorie parente nommée : `[SEC] Incident de Sécurité`.
2. Cliquez encore sur **Ajouter** pour créer ces sous-catégories (en choisissant `[SEC] Incident de Sécurité` dans le menu déroulant "Sous-élément de") :
   - `[SEC] Phishing (Email suspect)`
   - `[SEC] Vol ou perte de matériel`
   - `[SEC] Suspicion de Virus / Ransomware`
   - `[SEC] Usurpation d'identité (Identifiants volés)`

---

## ÉTAPE 3 : Règle Automatique (Le ticket va directement au RSSI)
Il ne faut pas que le support informatique de niveau 1 lise ces tickets.
*Menu GLPI : `Administration` > `Règles` > `Règles métier pour les tickets`*

1. Cliquez sur **Ajouter**. Nom du fichier : `Routage auto - Cyber Sécurité`.
2. Allez dans l'onglet **Critères** :
   - Cliquez sur **Ajouter un critère**.
   - Choisissez `Catégorie` | `commence par` | Valeur : `[SEC]`.
3. Allez dans l'onglet **Actions** :
   - Cliquez sur **Ajouter une action**.
   - Choisissez `Groupe de techniciens` | `Assigner` | Valeur : `Équipe Sécurité (N3)`.
4. *Résultat : Tout ticket créé avec une catégorie spéciale Sécurité est invisible pour le support classique et est envoyé aux experts réseau.*

---

## ÉTAPE 4 : Créer le Formulaire de Déclaration (Plugin Formcreator)
*Menu GLPI : `Administration` > `Formulaires`*

1. Cliquez sur **Ajouter**. Titre : `🚨 Déclarer un Incident de Cybersécurité`.
2. Allez dans l'onglet **Questions** et ajoutez exactement ces champs. Cochez "Obligatoire" pour chacun :
   - **Quel est le système touché ?** (Type = *Sélection d'un élément du parc / Ordinateur*)
   - **Vecteur d'attaque (Comment est-ce arrivé ?)** (Type = *Menu déroulant* -> Mettre les choix : Email, USB, Navigateur Web, Inconnu).
   - **Quand avez-vous remarqué l'anomalie ?** (Type = *Date et Heure*).
   - **Avez-vous des preuves ? (Capture d'écran)** (Type = *Fichier*).
3. Allez dans l'onglet **Cibles**. Cible = `Ticket`.
   - Modifiez la cible pour que, lorsque ce formulaire est validé, il génère un ticket automatiquement classé dans la catégorie `[SEC] Incident de Sécurité`.

---

## ÉTAPE 5 : Tableau de Bord RSSI
*Menu GLPI : Page d'accueil du Profil N3*

1. En haut à droite de l'accueil, cliquez sur l'icône de personnalisation du **Dashboard**.
2. Ajoutez un widget **Graphique Secteur (Camembert)** :
   - Source de données : *Tickets*.
   - Filtre : *Catégorie commence par [SEC]*.
   - Regrouper par : *Statut*.
3. Ajoutez un widget **Nombre simple** :
   - Source : *Tickets*.
   - Filtre : *Catégorie commence par [SEC]* ET *Priorité = Majeure/Critique*.
   - Titre : "Urgences Sécurité en cours".
