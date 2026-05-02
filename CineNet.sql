-- CineNet.sql --

DROP TABLE IF EXISTS Pays CASCADE;
DROP TABLE IF EXISTS Personne CASCADE;
DROP TABLE IF EXISTS Utilisateur CASCADE;
DROP TABLE IF EXISTS Follow CASCADE;
DROP TABLE IF EXISTS Genre CASCADE;
DROP TABLE IF EXISTS Evenement CASCADE;
DROP TABLE IF EXISTS Oeuvre CASCADE;
DROP TABLE IF EXISTS Film CASCADE;
DROP TABLE IF EXISTS Serie CASCADE;
DROP TABLE IF EXISTS Programme CASCADE;
DROP TABLE IF EXISTS Organisateur CASCADE;
DROP TABLE IF EXISTS Interesse CASCADE;
DROP TABLE IF EXISTS Participe CASCADE;
DROP TABLE IF EXISTS Artiste CASCADE;
DROP TABLE IF EXISTS Groupe CASCADE;
DROP TABLE IF EXISTS Categorie CASCADE;
DROP TABLE IF EXISTS Conversation CASCADE;
DROP TABLE IF EXISTS Administrateur CASCADE;
DROP TABLE IF EXISTS Publication CASCADE;
DROP TABLE IF EXISTS PrmOrdre CASCADE;
DROP TABLE IF EXISTS Reponse CASCADE;
DROP TABLE IF EXISTS Emoji CASCADE;
DROP TABLE IF EXISTS Reaction CASCADE;
DROP TABLE IF EXISTS Hashtag CASCADE;
DROP TABLE IF EXISTS HashtagPublication CASCADE;
DROP TABLE IF EXISTS Tag CASCADE;

CREATE TABLE Pays(
    idPays SERIAL PRIMARY KEY,
    codePays VARCHAR(3) NOT NULL UNIQUE
);

CREATE TABLE Personne (
    idPersonne SERIAL PRIMARY KEY,
    nom VARCHAR(30) NOT NULL,
    prenom VARCHAR(30) NOT NULL,
    origine INTEGER NOT NULL,
    FOREIGN KEY (origine) REFERENCES Pays(idPays) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE Utilisateur (
  idU SERIAL PRIMARY KEY,
  login VARCHAR(30) NOT NULL,
  mdp VARCHAR(50) NOT NULL,
  mail VARCHAR(40) NOT NULL,
  personne INTEGER NOT NULL,
  
  FOREIGN KEY (personne) REFERENCES Personne (idPersonne) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE Follow (
    idU1 INTEGER,
    idU2 INTEGER,

    PRIMARY KEY(idU1, idU2),
    FOREIGN KEY (idU1) REFERENCES Utilisateur(idU) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (idU2) REFERENCES Utilisateur(idU) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE Genre (
    idG SERIAL PRIMARY KEY,
    nom VARCHAR(20) NOT NULL,
    idGParent INTEGER NOT NULL,

    FOREIGN KEY (idGParent) REFERENCES Genre(idG) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE Evenement ( 
    idE SERIAL PRIMARY KEY,
    lieu TEXT NOT NULL,
    prix INTEGER NOT NULL CHECK (prix >= 0),
    nbrPlaces INTEGER CHECK (nbrPlaces > 0),
    nom VARCHAR(200) NOT NULL,
    date DATE NOT NULL,
    genre INTEGER NOT NULL,
    statut VARCHAR(7) NOT NULL CHECK (statut IN ('Passe', 'A venir')),
    placesDispo INTEGER NOT NULL CHECK (placesDispo >= 0),
    pays INTEGER NOT NULL,

    FOREIGN KEY (pays) REFERENCES Pays(idPays) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (genre) REFERENCES Genre(idG) ON DELETE CASCADE ON UPDATE CASCADE
);

UPDATE Evenement
SET statut = CASE 
    WHEN date > CURRENT_DATE THEN 'A venir'
    ELSE 'Passe'
    END;

CREATE TABLE Oeuvre (
    idO SERIAL PRIMARY KEY,
    titre VARCHAR(60) NOT NULL,
    genre INTEGER NOT NULL,
    typeO VARCHAR(5) NOT NULL CHECK(typeO IN ('Film', 'Serie')),
    origine INTEGER NOT NULL,

    FOREIGN KEY (origine) REFERENCES Pays(idPays) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (genre) REFERENCES Genre(idG) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE Film (
    idO INTEGER PRIMARY KEY REFERENCES Oeuvre ON DELETE CASCADE ON UPDATE CASCADE,
    duree INTEGER NOT NULL CHECK(duree > 0)   
);

CREATE TABLE Serie (
    idO INTEGER PRIMARY KEY REFERENCES Oeuvre ON DELETE CASCADE ON UPDATE CASCADE,
    nbrEpisodes INTEGER NOT NULL CHECK(nbrEpisodes > 0),
    saison INTEGER NOT NULL CHECK (saison > 0)
);

CREATE TABLE Programme (
    idO INTEGER REFERENCES Oeuvre ON DELETE CASCADE ON UPDATE CASCADE,
    idE INTEGER REFERENCES Evenement ON DELETE CASCADE ON UPDATE CASCADE,
    heureProjection TIME,

    PRIMARY KEY(idO, idE)
);

CREATE TABLE Organisateur (
    idE INTEGER REFERENCES Evenement ON DELETE CASCADE ON UPDATE CASCADE,
    idU INTEGER REFERENCES Utilisateur ON DELETE CASCADE ON UPDATE CASCADE,

    PRIMARY KEY (idE, idU)
);

CREATE TABLE Interesse (
    idE INTEGER REFERENCES Evenement ON DELETE CASCADE ON UPDATE CASCADE,
    idU INTEGER REFERENCES Utilisateur ON DELETE CASCADE ON UPDATE CASCADE,
    
    PRIMARY KEY (idE, idU)
);

CREATE TABLE Participe (
    idO INTEGER REFERENCES Oeuvre ON DELETE CASCADE ON UPDATE CASCADE,
    idPersonne INTEGER,
    role VARCHAR(30) NOT NULL,

    PRIMARY KEY (idO, idPersonne),
    FOREIGN KEY (idPersonne) REFERENCES Personne(idPersonne) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE Artiste (
    idUser INTEGER PRIMARY KEY,
    surnom VARCHAR(40) UNIQUE,
    metier VARCHAR(30) NOT NULL CHECK(metier IN ('Acteur', 'Réalisateur', 'Acteur et Réalisateur')),

    FOREIGN KEY (idUser) REFERENCES Utilisateur(idU) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE Groupe (
    nom VARCHAR(70) NOT NULL,
    CM INTEGER,
    format VARCHAR(15) NOT NULL CHECK(format IN ('Club', 'Festival', 'Studio', 'Salle de cinéma')),

    PRIMARY KEY (nom, CM),
    FOREIGN KEY (CM) REFERENCES Utilisateur(idU) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE Categorie (
    idCategorie SERIAL PRIMARY KEY,
    nom VARCHAR(40) NOT NULL UNIQUE
);

CREATE TABLE Conversation (
    idC SERIAL PRIMARY KEY,
    categorie INTEGER NOT NULL,
    nom VARCHAR(120) NOT NULL,
    
    FOREIGN KEY (categorie) REFERENCES Categorie(idCategorie) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE Administrateur (
    idC INTEGER REFERENCES Conversation ON DELETE CASCADE ON UPDATE CASCADE,
    admin INTEGER,
    
    PRIMARY KEY(idC, admin),
    FOREIGN KEY (admin) REFERENCES Utilisateur(idU) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE Publication (
    idP SERIAL PRIMARY KEY,
    contenu TEXT NOT NULL,
    date DATE NOT NULL,
    auteur INTEGER NOT NULL,
    conversation INTEGER NOT NULL,
    
    FOREIGN KEY (auteur) REFERENCES Utilisateur(idU) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (conversation) REFERENCES Conversation(idC) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE PrmOrdre (
    id INTEGER PRIMARY KEY,
    titre text NOT NULL UNIQUE,

    FOREIGN KEY (id) REFERENCES Publication(idP) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE Reponse (
    idP INTEGER,
    msgOriginel INTEGER,

    PRIMARY KEY(idP, msgOriginel),
    FOREIGN KEY (idP) REFERENCES Publication(idP) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (msgOriginel) REFERENCES Publication(idP) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE Emoji (
    idEmoji SERIAL PRIMARY KEY,
    nom VARCHAR(40) NOT NULL UNIQUE
);

CREATE TABLE Reaction (
    idEmoji INTEGER REFERENCES Emoji ON DELETE CASCADE ON UPDATE CASCADE,
    idP INTEGER REFERENCES Publication ON DELETE CASCADE ON UPDATE CASCADE,
    idU INTEGER REFERENCES Utilisateur ON DELETE CASCADE ON UPDATE CASCADE,

    PRIMARY KEY (idEmoji, idP, idU)
);

CREATE TABLE Hashtag(
    idH SERIAL PRIMARY KEY,
    hashtag VARCHAR(80) NOT NULL UNIQUE 
);

CREATE TABLE HashtagPublication(
    idH INTEGER REFERENCES Hashtag ON DELETE CASCADE ON UPDATE CASCADE,
    idP INTEGER REFERENCES Publication ON DELETE CASCADE ON UPDATE CASCADE,

    PRIMARY KEY(idH, idP)
);

CREATE TABLE Tag(
    idT SERIAL PRIMARY KEY,
    idP INTEGER NOT NULL REFERENCES Publication ON DELETE CASCADE ON UPDATE CASCADE,
    idO INTEGER REFERENCES Oeuvre ON DELETE CASCADE ON UPDATE CASCADE,
    idE INTEGER REFERENCES Evenement ON DELETE CASCADE ON UPDATE CASCADE,
    idU INTEGER REFERENCES Utilisateur ON DELETE CASCADE ON UPDATE CASCADE,
   
    CHECK(idO IS NOT NULL OR idE IS NOT NULL OR idU IS NOT NULL)
);

-- Remplissage des tables
\copy Pays FROM 'csv/pays.txt' WITH (FORMAT csv, DELIMITER ',', HEADER true);
\copy Personne FROM 'csv/personne.txt' WITH (FORMAT csv, DELIMITER ',', HEADER true);
\copy Utilisateur FROM 'csv/utilisateur.txt' WITH (FORMAT csv, DELIMITER ',', HEADER true);
\copy Follow FROM 'csv/follow.txt' WITH (FORMAT csv, DELIMITER ',', HEADER true);
\copy Genre FROM 'csv/genre.txt' WITH (FORMAT csv, DELIMITER ',', HEADER true);
\copy Evenement FROM 'csv/evenement.txt' WITH (FORMAT csv, DELIMITER ',', HEADER true);
\copy Oeuvre FROM 'csv/oeuvre.txt' WITH (FORMAT csv, DELIMITER ',', HEADER true);
\copy Film FROM 'csv/film.txt' WITH (FORMAT csv, DELIMITER ',', HEADER true);
\copy Serie FROM 'csv/serie.txt' WITH (FORMAT csv, DELIMITER ',', HEADER true);
\copy Programme FROM 'csv/programme.txt' WITH (FORMAT csv, DELIMITER ',', HEADER true);
\copy Organisateur FROM 'csv/organisateur.txt' WITH (FORMAT csv, DELIMITER ',', HEADER true);
\copy Interesse FROM 'csv/interesse.txt' WITH (FORMAT csv, DELIMITER ',', HEADER true);
\copy Participe FROM 'csv/participe.txt' WITH (FORMAT csv, DELIMITER ',', HEADER true);
\copy Artiste FROM 'csv/artiste.txt' WITH (FORMAT csv, DELIMITER ',', HEADER true);
\copy Groupe FROM 'csv/groupe.txt' WITH (FORMAT csv, DELIMITER ',', HEADER true);
\copy Categorie FROM 'csv/categorie.txt' WITH (FORMAT csv, DELIMITER ',', HEADER true);
\copy Conversation FROM 'csv/conversation.txt' WITH (FORMAT csv, DELIMITER ',', HEADER true);
\copy Administrateur FROM 'csv/administrateur.txt' WITH (FORMAT csv, DELIMITER ',', HEADER true);
\copy Publication FROM 'csv/publication.txt' WITH (FORMAT csv, DELIMITER ',', HEADER true);
\copy PrmOrdre FROM 'csv/prmordre.txt' WITH (FORMAT csv, DELIMITER ',', HEADER true);
\copy Reponse FROM 'csv/reponse.txt' WITH (FORMAT csv, DELIMITER ',', HEADER true);
\copy Emoji FROM 'csv/emoji.txt' WITH (FORMAT csv, DELIMITER ',', HEADER true);
\copy Reaction FROM 'csv/reaction.txt' WITH (FORMAT csv, DELIMITER ',', HEADER true);
\copy Hashtag FROM 'csv/hashtag.txt' WITH (FORMAT csv, DELIMITER ',', HEADER true);
\copy HashtagPublication FROM 'csv/hashtagpublication.txt' WITH (FORMAT csv, DELIMITER ',', HEADER true);
\copy Tag FROM 'csv/tag.txt' WITH (FORMAT csv, DELIMITER ',', HEADER true);