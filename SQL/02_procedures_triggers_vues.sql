-- ============================================================
-- Projet Bases de données 2 : agence d'intérim
-- Procedures, Triggers et vues
-- ============================================================

-- I- Procédures
-- 1- Procédure qui permet d'afficher tous les intérimaire liés à une mission à une date donnée

CREATE OR REPLACE PROCEDURE Affiche_Interimaire(IN p_NumMission VARCHAR(10), IN p_date DATE)
LANGUAGE plpgsql AS $$
DECLARE
    v_record RECORD;
BEGIN


    FOR v_record IN
        SELECT NumInterimaire, Nom, Prenom
        FROM INTERIMAIRE
        WHERE NumInterimaire IN (
            SELECT NumInterimaire
            FROM CONTRAT
            WHERE NumMission IN (
                SELECT NumMission
                FROM DETAILS
                WHERE NumMission = p_NumMission AND DateDebutMission = p_date
            )
        )
    
    LOOP
        RAISE NOTICE 'Intérimaire : %, Nom : %, Prénom : %', v_record.NumInterimaire, v_record.Nom, v_record.Prenom;
    END LOOP;

END;
$$;


-- 2- Procédure qui permet d'affiche le montant mensuel de chaque intérimaire

CREATE OR REPLACE PROCEDURE Affiche_Montant(IN p_mois VARCHAR(2), IN p_annee NUMERIC(4))
LANGUAGE plpgsql AS $$
DECLARE
    v_record RECORD;
BEGIN
    FOR v_record IN
        SELECT F.NumInterimaire, Montant
        FROM FICHE_PAIE F
        JOIN CONTRAT C ON C.NumInterimaire = F.NumInterimaire
        JOIN DETAILS D ON D.NumMission = C.NumMission
        WHERE F.Mois = p_mois AND F.Annee = p_annee
    
    LOOP
        RAISE NOTICE 'Intérimaire : %, Montant : %', v_record.NumInterimaire, v_record.Montant;
    END LOOP;

END;
$$;

-- II- Triggers

-- 1- Triggers permettant de refuser un contrat à un intérimaire qui a déjà un contrat en cours

-- 1.1- Fonction 
CREATE OR REPLACE FUNCTION PasContrat()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (
        SELECT NumInterimaire, NumMission
        FROM CONTRAT
        WHERE NumInterimaire = NEW.NumInterimaire AND DateFin >= NEW.DateDebut
    ) THEN
        RAISE EXCEPTION 'Impossible de signer un nouveau contrat sans avoir fini le précédent';
    END IF;

    RETURN NEW;
END;

$$ LANGUAGE plpgsql;

-- 1.2- Trigger
CREATE OR REPLACE TRIGGER PasContrat
    BEFORE INSERT ON CONTRAT
    FOR EACH ROW
    EXECUTE FUNCTION PasContrat();


-- 2- Triggers permettant de caluler le montant d'un intérimaire à l'insertion dans la table FICHE_PAIE

-- 2.1 Fonction pour créer une date proprement
CREATE OR REPLACE FUNCTION creerDate(IN jour INT, IN mois INT, IN annee INT)
RETURNS DATE
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN MAKE_DATE(annee, mois, jour);
END;
$$;

-- 2.2 Fonction trigger
CREATE OR REPLACE FUNCTION calculMontant()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE 
    date_debut_mois DATE;
    date_fin_mois DATE;
BEGIN
    -- Calcul du 1er et du dernier jour réel du mois (gère février, 30 et 31)
    date_debut_mois := creerDate(1, NEW.Mois::INT, NEW.Annee::INT);
    date_fin_mois := (date_debut_mois + INTERVAL '1 month - 1 day')::DATE;

    -- Affectation directe sur la ligne en cours d'insertion
    NEW.DateEmission := date_fin_mois;

    SELECT COALESCE(SUM(D.Duree * NEW.Taux), 0)
    INTO NEW.Montant
    FROM DETAILS D
    JOIN CONTRAT C ON C.NumMission = D.NumMission
    WHERE C.NumInterimaire = NEW.NumInterimaire AND D.DateDebutMission BETWEEN date_debut_mois AND date_fin_mois;

    RETURN NEW;
END;
$$;

-- 2.3 Trigger
CREATE OR REPLACE TRIGGER tr_calculMontant
BEFORE INSERT OR UPDATE ON FICHE_PAIE
FOR EACH ROW
EXECUTE FUNCTION calculMontant();


--Vues

-- VIEW Nb_Mission permet de savoir le nbre de missions effectuées par chaque intérimaire.
CREATE OR REPLACE VIEW Nb_Mission AS
    SELECT I.NumInterimaire, COUNT(C.NumMission) AS Nbre_Mission
    FROM INTERIMAIRE I
    JOIN CONTRAT C ON C.NumInterimaire = I.NumInterimaire
    JOIN MISSION M ON M.NumMission = C.NumMission
    GROUP BY I.NumInterimaire;

-- VIEW MesContrat permet d’avoir accès aux contrats d’un intérimaire donné.
CREATE OR REPLACE VIEW MesContrat AS
    SELECT C.*
    FROM CONTRAT C
    JOIN INTERIMAIRE I ON I.NumInterimaire = C.NumInterimaire;

-- VIEW MesFichesPaie permet d’avoir accès à la fiche de paie d’un intérimaire donné.
CREATE OR REPLACE VIEW MesFichesPaie AS
    SELECT *
    FROM FICHE_PAIE F
    WHERE F.NumInterimaire = CURRENT_USER;

-- VIEW Les_Interimaires permet d’avoir accès à tous les intérimaires.
CREATE OR REPLACE VIEW Les_Interimaires AS
    SELECT NumInterimaire, Nom, Prenom
    FROM INTERIMAIRE;
    
--  VIEW Details_Mission permet de connaître les détails d’une mission (le lieu, la durée totale éffectuée,l’intérimaire concerné).
CREATE OR REPLACE VIEW Details_Mission AS 
    SELECT Lieu, C.NumInterimaire, SUM(Duree) AS Total_Duree
    FROM DETAILS D
    JOIN CONTRAT C ON C.NumMission = D.NumMission
    JOIN INTERIMAIRE I ON I.NumInterimaire = C.NumInterimaire
    GROUP BY Lieu, C.NumInterimaire;

-- VIEW Mes_Entreprises permet d’avoir accès aux entreprises utilisatrices dans lesquelles un intérimaire donné a été affecté.
CREATE OR REPLACE VIEW Mes_Entreprises AS
    SELECT E.*, C.NumInterimaire
    FROM ENTREPRISE_UTILISATRICE E
    JOIN DETAILS D ON D.NumEntreprise = E.NumEntreprise
    JOIN MesContrat C ON C.NumMission = D.NumMission;