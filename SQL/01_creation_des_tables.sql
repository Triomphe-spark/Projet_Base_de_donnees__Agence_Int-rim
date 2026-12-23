-- ============================================================
-- Projet Bases de données 2 : agence d'intérim
-- Création des tables et peuplement
-- ============================================================

-- I- Suppression des tables existantes

DROP TABLE IF EXISTS COMPETENCES_DETAILS;
DROP TABLE IF EXISTS COMPETENCES_INTERIMAIRE;
DROP TABLE IF EXISTS DETAILS;
DROP TABLE IF EXISTS CONTRAT;
DROP TABLE IF EXISTS MISSION_FICHE_PAIE;
DROP TABLE IF EXISTS MISSION;
DROP TABLE IF EXISTS COMPETENCES;
DROP TABLE IF EXISTS ENTREPRISE_UTILISATRICE;
DROP TABLE IF EXISTS FICHE_PAIE;
DROP TABLE IF EXISTS INTERIMAIRE;

-- II- Création des tables

CREATE TABLE INTERIMAIRE(
    NumInterimaire VARCHAR(10),
    Nom VARCHAR(50) NOT NULL,
    Prenom VARCHAR(50) NOT NULL,
    DateNaissance DATE NOT NULL,
	Telephone VARCHAR(15) NOT NULL,
    AnneesExp NUMERIC(2) NOT NULL CHECK (AnneesExp >= 0 AND AnneesExp <= 35),

    PRIMARY KEY (NumInterimaire)

);

CREATE TABLE MISSION (
	NumMission VARCHAR(10),
	Intitule VARCHAR(50) NOT NULL,
	Statut VARCHAR(10) CHECK (
		Statut in ('A venir', 'En cours', 'Terminée') OR NULL
	),
	
	PRIMARY KEY (NumMission)	
);

CREATE TABLE CONTRAT(
	NumMission VARCHAR(10),
	NumInterimaire VARCHAR(10),
    DateDebut DATE NOT NULL,
    DateFin DATE NOT NULL,
    DateSignature DATE NOT NULL,

    PRIMARY KEY (NumInterimaire, NumMission),
    FOREIGN KEY (NumMission) REFERENCES MISSION(NumMission) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (NumInterimaire) REFERENCES INTERIMAIRE(NumInterimaire) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE ENTREPRISE_UTILISATRICE (
	NumEntreprise VARCHAR(10),
	Nom VARCHAR(50) NOT NULL,
	Ville VARCHAR(20) NOT NULL,
	Domaine VARCHAR(100) NOT NULL,

	PRIMARY KEY (NumEntreprise)
);

CREATE TABLE COMPETENCES (
	NumCompetences VARCHAR(10),
	Intitule VARCHAR(50) NOT NULL,
	
	PRIMARY KEY (NumCompetences)
);

CREATE TABLE DETAILS (
    NumMission VARCHAR(10),
	NumEntreprise VARCHAR(10),
    DateDebutMission DATE NOT NULL,
    Duree NUMERIC(8,2) NOT NULL Default 0,
    Lieu VARCHAR(50) NOT NULL,
    Descriptions VARCHAR(400) NOT NULL,
    Conditions VARCHAR(50) NOT NULL,

    PRIMARY KEY (NumMission, NumEntreprise, DateDebutMission),
    FOREIGN KEY (NumMission) REFERENCES MISSION(NumMission) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (NumEntreprise) REFERENCES ENTREPRISE_UTILISATRICE(NumEntreprise) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE COMPETENCES_INTERIMAIRE (
	NumInterimaire VARCHAR(10),
	NumCompetences VARCHAR(10),
	Niveau VARCHAR(20) CHECK (
		Niveau in ('Débutant', 'Intermédiaire', 'Avancé')
	),
	
	PRIMARY KEY (NumInterimaire, NumCompetences),
	FOREIGN KEY (NumInterimaire) REFERENCES INTERIMAIRE  ON DELETE CASCADE ON UPDATE CASCADE,
	FOREIGN KEY (NumCompetences) REFERENCES COMPETENCES ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE COMPETENCES_DETAILS (
	NumMission VARCHAR(10),
	NumEntreprise VARCHAR(10),
	DateDebutMission DATE NOT NULL,
	NumCompetences VARCHAR(10),
	Niveau VARCHAR(20) CHECK (
		Niveau in ('Débutant', 'Intermédiaire', 'Avancé')
	),
	
	PRIMARY KEY (NumMission, NumEntreprise, DateDebutMission, NumCompetences),
	FOREIGN KEY (NumMission, NumEntreprise, DateDebutMission) REFERENCES DETAILS ON DELETE CASCADE ON UPDATE CASCADE,
	FOREIGN KEY (NumCompetences) REFERENCES COMPETENCES ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE FICHE_PAIE(
	NumFiche VARCHAR(10),
	NumInterimaire VARCHAR(10),
	Taux NUMERIC(8,2) NOT NULL Default 12.31,
	Montant NUMERIC(8,2) Default 0,
	Mois VARCHAR(2) NOT NULL CHECK (
		Mois in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12')
	),
	Annee NUMERIC(4) NOT NULL,
	DateEmission DATE,

	PRIMARY KEY (NumFiche),
	FOREIGN KEY (NumInterimaire) REFERENCES INTERIMAIRE ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE MISSION_FICHE_PAIE (
	NumFiche VARCHAR(10),
	NumMission VARCHAR(10),
	
	PRIMARY KEY (NumFiche, NumMission),
	FOREIGN KEY (NumFiche) REFERENCES FICHE_PAIE ON DELETE CASCADE ON UPDATE CASCADE,
	FOREIGN KEY (NumMission) REFERENCES MISSION ON DELETE CASCADE ON UPDATE CASCADE
);

-- III- Contrains supplementaires pour les tables

-- Date de fin du contrat égale ou postérieure au début
ALTER TABLE CONTRAT
ADD CONSTRAINT ck_contrat_dates
CHECK (DateFin >= DateDebut);

-- Durée d’une mission strictement positive
ALTER TABLE DETAILS
ADD CONSTRAINT ck_detail_duree
CHECK (Duree > 0);

-- La signature ne peut pas être postérieure au début du contrat.
ALTER TABLE CONTRAT
ADD CONSTRAINT ck_contrat_signature
CHECK (DateSignature <= DateDebut);

-- Date de naissance correct
ALTER TABLE INTERIMAIRE
ADD CONSTRAINT ck_interimaire_date_naissance
CHECK (DateNaissance <= CURRENT_DATE);

-- Date de fin de mission égale ou postérieure au début
ALTER TABLE CONTRAT
ADD CONSTRAINT ck_contrat_dates
CHECK (DateFin >= DateDebut);

-- Montant de la fiche de paie positif ou nul (en cas de mission non effectuée)
ALTER TABLE FICHE_PAIE
ADD CONSTRAINT ck_fiche_paie_montant_positif
CHECK (Montant >= 0);

-- Durée maximale d'une mission 1 mois, soit 720 heures
ALTER TABLE DETAILS
ADD CONSTRAINT ck_detail_mission_duree_max
CHECK (Duree <= 720);

-- Format et longueur du téléphone à respecter
-- Format international simplifié : + suivi de 8 à 15 chiffres
-- IA utilisée pour trouver la formule dans le check
ALTER TABLE INTERIMAIRE
ADD CONSTRAINT ck_interimaire_telephone
CHECK (Telephone ~ '^\+[1-9][0-9]{7,14}$');

-- Taux de la fiche de paie strictement positif.
ALTER TABLE FICHE_PAIE
ADD CONSTRAINT ck_fiche_paie_taux_positif
CHECK (Taux > 0);

