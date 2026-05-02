\prompt "Entrez l'identifiant de l'utilisateur afin de consulter son historique d'interaction sur le forum : " user_id
CREATE VIEW Historique AS
SELECT 'Reaction' AS type, idEmoji AS emoji, idP AS idPublication, -1 AS idEvenement, idU AS idUtilisateur, NULL AS dateInteraction
FROM Reaction NATURAL JOIN Publication p
WHERE idU = :user_id

UNION ALL

SELECT 'Tag' AS type, NULL AS emoji, idP AS idPublication, -1 AS idEvenement, idU AS idUtilisateur, NULL AS dateInteraction
FROM Tag
WHERE idU = :user_id

UNION ALL

SELECT 'Publication' AS type, NULL AS emoji, idP AS idPublication, -1 AS idEvenement, auteur AS idUtilisateur, date AS dateInteraction
FROM Publication
WHERE auteur = :user_id

UNION ALL

SELECT 'Évenement' AS type, NULL AS emoji, NULL AS idPublication, idE AS idEvenement, idU AS idUtilisateur, NULL AS dateInteraction
FROM Interesse
WHERE idU = :user_id;

