-- Requête 1 : paramétrée
PREPARE rechercheTypeArtiste(VARCHAR) as
SELECT p.nom, p.prenom 
FROM Personne p JOIN Utilisateur u ON p.idPersonne = u.personne 
JOIN Artiste a ON u.idU = a.idUser 
WHERE a.metier = $1;

EXECUTE rechercheTypeArtiste('Acteur et Réalisateur');

-- Requête 2
SELECT F1.idU1 as idU1, F2.idU1 as idU2 
FROM Follow F1, Follow F2 
WHERE F1.idU1 < F2.idU1 AND F1.idU2 = F2.idU1 AND F2.idU2 = F1.idU1;
 
-- Requête 3 : avec prompt
--Requête 3 : Cette requête utilise une sous-requête corrélée qui recupèrera touts les CM de
-- la table Groupe dont le format est celui entré dans le terminal afin de ressortor tout les
-- login de ces CM
\prompt 'Entrez le format de structure pour avoir leurs community managers : ' u_format
\set u_format '\'' :u_format '\''

SELECT u.login
FROM Utilisateur u
WHERE u.idU IN (
    SELECT CM FROM Groupe g WHERE g.format = :u_format
);

-- Requête 4
-- Cette requête effectue une sous-requête dans le FROM. Elle nous affichera
-- toutes les publications faites par des administrateurs
SELECT DISTINCT p.contenu, a.admin
FROM Publication p JOIN (
    SELECT a.admin FROM Administrateur a
) a 
ON p.auteur = a.admin;

-- Requête 5
-- Cette requête effectue une sous-requête dans le WHERE et retourne tous les
-- titres des courts métrages (si on considère qu’un court métrage a une durée maximum de
-- 60 minutes exclus)
SELECT o.titre 
FROM Oeuvre o 
WHERE o.idO IN (SELECT idO FROM Film f WHERE duree < 60);

-- Requête 6 : avec prompt
-- Cette requête fais appel à deux agrégats avec Group BY et HAVING afin d’obtenir
-- les noms, prix et dates des événements à venir dont le prix est infèrieur à la valeur entré
-- dans le terminal
\prompt 'Entrez le prix minimum pour un évenement : ' u_prix
SELECT nom, prix, date FROM Evenement
WHERE statut = 'A venir' 
GROUP BY nom, prix, date
HAVING prix <= :u_prix;

-- Requête 7
-- Cette requête effectue le calcul de deux agrégats afin de renvoyer les genres qui
-- disposent du maximum d’événements
WITH maxGenre AS (
    SELECT g.nom AS nomGenre, COUNT(*) AS nbrEvenement
    FROM Evenement e
    JOIN Genre g ON e.genre = g.idG
    GROUP BY g.nom
)
SELECT nomGenre, nbrEvenement 
FROM maxGenre 
WHERE nbrEvenement = (SELECT MAX(nbrEvenement) FROM maxGenre);

-- Requête 8 
-- Cette requête est faite avec deux jointures externes et retourne tout les
-- utilisateurs et leurs réactions s’ils ont déjà réagit à une publication
SELECT u.idU, p.nom, p.prenom, e.nom, r.idP
FROM Personne p RIGHT JOIN Utilisateur u ON u.personne = p.idPersonne
LEFT JOIN Reaction r ON u.idU = r.idU
LEFT JOIN Emoji e ON e.idEmoji = r.idEmoji;

-- Requête 9
-- Ces requêtes envoient la totalité des utilisateurs ayant participés à toutes
-- les conversations existantes (9 : sous-requêtes corrélées / 9bis : agrégation)
SELECT u.login
FROM Utilisateur u
WHERE NOT EXISTS (
  SELECT c.idC
  FROM Conversation c
  WHERE NOT EXISTS (
    SELECT p.idP
    FROM Publication p
    WHERE p.auteur = u.idU AND p.conversation = c.idC
  )
);

-- Requête 9bis
SELECT u.login 
FROM Utilisateur u
JOIN Publication p ON u.idU = p.auteur 
GROUP BY u.login
HAVING COUNT(DISTINCT p.conversation) = (SELECT COUNT(*) FROM Conversation);

-- Requête 10
SELECT e.nom AS nomEvenement, o.titre AS titreOeuvre, p.heureProjection
FROM Evenement e
JOIN Programme p ON e.idE = p.idE
JOIN Oeuvre o ON o.idO = p.idO
WHERE e.statut = 'Passe';

-- Requête 10bis
SELECT e.nom AS Evenement, o.titre AS titreOeuvre, p.heureProjection
FROM Evenement e
LEFT JOIN Programme p ON e.idE = p.idE
LEFT JOIN Oeuvre o ON o.idO = p.idO
WHERE e.statut = 'Passe';

-- Requête 11
\prompt 'Entrez le fil du message originel voulu : ' u_idP
WITH RECURSIVE Fil AS (
    SELECT idP, contenu, auteur, date, 0 AS reponseA, 1 AS ordre
    FROM Publication
    WHERE idP = :u_idP

    UNION ALL

    SELECT p.idP, p.contenu, p.auteur, p.date, r.msgOriginel, f.ordre + 1 AS ordre
    FROM Publication p
    INNER JOIN Reponse r ON p.idP = r.idP
    INNER JOIN Fil f ON r.msgOriginel = f.idP
)
SELECT idP, contenu, auteur, date, reponseA
FROM Fil
ORDER BY ordre;

-- Requête 13
SELECT pe.nom, pe.prenom, pa.role, COUNT(pa.idO) as nbrParticipation, RANK() OVER 
(PARTITION BY pa.role ORDER BY COUNT(pa.idO) DESC) as presence 
FROM Personne pe JOIN Utilisateur u ON u.personne = pe.idPersonne JOIN Participe pa ON u.idU = pa.idPersonne
GROUP BY pe.nom, pe.prenom, pa.role;

-- Requête 14
SELECT a.surnom 
FROM Artiste a JOIN Utilisateur u ON a.idUser = u.idU
JOIN Personne p ON u.personne = p.idPersonne
WHERE a.surnom IS NOT NULL AND p.origine = (SELECT p.idPays FROM Pays p WHERE p.codePays = 'USA');

-- Requête 15
SELECT DISTINCT u.login
FROM Utilisateur u NATURAL JOIN Interesse i
WHERE idE = 3;

-- Requête 16
SELECT u.login 
FROM Utilisateur u 
WHERE u.idU NOT IN (
  SELECT idUser FROM Artiste
  UNION
  SELECT CM FROM Groupe
);

-- Requête 17
SELECT DISTINCT h.hashtag 
FROM Hashtag h
JOIN Genre g ON h.hashtag ILIKE '%' || g.nom || '%';

-- Requête 18
SELECT u.idU, u.login, COUNT(f.idU1) AS nbrFollowers
FROM Utilisateur u
JOIN Follow f ON u.idU = f.idU2
GROUP BY u.idU, u.login
HAVING COUNT(f.idU1) > 10
ORDER BY nbrFollowers DESC;

