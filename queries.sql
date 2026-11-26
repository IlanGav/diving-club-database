-- Diving club database: business queries (Oracle SQL).
-- Run diving_club.sql first to create and populate the tables.

-- Q1. Dive spots that have never been used for an outing.
SELECT * FROM SpotsPlongee
WHERE nomSpot NOT IN (SELECT DISTINCT nomLieu FROM Plongees);

-- Q2. Members currently training for the level they already hold.
SELECT m.nomMembre, m.prenomMembre, m.numLicence FROM Membres m
JOIN Suivre s ON m.numLicence = s.numLicence
AND m.codeNiveauActuel = s.codeNiveau
WHERE s.statutAcquisition = 'En cours';

-- Q3. Members with no diving level and no level in preparation (beginners).
SELECT nomMembre, prenomMembre, numLicence FROM Membres
WHERE codeNiveauActuel IS NULL AND codeNiveauPreparation IS NULL;

-- Q4. Members who paid a fee that does not match their age bracket.
SELECT m.nomMembre, m.prenomMembre, m.numLicence
FROM Membres m
JOIN Frais f ON m.numLicence = f.numLicence
JOIN Tarifs t ON f.idTarif = t.idTarif
WHERE (t.idTarif IN ('L1', 'C1') AND m.dateNaissance <= '01/01/10')
   OR (t.idTarif IN ('L3', 'C3') AND m.dateNaissance > '01/01/10');

-- Q5. Members who have only ever dived around Sète.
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
WHERE g.nomLieu != 'Sète' OR s.descriptionSite NOT LIKE '%Sète%';

-- Q6. Equipment borrowed by the divers of the 18/08/2025 outing and not returned yet.
SELECT DISTINCT mt.idMateriel, mt.type, ma.nomMarque, ma.nomModele, m.nomMembre, m.prenomMembre
FROM Plongees pl
JOIN Palanquees pa ON pl.numSortie = pa.numSortieEffectuee
JOIN Participer pt ON pa.idPalanquee = pt.idPalanquee
JOIN Membres m     ON pt.numLicence = m.numLicence
JOIN Emprunter e   ON m.numLicence = e.numLicence
JOIN Materiels mt  ON e.idMateriel = mt.idMateriel
JOIN Marques ma    ON mt.idMarqueFabriquant = ma.idMarque
WHERE pl.dateSortie = '18/08/2025'
AND e.dateRendu IS NULL;

-- Q7. Divers whose group went deeper or stayed longer than planned.
SELECT DISTINCT m.nomMembre, m.prenomMembre, m.numLicence FROM Membres m
JOIN Participer p ON m.numLicence = p.numLicence
JOIN Palanquees q ON q.idPalanquee = p.idPalanquee
WHERE q.profondeurRealisee > q.profondeurPrevue
OR q.dureeRealisee > q.dureePrevue;

-- Q8. Number of items each member currently has on loan (including zero).
SELECT m.nomMembre, m.prenomMembre, m.numLicence, COUNT(e.idMateriel) AS nbEmpruntsActuels
FROM Membres m
LEFT JOIN Emprunter e ON m.numLicence = e.numLicence AND e.dateRendu IS NULL
GROUP BY m.nomMembre, m.prenomMembre, m.numLicence;

-- Q9. Deepest spot visited during 2025.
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

-- Q10. Date of the last outing of each boat.
SELECT nomBateau, MAX(dateSortie) AS dateDerniereSortie
FROM Plongees
GROUP BY nomBateau;

-- Q11. Consistency check: the same item lent to two members over overlapping periods.
SELECT e1.idMateriel, e1.numLicence AS membre1, e2.numLicence AS membre2, e1.dateEmprunt
FROM Emprunter e1
JOIN Emprunter e2 ON e1.idMateriel = e2.idMateriel AND e1.numLicence < e2.numLicence
WHERE (e1.dateRendu IS NULL OR e1.dateRendu > e2.dateEmprunt)
  AND (e2.dateRendu IS NULL OR e2.dateRendu > e1.dateEmprunt);

-- Q12. Members ranked by number of safety infringements (depth or duration exceeded).
SELECT m.nomMembre, m.prenomMembre, COUNT(*) AS nbInfractions
FROM Membres m
JOIN Participer p ON m.numLicence = p.numLicence
JOIN Palanquees q ON p.idPalanquee = q.idPalanquee
WHERE q.profondeurRealisee > q.profondeurPrevue OR q.dureeRealisee > q.dureePrevue
GROUP BY m.nomMembre, m.prenomMembre, m.numLicence
ORDER BY nbInfractions DESC;

-- Q13. Consistency check: outings with more divers than seats on the boat.
SELECT g.numSortie, b.nomBateau, b.nbPlace, COUNT(DISTINCT p.numLicence) AS nbPlongeurs
FROM Plongees g
JOIN Bateaux b ON g.nomBateau = b.nomBateau
JOIN Palanquees q ON g.numSortie = q.numSortieEffectuee
JOIN Participer p ON q.idPalanquee = p.idPalanquee
GROUP BY g.numSortie, b.nomBateau, b.nbPlace
HAVING COUNT(DISTINCT p.numLicence) > b.nbPlace;

-- Q14. Safety check: groups with supervised divers (PE prerogatives) but no guide.
SELECT idPalanquee, numSortieEffectuee
FROM Palanquees
WHERE numLicenceGuide IS NULL
  AND idPalanquee IN (SELECT idPalanquee FROM Participer WHERE apt LIKE 'PE%');

-- Q15. Safety check: groups planned deeper than their members are allowed to dive.
SELECT q.idPalanquee, q.profondeurPrevue
FROM Palanquees q
WHERE q.profondeurPrevue > (
    SELECT MAX(pr.profondeurMaxAutorisee)
    FROM Participer pt
    JOIN Perogatives pr ON pt.apt = pr.codePerogative
    WHERE pt.idPalanquee = q.idPalanquee
);

-- Q16. Members who took part in more than three outings in October 2025.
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

-- Q17. Most active diver of the club.
SELECT * FROM (
    SELECT m.nomMembre, m.prenomMembre, COUNT(*) AS total_sorties
    FROM Membres m
    JOIN Participer p ON m.numLicence = p.numLicence
    GROUP BY m.nomMembre, m.prenomMembre, m.numLicence
    ORDER BY total_sorties DESC
) WHERE ROWNUM = 1;
