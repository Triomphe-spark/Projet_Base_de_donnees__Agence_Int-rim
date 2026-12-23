-- ============================================================
-- Projet Bases de données 2 : agence d'intérim
-- Contrôle d'accès
-- ============================================================

-- I- Création des rôles

CREATE ROLE Directeur INHERIT;
CREATE ROLE Responsable_RH INHERIT;
CREATE ROLE Interimaire INHERIT;
CREATE ROLE Comptable;


-- II- Hiérarchie des rôles
GRANT Interimaire TO Responsable_RH;
GRANT Interimaire TO Comptable;
GRANT Interimaire TO Directeur;


-- III- Contrôle d'accès
-- 1- Droits du rôle Salarie
GRANT SELECT ON Les_Interimaires TO Interimaire;
GRANT SELECT ON MesContrat TO Interimaire;
GRANT SELECT ON MISSION TO Interimaire;
GRANT SELECT ON ENTREPRISE_UTILISATRICE TO Interimaire;
GRANT SELECT ON COMPETENCES TO Interimaire;
GRANT SELECT ON COMPETENCES_INTERIMAIRE TO Interimaire;
GRANT SELECT ON COMPETENCES_DETAILS TO Interimaire;
GRANT SELECT ON DETAILS TO Interimaire;
GRANT SELECT ON MesFichesPaie TO Interimaire;
GRANT SELECT ON Nb_Mission TO Interimaire;
GRANT SELECT ON Details_Mission TO Interimaire;
GRANT SELECT ON Mes_Entreprises TO Interimaire;

-- 2- Droits du rôle Responsable_RH
GRANT SELECT, INSERT, UPDATE, DELETE ON INTERIMAIRE TO Responsable_RH;
GRANT INSERT, UPDATE, DELETE ON CONTRAT TO Responsable_RH;
GRANT INSERT, UPDATE, DELETE ON MISSION TO Responsable_RH;
GRANT SELECT, INSERT, UPDATE ON MISSION_FICHE_PAIE TO Responsable_RH;
GRANT INSERT, UPDATE, DELETE ON ENTREPRISE_UTILISATRICE TO Responsable_RH;
GRANT INSERT, UPDATE, DELETE ON COMPETENCES TO Responsable_RH;
GRANT INSERT, UPDATE, DELETE ON COMPETENCES_INTERIMAIRE TO Responsable_RH;
GRANT INSERT, UPDATE, DELETE ON COMPETENCES_DETAILS TO Responsable_RH;
GRANT INSERT, UPDATE, DELETE ON DETAILS TO Responsable_RH;
GRANT SELECT, DELETE ON FICHE_PAIE TO Responsable_RH;

-- 3- Droits du rôle Comptable
GRANT SELECT, INSERT (NumFiche, NumInterimaire, Taux, Mois, Annee),UPDATE (Taux) ON FICHE_PAIE TO Comptable;
GRANT SELECT, INSERT, UPDATE ON MISSION_FICHE_PAIE TO Comptable;

-- 4- Droits du rôle Directeur
GRANT SELECT ON INTERIMAIRE TO Directeur;
GRANT SELECT ON FICHE_PAIE TO Directeur;
GRANT SELECT ON CONTRAT TO Directeur;
GRANT SELECT ON MesContrat TO Directeur;


-- 5- Droits sur les procédures
REVOKE ALL ON PROCEDURE Affiche_Montant(IN p_mois VARCHAR(10), IN p_annee NUMERIC(4)) FROM PUBLIC;
GRANT EXECUTE ON PROCEDURE Affiche_Montant(IN p_mois VARCHAR(10), IN p_annee NUMERIC(4)) TO Directeur;
GRANT EXECUTE ON PROCEDURE Affiche_Montant(IN p_mois VARCHAR(10), IN p_annee NUMERIC(4)) TO Comptable;