# Agence d'intérim — base de données PostgreSQL

Projet de **Bases de données 2** (L2 informatique) : conception et développement d'une base de données relationnelle PostgreSQL pour la gestion d'une agence d'intérim.

## Présentation

La base modélise l'activité d'une agence d'intérim : les intérimaires, leurs compétences, les missions proposées par les entreprises utilisatrices, les contrats signés et les fiches de paie.

Le projet couvre toute la chaîne de conception demandée :

- l'énoncé, le modèle Entité-Association et le modèle relationnel ;
- la création des tables et de leurs contraintes, puis un jeu de données de test ;
- des **procédures stockées**, des **déclencheurs** et des **vues** ;
- un **contrôle d'accès** par rôles ;
- des **cas d'utilisation** par rôle (requêtes simples, jointures, agrégations, requêtes imbriquées).

## Contenu de la base

**Tables** : `INTERIMAIRE`, `MISSION`, `CONTRAT`, `ENTREPRISE_UTILISATRICE`, `COMPETENCES`, `DETAILS`, `COMPETENCES_INTERIMAIRE`, `COMPETENCES_DETAILS`, `FICHE_PAIE`, `MISSION_FICHE_PAIE`.

**Procédures stockées**
- `Affiche_Montant(mois, annee)` : affiche le montant du mois de chaque intérimaire.
- `Affiche_Interimaire(mission, date)` : affiche les intérimaires d'une mission.

**Déclencheurs**
- Calcul automatique du montant et de la date d'émission d'une fiche de paie.
- Refus de la signature d'un contrat pour un intérimaire qui a déjà un contrat en cours.

**Vues** : `Nb_Mission`, `Les_Interimaires`, `Details_Mission`, `Mes_Entreprises`.

**Rôles** : `Directeur`, `Responsable_RH`, `Comptable`, `Salarie` et `Interimaire`, avec une hiérarchie de rôles.

## Modèles

| Modèle Entité-Association | Modèle relationnel |
|---|---|
| ![Modèle EA](modeles/modele_EA.png) | ![Modèle relationnel](modeles/modele_relationnel.png) |

Le fichier `modeles/modeles_agence_interim.drawio` contient les deux schémas modifiables avec [draw.io](https://app.diagrams.net).

## Structure du dépôt

```
.
├── README.md
├── LICENSE
├── sql/
│   ├── 01_creation_tables.sql
│   ├── 02_procedures_triggers_vues.sql
│   ├── 03_peuplement.sql
│   ├── 04_roles_droits.sql
│   └── 05_cas_utilisation.sql
├── modeles/
│   ├── modele_EA.png / .pdf
│   ├── modele_relationnel.png / .pdf
│   └── modeles_agence_interim.drawio
└── rapport/
    ├── rapport.tex
    ├── images/
    └── rapport.pdf
```

## Prérequis

- PostgreSQL (version utilisée : 18).
- `psql` ou pgAdmin pour exécuter les scripts.

## Installation

Créer la base, puis exécuter les scripts **dans cet ordre** :

```bash
createdb -U postgres AGENCE_INTERIM
psql -U postgres -d AGENCE_INTERIM -f sql/01_creation_tables.sql
psql -U postgres -d AGENCE_INTERIM -f sql/02_procedures_triggers_vues.sql
psql -U postgres -d AGENCE_INTERIM -f sql/03_peuplement.sql
psql -U postgres -d AGENCE_INTERIM -f sql/04_roles_droits.sql
```

Avec pgAdmin, ouvrir chaque fichier dans l'outil de requêtes et l'exécuter (F5).

Les déclencheurs sont créés avant le peuplement : les montants et les dates d'émission des fiches de paie sont ainsi calculés à l'insertion.

## Cas d'utilisation

Le script `sql/05_cas_utilisation.sql` regroupe huit cas, chacun avec son résultat attendu en commentaire :

1. calcul automatique des fiches de paie ;
2. suivi d'un intérimaire, de la signature du contrat au paiement ;
3. procédure `Affiche_Montant` ;
4. procédure `Affiche_Interimaire` ;
5. vue `Nb_Mission` ;
6. déclencheur refusant un contrat pour un intérimaire déjà sous contrat ;
7. rôle `Interimaire` ;
8. rôle `Directeur`.

Le cas 6 provoque **volontairement une erreur**. Sous pgAdmin, l'exécution du script s'arrête à cet endroit : exécutez alors les cas 7 et 8 séparément, en sélectionnant leur texte avant de lancer l'exécution. Les cas 7 et 8 utilisent `SET ROLE`.

Pour que les messages s'affichent avec les bons accents, le script commence par `SET client_encoding TO 'UTF8';`.

## Rapport

Le rapport complet (cahier des charges, développement, cas d'utilisation, conclusion) est dans `rapport/rapport.pdf`. Ses sources LaTeX sont dans `rapport/`.

## Usage de l'IA

Un outil d'IA générative (Claude) a été utilisé comme assistant, conformément à la politique du cours : recherche d'idées de sujets, relecture du modèle et du contrôle d'accès, explications de concepts, jeu de données de test, génération des schémas et de leur version draw.io, mise en forme du code LaTeX, transcription des requêtes dans le rapport et relecture de l'orthographe.

L'énoncé, la conception du modèle, les requêtes, les procédures stockées et les déclencheurs ont été réalisés par l'équipe.

## Licence

Ce projet est distribué sous licence **MIT** (voir le fichier `LICENSE`). Vous pouvez réutiliser et adapter ce travail en conservant la mention de ses auteurs.

## Auteurs

- Kossi Triomphe SOGNIKIN
- Têko Nafissa Falonne  KOUDOSSOU
- SAID ALI AHMED Bassam
- BEN ALI Saber
