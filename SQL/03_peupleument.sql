-- ============================================================
-- Projet Bases de données 2 : agence d'intérim
-- Peuplement des tables 
-- ============================================================


-- 1. Intérimaires (INT006 n'a aucun contrat : cas limite pour les tests)
INSERT INTO INTERIMAIRE (NumInterimaire, Nom, Prenom, DateNaissance, Telephone, AnneesExp) VALUES
('INT001', 'Martin',  'Léa',   '1998-03-12', '+33123456789', 4),
('INT002', 'Dupont',  'Karim', '1995-07-25', '+33123456780', 8),
('INT003', 'Bernard', 'Sofia', '2001-11-02', '+33123456781', 1),
('INT004', 'Petit',   'Yanis', '1990-01-18', '+33123456782', 12),
('INT005', 'Moreau',  'Chloé', '1999-05-30', '+33123456783', 3),
('INT006', 'Garcia',  'Lucas', '2002-09-09', '+33123456784', 0);

-- 2. Entreprises utilisatrices
INSERT INTO ENTREPRISE_UTILISATRICE (NumEntreprise, Nom, Ville, Domaine) VALUES
('ENT001', 'Atlantic Logistique', 'Nantes',           'Transport et logistique'),
('ENT002', 'BatiLoire',           'Saint-Nazaire',    'BTP'),
('ENT003', 'Agro Vendée',         'La Roche-sur-Yon', 'Agroalimentaire'),
('ENT004', 'TechOuest',           'Rennes',           'Informatique');

-- 3. Compétences (niveaux autorisés par votre CHECK : Débutant, Intermédiaire, Avancé)
INSERT INTO COMPETENCES (NumCompetences, Intitule) VALUES
('COM001', 'CACES 3 (chariot élévateur)'),
('COM002', 'Maçonnerie'),
('COM003', 'Maçonnerie'),
('COM004', 'Manutention'),
('COM005', 'Développement web'),
('COM006', 'Support informatique'),
('COM007', 'Conditionnement agroalimentaire');

-- 4. Missions (statuts autorisés : A venir, En cours, Terminée)
INSERT INTO MISSION (NumMission, Intitule, Statut) VALUES
('MIS001', 'Préparateur de commandes',     'Terminée'),
('MIS002', 'Maçon coffreur',               'Terminée'),
('MIS003', 'Opérateur de conditionnement', 'En cours'),
('MIS004', 'Technicien support N1',        'En cours'),
('MIS005', 'Cariste',                      'A venir'),
('MIS006', 'Développeur web junior',       'A venir');

-- 5. Détails (Duree en heures). MIS003 est effectuée dans deux entreprises.
INSERT INTO DETAILS (NumMission, NumEntreprise, DateDebutMission, Duree, Lieu, Descriptions, Conditions) VALUES
('MIS001', 'ENT001', '2026-09-01', 140, 'Nantes',           'Préparation des commandes e-commerce', 'Horaires décalés'),
('MIS002', 'ENT002', '2026-09-15', 120, 'Saint-Nazaire',    'Coffrage et coulage de dalles',        'Port des EPI obligatoire'),
('MIS003', 'ENT003', '2026-11-02', 160, 'La Roche-sur-Yon', 'Conditionnement de produits frais',    'Travail en milieu froid'),
('MIS004', 'ENT004', '2026-11-16',  80, 'Rennes',           'Assistance aux utilisateurs',          'Télétravail partiel possible'),
('MIS005', 'ENT001', '2027-01-11', 100, 'Nantes',           'Chargement et déchargement de camions','CACES requis'),
('MIS006', 'ENT004', '2027-02-01', 150, 'Rennes',           'Développement de pages web',           'Télétravail partiel possible'),
('MIS003', 'ENT001', '2026-11-23',  40, 'Nantes',           'Conditionnement de fin d''année',      'Horaires décalés');

-- 6. Contrats (MIS003 a deux intérimaires ; INT002 et INT004 ont chacun deux contrats à des dates distinctes)
INSERT INTO CONTRAT (NumMission, NumInterimaire, DateDebut, DateFin, DateSignature) VALUES
('MIS001', 'INT001', '2026-09-01', '2026-09-30', '2026-08-25'),
('MIS002', 'INT002', '2026-09-15', '2026-10-14', '2026-09-08'),
('MIS003', 'INT003', '2026-11-02', '2026-12-18', '2026-10-27'),
('MIS003', 'INT005', '2026-11-02', '2026-12-18', '2026-10-28'),
('MIS004', 'INT004', '2026-11-16', '2026-12-11', '2026-11-10'),
('MIS005', 'INT002', '2027-01-11', '2027-01-29', '2026-12-02'),
('MIS006', 'INT004', '2027-02-01', '2027-02-26', '2026-12-05');

-- 7. Compétences des intérimaires
INSERT INTO COMPETENCES_INTERIMAIRE (NumInterimaire, NumCompetences, Niveau) VALUES
('INT001', 'COM004', 'Avancé'),
('INT002', 'COM003', 'Avancé'),
('INT002', 'COM001', 'Débutant'),
('INT003', 'COM007', 'Avancé'),
('INT004', 'COM006', 'Intermédiaire'),
('INT004', 'COM005', 'Intermédiaire'),
('INT005', 'COM007', 'Avancé');

-- 8. Compétences exigées par les détails
INSERT INTO COMPETENCES_DETAILS (NumMission, NumEntreprise, DateDebutMission, NumCompetences, Niveau) VALUES
('MIS001', 'ENT001', '2026-09-01', 'COM004', 'Avancé'),
('MIS002', 'ENT002', '2026-09-15', 'COM002', 'Débutant'),
('MIS003', 'ENT003', '2026-11-02', 'COM007', 'Avancé'),
('MIS004', 'ENT004', '2026-11-16', 'COM006', 'Intermédiaire'),
('MIS005', 'ENT001', '2027-01-11', 'COM001', 'Débutant'),
('MIS006', 'ENT004', '2027-02-01', 'COM005', 'Intermédiaire'),
('MIS003', 'ENT001', '2026-11-23', 'COM007', 'Avancé');

-- 9. Fiches de paie (Mois en texte à deux chiffres ; Montant laissé à sa valeur par défaut)
INSERT INTO FICHE_PAIE (NumFiche, NumInterimaire, Taux, Mois, Annee, DateEmission) VALUES
('FP001', 'INT001', 12.50, '09', 2026, '2026-10-02'),
('FP002', 'INT002', 15.00, '09', 2026, '2026-10-02'),
('FP003', 'INT003', 12.31, '11', 2026, '2026-12-02'),
('FP004', 'INT005', 12.31, '11', 2026, '2026-12-02');

-- 10. Missions couvertes par chaque fiche
INSERT INTO MISSION_FICHE_PAIE (NumFiche, NumMission) VALUES
('FP001', 'MIS001'),
('FP002', 'MIS002'),
('FP003', 'MIS003'),
('FP004', 'MIS003');

