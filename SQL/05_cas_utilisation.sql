-- ============================================================
-- Projet Bases de données 2 : agence d'intérim
-- Cas d'utilisation
-- ============================================================
-- Prérequis, à exécuter avant ce fichier et dans cet ordre :
--   1. le script de création des tables ;
--   2. le script de peuplement ;
--   3. le script des procédures, des déclencheurs et des vues
--      (Affiche_Montant, Affiche_Interimaire, la fonction pascontrat()
--      et son déclencheur, la vue Nb_Mission, le calcul automatique
--      du montant et de la date d'émission des fiches de paie).
--
-- Les cas sont exécutés dans l'ordre, avec le compte propriétaire (postgres).
-- Le cas 6 provoque volontairement une erreur : il est placé en dernier.
-- ============================================================

SET client_encoding TO 'UTF8'; -- Pour gérer les accents et autres


-- ------------------------------------------------------------
-- Cas 1 : calcul automatique du montant et de la date d'émission
--         des fiches de paie du peuplement
-- ------------------------------------------------------------
-- Fiche de paie des intérimaires ayant effectué des missions
-- avec calcul du montant et création de la date d'émission par trigger
SELECT * FROM FICHE_PAIE;

-- Résultat attendu : 4 lignes
--   FP001 | INT001 | 12.50 | 1750.00 | 09 | 2026 | 2026-09-30
--   FP002 | INT002 | 15.00 | 1800.00 | 09 | 2026 | 2026-09-30
--   FP003 | INT003 | 12.31 | 2462.00 | 11 | 2026 | 2026-11-30
--   FP004 | INT005 | 12.31 | 2462.00 | 11 | 2026 | 2026-11-30


-- ------------------------------------------------------------
-- Cas 2 : suivi de l'intérimaire INT006, de la signature du contrat au paiement
-- ------------------------------------------------------------

-- 1- Vérifions si l'intérimaire existe
SELECT * FROM INTERIMAIRE WHERE NumInterimaire = 'INT006';
-- Résultat attendu : INT006 | Garcia | Lucas | 2002-09-09 | 1

-- 2- Les compétences de l'intérimaire INT006
INSERT INTO COMPETENCES_INTERIMAIRE (NumInterimaire, NumCompetences, Niveau) VALUES
('INT006', 'COM006', 'Débutant');

-- 3- Signature d'un contrat pour la mission MIS006 : Développeur web junior
INSERT INTO CONTRAT (NumMission, NumInterimaire, DateDebut, DateFin, DateSignature) VALUES
('MIS006', 'INT006', '2026-12-15', '2026-12-30', '2026-12-01');

-- 4- Mission effectuée, les détails de la mission pour l'intérimaire
INSERT INTO DETAILS (NumMission, NumEntreprise, DateDebutMission, Duree, Lieu, Descriptions, Conditions) VALUES
('MIS006', 'ENT004', '2026-12-15', 90, 'Rennes', 'Développeur web junior chez TehcOuest',
'Travail en journée');

-- 5- Fin du mois de décembre 2026 : création de la fiche de paie
-- avec calcul du montant à l'insertion par un trigger
INSERT INTO FICHE_PAIE (NumFiche, NumInterimaire, Taux, Mois, Annee) VALUES
('FP005', 'INT006', 12.31, '12', 2026);

-- 6- Mission couverte par la fiche de paie
INSERT INTO MISSION_FICHE_PAIE (NumFiche, NumMission) VALUES
('FP005', 'MIS006');

-- 7- Fiche de paie de l'intérimaire avec montant et date d'émission
SELECT * FROM FICHE_PAIE WHERE NumInterimaire = 'INT006';
-- Résultat attendu : FP005 | INT006 | 12.31 | 1107.90 | 12 | 2026 | 2026-12-31


-- ------------------------------------------------------------
-- Cas 3 : procédure Affiche_Montant
-- ------------------------------------------------------------
CALL Affiche_Montant('12', 2026);
-- Résultat attendu (messages NOTICE) :
--   Intérimaire : INT006, Montant : 1107.90


-- ------------------------------------------------------------
-- Cas 4 : procédure Affiche_Interimaire
-- ------------------------------------------------------------
CALL Affiche_Interimaire('MIS003', '2026-11-02');
-- Résultat attendu (messages NOTICE) :
--   Intérimaire : INT003, Nom : Bernard, Prénom : Sofia
--   Intérimaire : INT005, Nom : Moreau, Prénom : Chloé


-- ------------------------------------------------------------
-- Cas 5 : vue Nb_Mission
-- ------------------------------------------------------------
-- Affiche pour chaque intérimaire le nombre de missions
SELECT * FROM Nb_Mission;
-- Résultat attendu : 6 lignes (numinterimaire, nbre_mission)
--   INT001 | 1, INT002 | 2, INT005 | 1, INT004 | 2, INT003 | 1, INT006 | 1


-- ------------------------------------------------------------
-- Cas 6 : déclencheur refusant la signature d'un contrat
--         pour un intérimaire ayant déjà un contrat en cours
-- ------------------------------------------------------------
-- On utilise l'intérimaire INT001 qui a déjà un contrat qui a débuté
-- le 1 septembre 2026 (2026-09-01) et qui prend fin le 30 septembre 2026 (2026-09-30).

-- ERREUR ATTENDUE : l'insertion est refusée par le déclencheur
--   ERREUR : Impossible de signer un nouveau contrat sans avoir fini le précédent
--   SQL state : P0001
INSERT INTO CONTRAT (NumMission, NumInterimaire, DateDebut, DateFin, DateSignature) VALUES
('MIS003', 'INT001', '2026-09-01', '2026-09-30', '2026-08-25');

-- Vérifions si le contrat a bien été refusé
-- (à exécuter séparément si l'exécution du script s'arrête à l'erreur précédente)
SELECT * FROM CONTRAT WHERE NumInterimaire = 'INT001';
-- Résultat attendu : 1 ligne, le contrat initial
--   MIS001 | INT001 | 2026-09-01 | 2026-09-30 | 2026-08-25


-- ------------------------------------------------------------
-- Cas 7 : rôle Interimaire
-- ------------------------------------------------------------
SET ROLE Interimaire;

-- Les informations le concernant (requête simple)
SELECT *
FROM Les_Interimaires;
-- Résultat attendu : 6 lignes (numinterimaire, nom, prenom)
--   INT001 | Martin | Léa,    INT002 | Dupont | Karim,  INT003 | Bernard | Sofia
--   INT004 | Petit | Yanis,   INT005 | Moreau | Chloé,  INT006 | Garcia | Lucas

-- Les détails des missions ayant eu lieu à Nantes de l'intérimaire (jointure)
SELECT *
FROM Details_Mission
WHERE Lieu = 'Nantes' AND NumInterimaire = 'INT002';
-- Résultat attendu : Nantes | INT002 | 100.00 (lieu, numinterimaire, total_duree)

-- Le nombre de contrats signés par l'intérimaire (agrégation)
SELECT *
FROM Nb_Mission
WHERE NumInterimaire = 'INT002';
-- Résultat attendu : INT002 | 2

-- L'intérimaire consulte les entreprises utilisatrices dans lesquelles il a été affecté (requêtes imbriquées avec IN, EXISTS)
SELECT *
FROM Mes_Entreprises;
-- Résultat attendu dans l'état initial de la base (avant le cas 2) : 9 lignes
--   (numentreprise, nom, ville, domaine, numinterimaire)
--   ENT001 | Atlantic Logistique | Nantes | Transport et logistique | INT001
--   ENT002 | BatiLoire | Saint-Nazaire | BTP | INT002
--   ENT001 | Atlantic Logistique | Nantes | Transport et logistique | INT003
--   ENT003 | Agro Vendée | La Roche-sur-Yon | Agroalimentaire | INT003
--   ENT001 | Atlantic Logistique | Nantes | Transport et logistique | INT005
--   ENT003 | Agro Vendée | La Roche-sur-Yon | Agroalimentaire | INT005
--   ENT004 | TechOuest | Rennes | Informatique | INT004
--   ENT001 | Atlantic Logistique | Nantes | Transport et logistique | INT002
--   ENT004 | TechOuest | Rennes | Informatique | INT004

SELECT *
FROM Mes_Entreprises
WHERE NumInterimaire = 'INT003';
-- Résultat attendu : 2 lignes
--   ENT003 | Agro Vendée | La Roche-sur-Yon | Agroalimentaire | INT003
--   ENT001 | Atlantic Logistique | Nantes | Transport et logistique | INT003


-- ------------------------------------------------------------
-- Cas 8 : rôle Directeur
-- ------------------------------------------------------------
SET ROLE Directeur;

-- Le directeur consulte les informations des intérimaires (requête simple)
SELECT NumInterimaire, Nom
FROM Les_Interimaires
GROUP BY NumInterimaire, Nom;
-- Résultat attendu : 6 lignes (INT001 Martin, INT004 Petit, INT002 Dupont, INT003 Bernard, INT005 Moreau, INT006 Garcia)

-- Le directeur consulte la fiche de paie du mois de janvier et de février de tous ses intérimaires (UNION)
SELECT *
FROM FICHE_PAIE
WHERE Mois = '09' AND NumInterimaire = 'INT001'
UNION
SELECT *
FROM FICHE_PAIE
WHERE Mois = '10' AND NumInterimaire = 'INT001'
ORDER BY NumInterimaire, Mois;
-- Résultat attendu : 1 ligne
--   FP001 | INT001 | 12.50 | 1750.00 | 09 | 2026 | 2026-09-30

-- Le directeur voit le nombre de contrats signés par intérimaire et par mois (GROUP BY)
SELECT C.NumInterimaire, EXTRACT(MONTH FROM DateSignature) AS Mois, COUNT(*) AS Nb_Contrat
FROM CONTRAT C
WHERE C.NumInterimaire = 'INT002'
GROUP BY C.NumInterimaire, Mois;
-- Résultat attendu : 2 lignes
--   INT002 | 9 | 1
--   INT002 | 12 | 1

-- Retour au compte propriétaire
RESET ROLE;
