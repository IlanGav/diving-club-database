

-- CREATION


-- Création de la table Perogatives
CREATE TABLE Perogatives
(codePerogative CHAR(4), profondeurMaxAutorisee NUMBER,
CONSTRAINT pk_codeP_Perogatives PRIMARY KEY (codePerogative),
CONSTRAINT nn_Perogatives CHECK (profondeurMaxAutorisee IS NOT NULL));

-- Création de la table Competences
CREATE TABLE Competences
(idCompetence CHAR(3), libelleCompetence VARCHAR(100), codePerogativeAutonomie CHAR(4), codePerogativeEncadrement CHAR(4),
CONSTRAINT pk_idC_Competences PRIMARY KEY (idCompetence),
CONSTRAINT nn_Competences CHECK (libelleCompetence IS NOT NULL),
CONSTRAINT fk_perogativeA_Competences FOREIGN KEY (codePerogativeAutonomie) REFERENCES Perogatives(codePerogative),
CONSTRAINT fk_perogativeE_Competences FOREIGN KEY (codePerogativeEncadrement) REFERENCES Perogatives(codePerogative));

-- Création de la table Niveaux
CREATE TABLE Niveaux
(codeNiveau CHAR(2), description VARCHAR(100), codePerogativeAutonomie CHAR(4), codePerogativeEncadrement CHAR(4),
CONSTRAINT pk_codeN_Niveaux PRIMARY KEY (codeNiveau),
CONSTRAINT nn_Niveaux CHECK (description IS NOT NULL AND codePerogativeAutonomie IS NOT NULL AND codePerogativeEncadrement IS NOT NULL),
CONSTRAINT fk_perogativeA_Niveaux FOREIGN KEY (codePerogativeAutonomie) REFERENCES Perogatives(codePerogative),
CONSTRAINT fk_perogativeE_Niveaux FOREIGN KEY (codePerogativeEncadrement) REFERENCES Perogatives(codePerogative));

-- Création de la table Membres
CREATE TABLE Membres
(numLicence CHAR(10), nomMembre VARCHAR(30), prenomMembre VARCHAR(30), dateNaissance DATE, adresse VARCHAR(50), email VARCHAR(50), groupeSanguin VARCHAR(3), statutLicence DATE, certificatMedical DATE, photo VARCHAR(100), dateObtentionNivActuel DATE, dateObtentionNivEncadrement DATE, dateDebutPreparation DATE, codeNiveauActuel CHAR(2), codeNiveauEncadrement CHAR(2), codeNiveauPreparation CHAR(2),
CONSTRAINT pk_numL_Membres PRIMARY KEY (numLicence),
CONSTRAINT nn_Membres CHECK (nomMembre IS NOT NULL AND prenomMembre IS NOT NULL AND dateNaissance IS NOT NULL AND adresse IS NOT NULL AND email IS NOT NULL AND groupeSanguin IS NOT NULL AND statutLicence IS NOT NULL AND certificatMedical IS NOT NULL),
CONSTRAINT fk_codeN_Membres FOREIGN KEY (codeNiveauActuel) REFERENCES Niveaux(codeNiveau),
CONSTRAINT fk_codeE_Membres FOREIGN KEY (codeNiveauEncadrement) REFERENCES Niveaux(codeNiveau),
CONSTRAINT fk_codeP_Membres FOREIGN KEY (codeNiveauPreparation) REFERENCES Niveaux(codeNiveau));

-- Création de la table Bateaux
CREATE TABLE Bateaux
(nomBateau VARCHAR(20), numLicencePilote CHAR(10), numLicenceSecuSurface CHAR(10), nbPlace NUMBER,
CONSTRAINT pk_nomB_Bateaux PRIMARY KEY (nomBateau),
CONSTRAINT nn_Bateaux CHECK (numLicencePilote IS NOT NULL AND numLicenceSecuSurface IS NOT NULL AND nbPlace IS NOT NULL),
CONSTRAINT fk_numLP_Bateaux FOREIGN KEY (numLicencePilote) REFERENCES Membres(numLicence),
CONSTRAINT fk_numLSS_Bateaux FOREIGN KEY (numLicenceSecuSurface) REFERENCES Membres(numLicence));

-- Création de la table SpotsPlongee
CREATE TABLE SpotsPlongee
(nomSpot VARCHAR(30), latitude VARCHAR(10), longitude VARCHAR(10), profondeurMaxSite NUMBER, descriptionSite VARCHAR(100), photoSpot VARCHAR(100), planSite VARCHAR(100),
CONSTRAINT pk_nomS_SpotsPlongee PRIMARY KEY (nomSpot),
CONSTRAINT nn_SpotsPlongee CHECK (latitude IS NOT NULL AND longitude IS NOT NULL AND profondeurMaxSite IS NOT NULL AND descriptionSite IS NOT NULL));

-- Création de la table Plongees
CREATE TABLE Plongees
(numSortie CHAR(6), dateSortie DATE, heureDebut CHAR(5), nomBateau VARCHAR(20), numLicenceDirecteur CHAR(10), nomLieu VARCHAR(30),
CONSTRAINT pk_numS_Plongees PRIMARY KEY (numSortie),
CONSTRAINT nn_Plongees CHECK (dateSortie IS NOT NULL AND numLicenceDirecteur IS NOT NULL AND nomLieu IS NOT NULL),
CONSTRAINT fk_numLD_Plongees FOREIGN KEY (numLicenceDirecteur) REFERENCES Membres(numLicence),
CONSTRAINT fk_nomB_Plongees FOREIGN KEY (nomBateau) REFERENCES Bateaux(nomBateau),
CONSTRAINT fk_nomL_Plongees FOREIGN KEY (nomLieu) REFERENCES SpotsPlongee(nomSpot));

-- Création de la table Suivre
CREATE TABLE Suivre
(numLicence CHAR(10), codeNiveau CHAR(2), idCompetence CHAR(3), numSortie CHAR(6), statutAcquisition VARCHAR(20),
CONSTRAINT pk_numL_codeN_idC_numS_Suivre PRIMARY KEY (numLicence, codeNiveau, idCompetence, numSortie),
CONSTRAINT nn_Suivre CHECK (statutAcquisition IS NOT NULL),
CONSTRAINT fk_numL_Suivre FOREIGN KEY (numLicence) REFERENCES Membres(numLicence),
CONSTRAINT fk_codeN_Suivre FOREIGN KEY (codeNiveau) REFERENCES Niveaux(codeNiveau),
CONSTRAINT fk_idC_Suivre FOREIGN KEY (idCompetence) REFERENCES Competences(idCompetence),
CONSTRAINT fk_numS_Suivre FOREIGN KEY (numSortie) REFERENCES Plongees(numSortie));

-- Création de la table Marques
CREATE TABLE Marques
(idMarque CHAR(3), nomMarque VARCHAR(30), nomModele VARCHAR(30), tailleModele VARCHAR(2),
CONSTRAINT pk_idM_Marques PRIMARY KEY (idMarque),
CONSTRAINT nn_Marques CHECK (nomMarque IS NOT NULL AND nomModele IS NOT NULL AND tailleModele IS NOT NULL));

-- Création de la table Materiels
CREATE TABLE Materiels
(idMateriel CHAR(3), type VARCHAR(20), derniereRevision DATE, idMarqueFabriquant CHAR(3),
CONSTRAINT pk_idM_Materiels PRIMARY KEY (idMateriel),
CONSTRAINT fk_idMF_Materiels FOREIGN KEY (idMarqueFabriquant) REFERENCES Marques(idMarque));

-- Création de la table Emprunter
CREATE TABLE Emprunter
(numLicence CHAR(10), idMateriel CHAR(3), dateEmprunt DATE, dateRendu DATE,
CONSTRAINT pk_numL_idM_dateE_Emprunter PRIMARY KEY (numLicence, idMateriel, dateEmprunt),
CONSTRAINT fk_numL_Emprunter FOREIGN KEY (numLicence) REFERENCES Membres(numLicence),
CONSTRAINT fk_idM_Emprunter FOREIGN KEY (idMateriel) REFERENCES Materiels(idMateriel));

-- Création de la table Tarifs
CREATE TABLE Tarifs
(idTarif CHAR(2), libelleTarif VARCHAR(75), montant NUMBER, categorie VARCHAR(30), conditionAgeMembre NUMBER,
CONSTRAINT pk_idT_Tarifs PRIMARY KEY (idTarif),
CONSTRAINT nn_Tarifs CHECK (libelleTarif IS NOT NULL AND montant IS NOT NULL AND categorie IS NOT NULL));

-- Création de la table Frais
CREATE TABLE Frais
(numLicence CHAR(10), idTarif CHAR(2),
CONSTRAINT pk_numL_idT_Frais PRIMARY KEY (numLicence,idTarif),
CONSTRAINT fk_numL_Frais FOREIGN KEY (numLicence) REFERENCES Membres(numLicence),
CONSTRAINT fk_idT_Frais FOREIGN KEY (idTarif) REFERENCES Tarifs(idTarif));

-- Création de la table Palanquees
CREATE TABLE Palanquees
(idPalanquee CHAR(6), profondeurPrevue NUMBER, dureePrevue VARCHAR(5), profondeurRealisee NUMBER, dureeRealisee VARCHAR(5), numSortieEffectuee CHAR(6), numLicenceGuide CHAR(10), heureMiseAEau CHAR(5),
CONSTRAINT pk_idP_Palanquees PRIMARY KEY (idPalanquee),
CONSTRAINT nn_Palanquees CHECK (profondeurPrevue IS NOT NULL AND dureePrevue IS NOT NULL AND profondeurRealisee IS NOT NULL AND numSortieEffectuee IS NOT NULL AND heureMiseAEau IS NOT NULL),
CONSTRAINT fk_numSE_Palanquees FOREIGN KEY (numSortieEffectuee) REFERENCES Plongees(numSortie),
CONSTRAINT fk_numLG_Palanquees FOREIGN KEY (numLicenceGuide) REFERENCES Membres(numLicence));

-- Création de la table Participer
CREATE TABLE Participer
(numLicence CHAR(10), idPalanquee CHAR(6), apt VARCHAR(4), gaz VARCHAR(5),
CONSTRAINT pk_numL_idP_Participer PRIMARY KEY (numLicence, idPalanquee),
CONSTRAINT nn_Participer CHECK (apt IS NOT NULL AND gaz IS NOT NULL),
CONSTRAINT fk_numL_Participer FOREIGN KEY (numLicence) REFERENCES Membres(numLicence),
CONSTRAINT fk_idP_Participer FOREIGN KEY (idPalanquee) REFERENCES Palanquees(idPalanquee));


-- INSERTION


-- Insertion des Pérogatives (2 pérogatives pour chaque niveaux)
INSERT INTO Perogatives (codePerogative, profondeurMaxAutorisee)
VALUES ('PE40', 40);
INSERT INTO Perogatives (codePerogative, profondeurMaxAutorisee)
VALUES ('PA20', 20);
INSERT INTO Perogatives (codePerogative, profondeurMaxAutorisee)
VALUES ('PE60', 60);
INSERT INTO Perogatives (codePerogative, profondeurMaxAutorisee)
VALUES ('PA60', 60);

-- Insertion des Niveaux (3 niveaux Plongeur + 2 niveaux Encadrant)
INSERT INTO Niveaux (codeNiveau, description, codePerogativeAutonomie, codePerogativeEncadrement)
VALUES ('N2', 'Niveau 2', 'PA20', 'PE40');
INSERT INTO Niveaux (codeNiveau, description, codePerogativeAutonomie, codePerogativeEncadrement)
VALUES ('N3', 'Niveau 3', 'PA60', 'PE60');
INSERT INTO Niveaux (codeNiveau, description, codePerogativeAutonomie, codePerogativeEncadrement)
VALUES ('N4', 'Niveau 4', 'PA60', 'PE60');
INSERT INTO Niveaux (codeNiveau, description, codePerogativeAutonomie, codePerogativeEncadrement)
VALUES ('E1', 'Encadrant 1', 'PA20', 'PE40');
INSERT INTO Niveaux (codeNiveau, description, codePerogativeAutonomie, codePerogativeEncadrement)
VALUES ('E3', 'Encadrant 3', 'PA60', 'PE60');

-- Insertion des Tarifs (Toutes les plongées / licences / cotisations du club)
INSERT INTO Tarifs (idTarif, libelleTarif, montant, categorie, conditionAgeMembre)
VALUES ('L1', 'Jeune Plongeur', 14, 'Licence', 12);
INSERT INTO Tarifs (idTarif, libelleTarif, montant, categorie, conditionAgeMembre)
VALUES ('L2', 'Plongeur', 30.50, 'Licence', 16);
INSERT INTO Tarifs (idTarif, libelleTarif, montant, categorie, conditionAgeMembre)
VALUES ('L3', 'Adultes', 48.50, 'Licence', 16);
INSERT INTO Tarifs (idTarif, libelleTarif, montant, categorie, conditionAgeMembre)
VALUES ('C1', 'Jeune Plongeur', 25, 'Cotisation', 12);
INSERT INTO Tarifs (idTarif, libelleTarif, montant, categorie, conditionAgeMembre)
VALUES ('C2', 'Plongeur', 30, 'Cotisation', 16);
INSERT INTO Tarifs (idTarif, libelleTarif, montant, categorie, conditionAgeMembre)
VALUES ('C3', 'Adultes', 50, 'Cotisation', 16);
INSERT INTO Tarifs (idTarif, libelleTarif, montant, categorie)
VALUES ('P1', 'Plongée unitaire à Sète (pour Forfait Formation / Illimité)', 0, 'Plongée');
INSERT INTO Tarifs (idTarif, libelleTarif, montant, categorie)
VALUES ('P2', 'Plongée unitaire à Sète (pour Adhérent)', 13, 'Plongée');
INSERT INTO Tarifs (idTarif, libelleTarif, montant, categorie)
VALUES ('P3', 'Plongée unitaire à l''extérieur (pour Adhérent)', 30, 'Plongée');

-- Insertion des Tarifs des Formations
INSERT INTO Tarifs (idTarif, libelleTarif, montant, categorie)
VALUES ('F1', 'Etoile de mer à plongeur d''or', 125, 'Formation');
INSERT INTO Tarifs (idTarif, libelleTarif, montant, categorie)
VALUES ('F2', 'Moins de 18 ans et Etudiants', 140, 'Formation');
INSERT INTO Tarifs (idTarif, libelleTarif, montant, categorie)
VALUES ('F3', 'Adulte du N1 au N4', 200, 'Formation');
INSERT INTO Tarifs (idTarif, libelleTarif, montant, categorie)
VALUES ('F4', 'Forfait illimité à Sète', 200, 'Formation');

-- Insertion des Spots de plongée (4 dont 2 proches de Sète)
INSERT INTO SpotsPlongee (nomSpot,  latitude, longitude, profondeurMaxSite, descriptionSite)
VALUES ('Le Cap de Jarre', '43.21', '5.43', '38', 'beau tombant peu de courant');
INSERT INTO SpotsPlongee (nomSpot,  latitude, longitude, profondeurMaxSite, descriptionSite)
VALUES ('L''Italien', '43°24.434', '4°12.050', '55', 'vestiges historiques, peu de courant');
INSERT INTO SpotsPlongee (nomSpot,  latitude, longitude, profondeurMaxSite, descriptionSite)
VALUES ('Grand Arche', '43°24.884', '3°47.891', '26', 'architecture spectaculaire, souvent du courant, proche de Sète');
INSERT INTO SpotsPlongee (nomSpot,  latitude, longitude, profondeurMaxSite, descriptionSite)
VALUES ('L''épave du Planier', '43°23.41', '3°43.53', '17', 'épave mythique, souvent du courant, proche de Sète');
INSERT INTO SpotsPlongee (nomSpot, latitude, longitude, profondeurMaxSite, descriptionSite)
VALUES ('La Grotte Fantôme', '43.10', '5.05', 40, 'Spot de test jamais visité');

-- Insertion des Membres (avec niveau Encadrant)
INSERT INTO MEMBRES (numLicence, nomMembre, prenomMembre, dateNaissance, adresse, email, groupeSanguin, statutLicence, certificatMedical, dateObtentionNivActuel, dateObtentionNivEncadrement, codeNiveauActuel, codeNiveauEncadrement)
VALUES ('L001000000', 'Cousteau', 'Jacques', '12-05-1980', '12 Rue de la Mer, Montpellier', 'j.cousteau@mail.com', 'A+', '31-01-2025', '01-09-2025', '15-06-2018', '20-06-2020', 'N4', 'E3');
INSERT INTO MEMBRES (numLicence, nomMembre, prenomMembre, dateNaissance, adresse, email, groupeSanguin, statutLicence, certificatMedical, dateObtentionNivActuel, dateObtentionNivEncadrement, codeNiveauActuel, codeNiveauEncadrement)
VALUES ('L002000000', 'Perrin', 'Anne', '22-03-1985', '5 Av du Port, Sète', 'a.perrin@mail.com', 'B-', '15-05-2025', '15-10-2025', '10-05-2021', '12-07-2022', 'N3', 'E1');
INSERT INTO MEMBRES (numLicence, nomMembre, prenomMembre, dateNaissance, adresse, email, groupeSanguin, statutLicence, certificatMedical, dateObtentionNivActuel, dateObtentionNivEncadrement, codeNiveauActuel, codeNiveauEncadrement)
VALUES ('L003000000', 'Grand', 'Marc', '30-11-1975', '1 bis Quai Nord, Marseille', 'm.grand@mail.com', 'O+', '19-02-2025', '20-08-2025', '18-04-2015', '25-06-2017', 'N4', 'E3');
INSERT INTO MEMBRES (numLicence, nomMembre, prenomMembre, dateNaissance, adresse, email, groupeSanguin, statutLicence, certificatMedical, dateObtentionNivActuel, dateObtentionNivEncadrement, codeNiveauActuel, codeNiveauEncadrement)
VALUES ('L011000000', 'Faure', 'Camille', '14-03-1984', '25 Rue des Coraux, Montpellier', 'c.faure@mail.com', 'A+', '15-02-2025', '10-01-2026', '20-06-2022', '15-07-2024', 'N4', 'E1');
INSERT INTO MEMBRES (numLicence, nomMembre, prenomMembre, dateNaissance, adresse, email, groupeSanguin, statutLicence, certificatMedical, dateObtentionNivActuel, dateObtentionNivEncadrement, codeNiveauActuel, codeNiveauEncadrement)
VALUES ('L012000000', 'Vidal', 'Julien', '02-11-1978', '8 Bd de la Marine, Sète', 'j.vidal@mail.com', 'O-', '22-04-2025', '15-03-2026', '12-05-2020', '01-06-2022', 'N4', 'E3');
INSERT INTO MEMBRES (numLicence, nomMembre, prenomMembre, dateNaissance, adresse, email, groupeSanguin, statutLicence, certificatMedical, dateObtentionNivActuel, dateObtentionNivEncadrement, codeNiveauActuel, codeNiveauEncadrement)
VALUES ('L013000000', 'Guerin', 'Alice', '30-08-1990', '14 Av du Large, Palavas-les-Flots', 'a.guerin@mail.com', 'B+', '10-01-2025', '05-12-2025', '18-09-2021', '20-10-2023', 'N4', 'E1');
INSERT INTO MEMBRES (numLicence, nomMembre, prenomMembre, dateNaissance, adresse, email, groupeSanguin, statutLicence, certificatMedical, dateObtentionNivActuel, dateObtentionNivEncadrement, codeNiveauActuel, codeNiveauEncadrement)
VALUES ('L014000000', 'Brunet', 'Patrice', '12-06-1972', '3 Quai des Voiliers, Frontignan', 'p.brunet@mail.com', 'AB+', '05-03-2025', '20-02-2026', '10-04-2019', '25-05-2021', 'N4', 'E3');

-- Insertion des Membres (avec niveau en Préparation)
INSERT INTO MEMBRES (numLicence, nomMembre, prenomMembre, dateNaissance, adresse, email, groupeSanguin, statutLicence, certificatMedical, dateObtentionNivActuel, dateDebutPreparation, codeNiveauActuel, codeNiveauPreparation)
VALUES ('L004000000', 'Martin', 'Lucas', '08-07-2015', '22 Rue des Algues, Sète', 'l.martin@mail.com', 'AB+', '26-03-2025', '12-09-2025', '10-06-2024', '01-10-2025', 'N2', 'N3');
INSERT INTO MEMBRES (numLicence, nomMembre, prenomMembre, dateNaissance, adresse, email, groupeSanguin, statutLicence, certificatMedical, dateObtentionNivActuel, dateDebutPreparation, codeNiveauActuel, codeNiveauPreparation)
VALUES ('L005000000', 'Bernard', 'Julie', '15-01-2000', '8 Impasse du Corail, Montpellier', 'j.bernard@mail.com', 'A-', '04-09-2025', '05-11-2025', '20-05-2023', '15-09-2025', 'N3', 'N4');
INSERT INTO MEMBRES (numLicence, nomMembre, prenomMembre, dateNaissance, adresse, email, groupeSanguin, statutLicence, certificatMedical, dateObtentionNivActuel, dateDebutPreparation, codeNiveauActuel, codeNiveauPreparation)
VALUES ('L006000000', 'Dubois', 'Thomas', '04-12-1992', '45 Bd de l''Océan, La Grande Motte', 't.dubois@mail.com', 'O-', '30-11-2025', '25-08-2025', '14-07-2022', '01-11-2025', 'N4', 'E1');

-- Insertion des Membres (Ni encadrant ni en formation)
INSERT INTO MEMBRES (numLicence, nomMembre, prenomMembre, dateNaissance, adresse, email, groupeSanguin, statutLicence, certificatMedical, dateObtentionNivActuel, codeNiveauActuel)
VALUES ('L007000000', 'Moreau', 'Sophie', '19-09-1988', '3 Rue du Phare, Sêète', 's.moreau@mail.com', 'A+', '31-10-2025', '10-10-2025', '22-06-2024', 'N3');
INSERT INTO MEMBRES (numLicence, nomMembre, prenomMembre, dateNaissance, adresse, email, groupeSanguin, statutLicence, certificatMedical, dateObtentionNivActuel, codeNiveauActuel)
VALUES ('L008000000', 'Petit', 'Hugo', '28-02-2008', '14 Av des Plages, Montpellier', 'h.petit@mail.com', 'B+', '08-07-2025', '30-09-2025', '15-05-2024', 'N2');
INSERT INTO MEMBRES (numLicence, nomMembre, prenomMembre, dateNaissance, adresse, email, groupeSanguin, statutLicence, certificatMedical, dateObtentionNivActuel, codeNiveauActuel)
VALUES ('L009000000', 'Roux', 'Emma', '05-06-2011', '9 Rue de l''Ancre, Sète', 'e.roux@mail.com', 'O+', '21-01-2025', '12-08-2025', '20-07-2023', 'N3');
INSERT INTO MEMBRES (numLicence, nomMembre, prenomMembre, dateNaissance, adresse, email, groupeSanguin, statutLicence, certificatMedical, dateObtentionNivActuel, codeNiveauActuel)
VALUES ('L010000000', 'Leroy', 'Antoine', '14-10-2012', '67 Rue du Large, Marseille', 'a.leroy@mail.com', 'AB-', '13-04-2025', '12-11-2025', '18-06-2022', 'N4');

-- Insertion d'un membre venant de s'inscrire (n'ayant donc pas de niveau)
INSERT INTO MEMBRES (numLicence, nomMembre, prenomMembre, dateNaissance, adresse, email, groupeSanguin, statutLicence, certificatMedical)
VALUES ('L015000000', 'Poljack', 'Pierre', '20-12-1994', '98 Place Georges Frêche, Montpellier', 'p.poljack@mail.com', 'O+', '05-01-2026', '12-11-2025');

-- Insertion des bâteaux
INSERT INTO Bateaux(nomBateau, numLicencePilote, numLicenceSecuSurface, nbPlace)
VALUES ('Kuno', 'L012000000', 'L014000000', 12);
INSERT INTO Bateaux(nomBateau, numLicencePilote, numLicenceSecuSurface, nbPlace)
VALUES ('Titanic', 'L011000000', 'L013000000', 9);

-- Insertion des Plongées
INSERT INTO PLONGEES (numSortie, dateSortie, heureDebut, nomBateau, numLicenceDirecteur, nomLieu)
VALUES ('PL0001', TO_DATE('18-08-2025','DD-MM-YYYY'), '17:30', 'Kuno', 'L003000000', 'Grand Arche');
INSERT INTO PLONGEES (numSortie, dateSortie, heureDebut, nomBateau, numLicenceDirecteur, nomLieu)
VALUES ('PL0002', TO_DATE('27-10-2025','DD-MM-YYYY'), '15:10', 'Titanic', 'L012000000', 'L''Italien');
INSERT INTO PLONGEES (numSortie, dateSortie, heureDebut, nomBateau, numLicenceDirecteur, nomLieu)
VALUES ('PL0003', TO_DATE('30-11-2025','DD-MM-YYYY'), '16:00', 'Titanic', 'L014000000', 'Le Cap de Jarre');
INSERT INTO PLONGEES (numSortie, dateSortie, heureDebut, nomBateau, numLicenceDirecteur, nomLieu)
VALUES ('PL0004', TO_DATE('05-01-2026','DD-MM-YYYY'), '13:45', 'Kuno', 'L002000000', 'L''épave du Planier');

-- Insertion des Palanquées (4 par plongée avec chacun des types pour chacune des plongées)
INSERT INTO Palanquees (idPalanquee, profondeurPrevue, dureePrevue, profondeurRealisee, dureeRealisee, numSortieEffectuee, numLicenceGuide, heureMiseAEau)
VALUES ('PA0001', 25, '40', 25, '38', 'PL0001', NULL, '17:35');
INSERT INTO Palanquees (idPalanquee, profondeurPrevue, dureePrevue, profondeurRealisee, dureeRealisee, numSortieEffectuee, numLicenceGuide, heureMiseAEau)
VALUES ('PA0002', 25, '35', 24, '34', 'PL0001', 'L003000000', '17:45');
INSERT INTO Palanquees (idPalanquee, profondeurPrevue, dureePrevue, profondeurRealisee, dureeRealisee, numSortieEffectuee, numLicenceGuide, heureMiseAEau)
VALUES ('PA0003', 6, '45', 5, '44', 'PL0001', 'L002000000', '17:55');
INSERT INTO Palanquees (idPalanquee, profondeurPrevue, dureePrevue, profondeurRealisee, dureeRealisee, numSortieEffectuee, numLicenceGuide, heureMiseAEau)
VALUES ('PA0013', 6, '40', 5, '35', 'PL0001', 'L001000000', '18:05');
INSERT INTO Palanquees (idPalanquee, profondeurPrevue, dureePrevue, profondeurRealisee, dureeRealisee, numSortieEffectuee, numLicenceGuide, heureMiseAEau)
VALUES ('PA0004', 40, '30', 38, '29', 'PL0002', NULL, '15:15');
INSERT INTO Palanquees (idPalanquee, profondeurPrevue, dureePrevue, profondeurRealisee, dureeRealisee, numSortieEffectuee, numLicenceGuide, heureMiseAEau)
VALUES ('PA0005', 30, '35', 27, '33', 'PL0002', 'L012000000', '15:25');
INSERT INTO Palanquees (idPalanquee, profondeurPrevue, dureePrevue, profondeurRealisee, dureeRealisee, numSortieEffectuee, numLicenceGuide, heureMiseAEau)
VALUES ('PA0006', 20, '40', 18, '38', 'PL0002', 'L011000000', '15:35');
INSERT INTO Palanquees (idPalanquee, profondeurPrevue, dureePrevue, profondeurRealisee, dureeRealisee, numSortieEffectuee, numLicenceGuide, heureMiseAEau)
VALUES ('PA0014', 20, '40', 19, '38', 'PL0002', NULL, '15:45');
INSERT INTO Palanquees (idPalanquee, profondeurPrevue, dureePrevue, profondeurRealisee, dureeRealisee, numSortieEffectuee, numLicenceGuide,heureMiseAEau)
VALUES ('PA0007', 35, '40', 36, '38', 'PL0003', NULL, '16:05');
INSERT INTO Palanquees (idPalanquee, profondeurPrevue, dureePrevue, profondeurRealisee, dureeRealisee, numSortieEffectuee, numLicenceGuide, heureMiseAEau)
VALUES ('PA0008', 25, '30', 23, '28', 'PL0003', 'L014000000', '16:15');
INSERT INTO Palanquees (idPalanquee, profondeurPrevue, dureePrevue, profondeurRealisee, dureeRealisee, numSortieEffectuee, numLicenceGuide, heureMiseAEau)
VALUES ('PA0009', 15, '45', 14, '43', 'PL0003', 'L013000000', '16:25');
INSERT INTO Palanquees (idPalanquee, profondeurPrevue, dureePrevue, profondeurRealisee, dureeRealisee, numSortieEffectuee, numLicenceGuide, heureMiseAEau)
VALUES ('PA0015', 30, '35', 29, '32', 'PL0003', 'L012000000', '16:35');
INSERT INTO Palanquees (idPalanquee, profondeurPrevue, dureePrevue, profondeurRealisee, dureeRealisee, numSortieEffectuee, numLicenceGuide, heureMiseAEau)
VALUES ('PA0010', 15, '40', 16, '38', 'PL0004', NULL, '13:50');
INSERT INTO Palanquees (idPalanquee, profondeurPrevue, dureePrevue, profondeurRealisee, dureeRealisee, numSortieEffectuee, numLicenceGuide, heureMiseAEau)
VALUES ('PA0011', 12, '45', 11, '43', 'PL0004', 'L003000000', '14:00');
INSERT INTO Palanquees (idPalanquee, profondeurPrevue, dureePrevue, profondeurRealisee, dureeRealisee, numSortieEffectuee, numLicenceGuide, heureMiseAEau)
VALUES ('PA0012', 6, '30', 5, '29', 'PL0004', 'L002000000', '14:10');
INSERT INTO Palanquees (idPalanquee, profondeurPrevue, dureePrevue, profondeurRealisee, dureeRealisee, numSortieEffectuee, numLicenceGuide, heureMiseAEau)
VALUES ('PA0016', 12, '30', 10, '25', 'PL0004', 'L011000000', '14:20');

--Insertion d'une palanquée où il y aura qu'un plongeur (pour requête)
INSERT INTO Palanquees (idPalanquee, profondeurPrevue, dureePrevue, profondeurRealisee, dureeRealisee, numSortieEffectuee, numLicenceGuide, heureMiseAEau)
VALUES ('PASOLO', 20, '30', 15, '25', 'PL0001', NULL, '09:00');

-- Insertion des Participants aux palanquées
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L004000000', 'PA0001', 'PA20', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L007000000', 'PA0001', 'PA20', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L003000000', 'PA0002', 'PA60', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L008000000', 'PA0002', 'PE40', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L010000000', 'PA0002', 'PE40', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L002000000', 'PA0003', 'PA60', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L005000000', 'PA0003', 'PE60', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L009000000', 'PA0003', 'PE40', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L001000000', 'PA0013', 'PA60', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L011000000', 'PA0013', 'PE40', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L006000000', 'PA0004', 'PA60', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L009000000', 'PA0004', 'PA60', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L012000000', 'PA0005', 'PA60', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L007000000', 'PA0005', 'PE40', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L008000000', 'PA0005', 'PE40', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L011000000', 'PA0006', 'PA60', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L004000000', 'PA0006', 'PE40', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L005000000', 'PA0006', 'PE60', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L014000000', 'PA0014', 'PA60', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L013000000', 'PA0014', 'PA60', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L005000000', 'PA0007', 'PA60', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L006000000', 'PA0007', 'PA60', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L014000000', 'PA0008', 'PA60', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L010000000', 'PA0008', 'PE40', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L013000000', 'PA0009', 'PA60', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L008000000', 'PA0009', 'PE40', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L004000000', 'PA0009', 'PE40', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L012000000', 'PA0015', 'PA60', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L007000000', 'PA0015', 'PE40', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L011000000', 'PA0015', 'PE40', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L004000000', 'PA0010', 'PA20', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L007000000', 'PA0010', 'PA20', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L003000000', 'PA0011', 'PA60', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L008000000', 'PA0011', 'PE40', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L009000000', 'PA0011', 'PE40', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L002000000', 'PA0012', 'PA60', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L010000000', 'PA0012', 'PE40', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L006000000', 'PA0012', 'PE40', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L011000000', 'PA0016', 'PA60', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L005000000', 'PA0016', 'PE60', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L013000000', 'PA0016', 'PE40', 'AIR');
INSERT INTO Participer (numLicence, idPalanquee, apt, gaz)
VALUES ('L007000000', 'PASOLO', 'PA20', 'AIR');

-- Insertion des compétences pour les plongeurs en formation
INSERT INTO Competences (idCompetence, libelleCompetence, codePerogativeAutonomie, codePerogativeEncadrement)
VALUES ('C01', 'Saut droit, bascule arrière et remontée échelle', 'PA20', 'PE40');
INSERT INTO Competences (idCompetence, libelleCompetence, codePerogativeAutonomie, codePerogativeEncadrement)
VALUES ('C02', 'Stabilisation / Aisance aquatique', 'PA60', 'PE60');
INSERT INTO Competences (idCompetence, libelleCompetence, codePerogativeAutonomie, codePerogativeEncadrement)
VALUES ('C03', 'Connaissance de tous les signes et codes', 'PA60', 'PE60');
INSERT INTO Competences (idCompetence, libelleCompetence, codePerogativeAutonomie, codePerogativeEncadrement)
VALUES ('C04', 'Intervention en relais jusqu''à l''intervention du GP', 'PA60', 'PE60');
INSERT INTO Competences (idCompetence, libelleCompetence, codePerogativeAutonomie, codePerogativeEncadrement)
VALUES ('C05', 'Mise en oeuvre de son propre matériel', 'PA60', 'PE60');
INSERT INTO Competences (idCompetence, libelleCompetence, codePerogativeAutonomie, codePerogativeEncadrement)
VALUES ('C06', 'Sécurité de la palanquée', 'PA20', 'PE40');

-- Insertion des suivis d'acquisition des compétences pour les plongueurs en palanquée d'enseignement
INSERT INTO Suivre (numLicence, codeNiveau, idCompetence, numSortie, statutAcquisition)
VALUES ('L008000000', 'N2', 'C01', 'PL0001', 'Acquis');
INSERT INTO Suivre (numLicence, codeNiveau, idCompetence, numSortie, statutAcquisition)
VALUES('L009000000', 'N3', 'C05', 'PL0001', 'En cours');
INSERT INTO Suivre (numLicence, codeNiveau, idCompetence, numSortie, statutAcquisition)
VALUES('L004000000', 'N3', 'C06', 'PL0002', 'Acquis');
INSERT INTO Suivre (numLicence, codeNiveau, idCompetence, numSortie, statutAcquisition)
VALUES('L005000000', 'N4', 'C02', 'PL0002', 'En cours');
INSERT INTO Suivre (numLicence, codeNiveau, idCompetence, numSortie, statutAcquisition)
VALUES('L010000000', 'N4', 'C03', 'PL0003', 'Acquis');
INSERT INTO Suivre (numLicence, codeNiveau, idCompetence, numSortie, statutAcquisition)
VALUES('L005000000', 'N4', 'C02', 'PL0004', 'Acquis');

-- Insertion des Marques
INSERT INTO Marques (idMarque, nomMarque, nomModele, tailleModele) 
VALUES ('M01', 'Aqualung', 'Wave', 'M');
INSERT INTO Marques (idMarque, nomMarque, nomModele, tailleModele) 
VALUES ('M02', 'Cressi', 'Gara', '42');
INSERT INTO Marques (idMarque, nomMarque, nomModele, tailleModele) 
VALUES ('M03', 'Mares', 'Rover', 'S');

-- Insertion des Matériels
INSERT INTO Materiels (idMateriel, type, derniereRevision, idMarqueFabriquant) 
VALUES ('G01', 'Gilet Stabilisateur', TO_DATE('01-01-2025','DD-MM-YYYY'), 'M01');
INSERT INTO Materiels (idMateriel, type, derniereRevision, idMarqueFabriquant) 
VALUES ('P01', 'Palmes', TO_DATE('15-02-2025','DD-MM-YYYY'), 'M02');
INSERT INTO Materiels (idMateriel, type, derniereRevision, idMarqueFabriquant) 
VALUES ('D01', 'Detendeur', TO_DATE('10-03-2025','DD-MM-YYYY'), 'M03');
INSERT INTO Materiels (idMateriel, type, derniereRevision, idMarqueFabriquant) 
VALUES ('G02', 'Gilet Stabilisateur', TO_DATE('20-01-2025','DD-MM-YYYY'), 'M03');

-- Insertion des Emprunts
INSERT INTO Emprunter (numLicence, idMateriel, dateEmprunt, dateRendu) 
VALUES ('L010000000', 'G01', TO_DATE('05-08-2025','DD-MM-YYYY'), NULL);
INSERT INTO Emprunter (numLicence, idMateriel, dateEmprunt, dateRendu) 
VALUES ('L004000000', 'P01', TO_DATE('10-09-2025','DD-MM-YYYY'), NULL);

-- Incohérence volontaire pour les requêtes
INSERT INTO Emprunter (numLicence, idMateriel, dateEmprunt, dateRendu) 
VALUES ('L005000000', 'D01', TO_DATE('15-09-2025','DD-MM-YYYY'), NULL);
INSERT INTO Emprunter (numLicence, idMateriel, dateEmprunt, dateRendu) 
VALUES ('L006000000', 'D01', TO_DATE('15-09-2025','DD-MM-YYYY'), NULL);

-- Insertion des Frais
INSERT INTO Frais (numLicence, idTarif) VALUES ('L001000000', 'L3');
INSERT INTO Frais (numLicence, idTarif) VALUES ('L001000000', 'C3');
INSERT INTO Frais (numLicence, idTarif) VALUES ('L002000000', 'L3');
INSERT INTO Frais (numLicence, idTarif) VALUES ('L002000000', 'C3');
INSERT INTO Frais (numLicence, idTarif) VALUES ('L003000000', 'L3');
INSERT INTO Frais (numLicence, idTarif) VALUES ('L005000000', 'L3');
INSERT INTO Frais (numLicence, idTarif) VALUES ('L006000000', 'L3');
INSERT INTO Frais (numLicence, idTarif) VALUES ('L007000000', 'L3');
INSERT INTO Frais (numLicence, idTarif) VALUES ('L008000000', 'L3');
INSERT INTO Frais (numLicence, idTarif) VALUES ('L009000000', 'L2');
INSERT INTO Frais (numLicence, idTarif) VALUES ('L009000000', 'C2');
INSERT INTO Frais (numLicence, idTarif) VALUES ('L010000000', 'L2');
INSERT INTO Frais (numLicence, idTarif) VALUES ('L011000000', 'L3');
INSERT INTO Frais (numLicence, idTarif) VALUES ('L012000000', 'L3');
INSERT INTO Frais (numLicence, idTarif) VALUES ('L013000000', 'L3');
INSERT INTO Frais (numLicence, idTarif) VALUES ('L014000000', 'L3');
INSERT INTO Frais (numLicence, idTarif) VALUES ('L004000000', 'L3');
INSERT INTO Frais (numLicence, idTarif) VALUES ('L010000000', 'L1');


-- REQUETES

-- Spots sur lesquels aucune plongée n’a été organisée.
SELECT  * FROM SpotsPlongee
WHERE  nomSpot NOT IN  (SELECT  DISTINCT nomLieu FROM Plongees);

-- Plongeur qui auraient obtenu un niveau alors qu’il existe au moins une compétence de ce niveau pour laquelle ils sont noté “En cours (d'acquisition)” 
SELECT m.nomMembre, m.prenomMembre, m.numLicence FROM Membres m
JOIN  Suivre s on m.numLicence = s.numLicence 
AND  m.codeNiveauActuel = s.codeNiveau
WHERE  s.statutAcquisition = 'En cours';

-- Plongeurs qui n‘ont pas de niveau actuel, ni de niveau en préparation 
SELECT  nomMembre, prenomMembre, numLicence FROM Membres
WHERE  codeNiveauActuel IS NULL AND codeNiveauPreparation IS NULL;

-- Plongeurs qui ont une cotisation/licence qui ne correspond pas à leur tranche d’âge.
SELECT m.nomMembre, m.prenomMembre, m.numLicence
FROM Membres m
JOIN Frais f ON m.numLicence = f.numLicence
JOIN Tarifs t ON f.idTarif = t.idTarif
WHERE (t.idTarif IN ('L1', 'C1') AND m.dateNaissance <= '01/01/10')
   OR (t.idTarif IN ('L3', 'C3') AND m.dateNaissance > '01/01/10');

-- Plongeurs qui plongent uniquement à Sète. 
SELECT m.nomMembre, m.prenomMembre, m.numLicence FROM Membres m
JOIN Participer p ON m.numLicence = p.numLicence
JOIN Palanquees q ON p.idPalanquee = q.idPalanquee
JOIN Plongees g ON q.numSortieEffectuee = g.numSortie
JOIN SpotsPlongee s ON s.nomSpot = g.nomLieu 

MINUS

SELECT m.nomMembre, m.prenomMembre, m.numLicence FROM Membres m
JOIN Participer p ON m.numLicence = p.numLicence
JOIN Palanquees q ON p.idPalanquee = q.idPalanquee
JOIN Plongees g ON q.numSortieEffectuee = g.numSortie
JOIN SpotsPlongee s ON s.nomSpot = g.nomLieu 
WHERE s.descriptionSite NOT LIKE '%Sète';

-- Pour la sortie du 18 Aout 2025, donner la liste du matériel à préparer (en se basant sur les emprunts de matériel par les membres).
SELECT DISTINCT mt.idMateriel, mt.type, ma.nomMarque, ma.nomModele, m.nomMembre, m.prenomMembre FROM Plongees pl

JOIN Palanquees pa ON pl.numSortie = pa.numSortieEffectuee
JOIN Participer pt ON pa.idPalanquee = pt.idPalanquee
JOIN Membres m    ON pt.numLicence = m.numLicence
JOIN Emprunter e  ON m.numLicence = e.numLicence
JOIN Materiels mt ON e.idMateriel = mt.idMateriel
JOIN Marques ma   ON mt.idMarqueFabriquant = ma.idMarque
WHERE pl.dateSortie = '18/08/2025'
AND e.dateRendu IS NULL;

-- Plongeurs qui n’ont pas respecté les paramètres (profondeur ou durée) prévue pour leur palanquée ?
SELECT DISTINCT  m.nomMembre, m.prenomMembre, m.numLicence FROM membres m
JOIN  participer p  on m.numLicence=p.numlicence 
JOIN  palanquees q on q.idPalanquee=p.idpalanquee
WHERE  q.profondeurRealisee>q.profondeurPrevue
OR q.dureeRealisee>q.dureePrevue;

-- Pour chaque plongeur, indiquer le nombre de matériels qu'il possède actuellement (qu'il n'a pas encore rendu). Tous les membres du club doivent apparaître,  même ceux qui n'ont rien emprunté.
SELECT m.nomMembre, m.prenomMembre,  m.numLicence, COUNT(e.idMateriel) AS nbEmpruntsActuels FROM Membres m
LEFT JOIN Emprunter e ON m.numLicence = e.numLicence AND e.dateRendu IS NULL
GROUP BY m.nomMembre, m.prenomMembre, m.numLicence;

-- Le spot où il y a eu une sortie en 2025 qui possède la plus grande profondeur maximale
SELECT s.nomSpot, s.profondeurMaxSite
FROM SpotsPlongee s
JOIN Plongees p ON s.nomSpot = p.nomLieu
WHERE p.dateSortie >= '01/01/25' 
  AND p.dateSortie <= '31/12/25'
  AND s.profondeurMaxSite = (
      SELECT MAX(s2.profondeurMaxSite)
      FROM SpotsPlongee s2
      JOIN Plongees p2 ON s2.nomSpot = p2.nomLieu
      WHERE p2.dateSortie >= '01/01/25' 
        AND p2.dateSortie <= '31/12/25'
  );

-- La date de la dernière sortie de chacun des bateaux
SELECT nomBateau, MAX(dateSortie) AS dateDerniereSortie
FROM Plongees
GROUP BY nomBateau;

-- Liste du matériel qui dans la BD serait emprunté à un moment donné par plusieurs personnes à la fois ? ( pour vérifier qu'il n'y a pas d'incohérence dans les données)
SELECT e1.idMateriel, e1.numLicence AS membre1, e2.numLicence AS membre2, e1.dateEmprunt
FROM Emprunter e1
JOIN Emprunter e2 ON e1.idMateriel = e2.idMateriel AND e1.numLicence < e2.numLicence
WHERE (e1.dateRendu IS NULL OR e1.dateRendu > e2.dateEmprunt)
  AND (e2.dateRendu IS NULL OR e2.dateRendu > e1.dateEmprunt);

-- Les membres qui ont fait une seule et unique sortie en octobre 2025 
SELECT m.nomMembre, m.prenomMembre, m.numLicence
FROM Membres m
WHERE (
    SELECT COUNT(DISTINCT pl.numSortie)
    FROM Participer p, Palanquees pa, Plongees pl
    WHERE p.numLicence = m.numLicence
      AND p.idPalanquee = pa.idPalanquee
      AND pa.numSortieEffectuee = pl.numSortie
      AND pl.dateSortie >= '01-10-2025'
      AND pl.dateSortie <= '31-10-2025'
) = 1;

-- Pour chaque plongeur et nombre de fois qu’il pas respecté les paramètres (profondeur ou durée) prévue pour leur palanquée, triés par ordre décroissant de ce nombre. 
SELECT m.nomMembre, m.prenomMembre, COUNT(*) AS nbInfractions
FROM Membres m
JOIN Participer p ON m.numLicence = p.numLicence
JOIN Palanquees q ON p.idPalanquee = q.idPalanquee
WHERE q.profondeurRealisee > q.profondeurPrevue OR q.dureeRealisee > q.dureePrevue
GROUP BY m.nomMembre, m.prenomMembre, m.numLicence
ORDER BY nbInfractions DESC;

-- Pour chaque plongeur en formation, afficher son nombre de plongées à Sète, et son nombre de plongées hors de Sète ? 
SELECT m.nomMembre, m.prenomMembre,
       (SELECT COUNT(*) 
        FROM Participer p, Palanquees pa, Plongees pl, SpotsPlongee s 
        WHERE p.numLicence = m.numLicence 
          AND p.idPalanquee = pa.idPalanquee 
          AND pa.numSortieEffectuee = pl.numSortie 
          AND pl.nomLieu = s.nomSpot 
          AND (s.descriptionSite LIKE '%Sète' OR s.descriptionSite LIKE '%Sête')
       ) AS Nb_Plongees_Sete,
       (SELECT COUNT(*) 
        FROM Participer p, Palanquees pa, Plongees pl, SpotsPlongee s 
        WHERE p.numLicence = m.numLicence 
          AND p.idPalanquee = pa.idPalanquee 
          AND pa.numSortieEffectuee = pl.numSortie 
          AND pl.nomLieu = s.nomSpot 
          AND s.descriptionSite NOT LIKE '%Sète' 
          AND s.descriptionSite NOT LIKE '%Sête'
       ) AS Nb_Plongees_Hors_Sete
FROM Membres m
WHERE m.codeNiveauPreparation IS NOT NULL;

-- Sorties pour lesquelles le nombre de plongeurs dépasse le nombre de places du bateau utilisé. Attention, le pilote, et le DP ne doivent pas être comptés en double s’ils plongent aussi dans une des palanquées. 
SELECT g.numSortie, b.nomBateau, b.nbPlace, COUNT(DISTINCT p.numLicence) AS nbPlongeurs
FROM Plongees g
JOIN Bateaux b ON g.nomBateau = b.nomBateau
JOIN Palanquees q ON g.numSortie = q.numSortieEffectuee
JOIN Participer p ON q.idPalanquee = p.idPalanquee
GROUP BY g.numSortie, b.nomBateau, b.nbPlace
HAVING COUNT(DISTINCT p.numLicence) > b.nbPlace;

-- Palanquées pour lesquelles la composition ne respecte pas le code du sport (ici plongeur seul). 
SELECT pa.idPalanquee, 
       pa.numSortieEffectuee,
       (SELECT COUNT(*) FROM Participer pt WHERE pt.idPalanquee = pa.idPalanquee) as nb_plongeurs
FROM Palanquees pa
WHERE (SELECT COUNT(*) FROM Participer pt WHERE pt.idPalanquee = pa.idPalanquee) = 1;

-- Palanquées pour lesquelles la profondeur max prévue dépasse celle fixée par les règles du code du sport.  
SELECT q.idPalanquee, q.profondeurPrevue
FROM Palanquees q
WHERE q.profondeurPrevue > (
    SELECT MAX(pr.profondeurMaxAutorisee)
    FROM Participer pt
    JOIN Perogatives pr ON pt.apt = pr.codePerogative
    WHERE pt.idPalanquee = q.idPalanquee
);

-- Plongeurs qui ont réalisé plus de 3 sorties en octobre 2025.
SELECT m.nomMembre, m.prenomMembre
FROM Membres m
WHERE (
    SELECT COUNT(*)
    FROM Participer p
    JOIN Palanquees q ON p.idPalanquee = q.idPalanquee
    JOIN Plongees g ON q.numSortieEffectuee = g.numSortie
    WHERE p.numLicence = m.numLicence
      AND g.dateSortie >= '01/10/25'
      AND g.dateSortie <= '31/10/25'
) > 3;

-- Plongeur qui a réalisé le plus de sorties. 
SELECT * FROM (
    SELECT m.nomMembre, m.prenomMembre, COUNT(*) as total_sorties
    FROM Membres m
    JOIN Participer p ON m.numLicence = p.numLicence
    GROUP BY m.nomMembre, m.prenomMembre, m.numLicence
    ORDER BY total_sorties DESC
) WHERE ROWNUM = 1;