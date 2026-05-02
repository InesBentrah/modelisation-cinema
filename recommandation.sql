\prompt "Entrez l'identifiant de l'utilisateur afin de voir ses recommendations de publications, d'événements et d'œuvres : " u_id
CREATE VIEW RecommandationPublication AS
SELECT DISTINCT p.idP AS idPublication, p.contenu, h.hashtag
FROM Publication p
NATURAL JOIN HashtagPublication hp
NATURAL JOIN Hashtag h
NATURAL JOIN Tag t
WHERE EXISTS (
    SELECT *
    FROM Tag t2
    WHERE t2.idP = p.idP
    AND t2.idU = :u_id
)
AND EXISTS (
    SELECT *
    FROM HashtagPublication hp2
    JOIN Publication p2 ON hp2.idP = p2.idP
    WHERE hp2.idH = hp.idH
    AND p2.idP <> p.idP
)
AND EXISTS (
    SELECT *
    FROM Reaction r1
    WHERE r1.idP = t.idP
    AND r1.idEmoji IN (1, 2, 3, 4, 9, 10, 12)
)
AND EXISTS (
    SELECT *
    FROM Reaction r2
    WHERE r2.idP = hp2.idP
    AND r2.idEmoji IN (1, 2, 3, 4, 9, 10, 12)
);


CREATE VIEW RecommandationEvenement AS
SELECT DISTINCT e.idE AS idEvenement, e.nom AS nomEvenement, e.lieu AS lieuEvenement, e.date AS dateEvenement
FROM Evenement e
JOIN Interesse i ON e.idE = i.idE
JOIN Pays p ON e.pays = p.idPays
JOIN Genre g ON e.genre = g.idG
WHERE e.pays = (
    SELECT pays
    FROM Utilisateur u
    JOIN Personne pers ON u.personne = pers.idPersonne
    WHERE u.idU = :u_id
)
AND e.genre IN (
    SELECT genre
    FROM Evenement
    WHERE idE IN (
        SELECT idE
        FROM Interesse
        WHERE idU = :u_id
    )
)
AND EXISTS (
    SELECT *
    FROM Programme prog
    JOIN Oeuvre o ON prog.idO = o.idO
    WHERE prog.idE = e.idE
);

CREATE VIEW RecommandationOeuvre AS
SELECT DISTINCT o.idO AS idOeuvre, o.titre AS titreOeuvre, o.typeO AS typeOeuvre
FROM Oeuvre o
JOIN Tag t ON o.idO = t.idO
JOIN HashtagPublication hp ON t.idP = hp.idP
JOIN Hashtag h ON hp.idH = h.idH
JOIN Utilisateur u ON t.idU = u.idU
JOIN Programme prog ON o.idO = prog.idO
JOIN Evenement e ON prog.idE = e.idE
JOIN Interesse i ON e.idE = i.idE
JOIN Oeuvre o2 ON prog.idO = o2.idO
WHERE EXISTS (
    SELECT *
    FROM Tag t2
    JOIN HashtagPublication hp2 ON t2.idP = hp2.idP
    WHERE t2.idU = :u_id
    AND hp2.idH = hp.idH
)
AND EXISTS (
    SELECT *
    FROM Participe pa
    JOIN Personne pe ON pa.idPersonne = pe.idPersonne
    WHERE pe.idPersonne IN (
        SELECT pa2.idPersonne
        FROM Participe pa2
        JOIN Oeuvre o3 ON pa2.idO = o3.idO
        JOIN Programme prog2 ON o3.idO = prog2.idO
        JOIN Evenement e2 ON prog2.idE = e2.idE
        JOIN Interesse i2 ON e2.idE = i2.idE
        WHERE i2.idU = :u_id
    )
    AND o2.idO = pa.idO
)
AND EXISTS (
    SELECT *
    FROM Programme prog3
    JOIN Oeuvre o4 ON prog3.idO = o4.idO
    JOIN Evenement e3 ON prog3.idE = e3.idE
    JOIN Interesse i3 ON e3.idE = i3.idE
    WHERE i3.idU = :u_id
    AND o4.genre = o.genre
)
AND EXISTS (
    SELECT *
    FROM Reaction r1
    WHERE r1.idP = t.idP
    AND r1.idEmoji IN (1, 2, 3, 4, 9, 10, 12)
)
AND EXISTS (
    SELECT *
    FROM Reaction r2
    JOIN HashtagPublication hp3 ON r2.idP = hp3.idP
    WHERE hp3.idH = hp.idH
    AND r2.idEmoji IN (1, 2, 3, 4, 9, 10, 12)
);
