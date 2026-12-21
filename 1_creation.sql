drop schema if exists ctfdb;
create schema ctfdb;
use ctfdb;

CREATE TABLE PARTICIPANT(
   id_participant INT,
   pseudo VARCHAR(50) NOT NULL UNIQUE,
   email VARCHAR(100) NOT NULL UNIQUE,
   mot_de_passe_hache CHAR(64) NOT NULL,
   date_inscription DATE NOT NULL,
   pays VARCHAR(50),
   PRIMARY KEY(id_participant)
);

CREATE TABLE JOUEUR(
   id_participant INT,
   PRIMARY KEY(id_participant),
   FOREIGN KEY(id_participant) REFERENCES PARTICIPANT(id_participant)
);

CREATE TABLE ORGANISATEUR(
   id_participant INT,
   PRIMARY KEY(id_participant),
   FOREIGN KEY(id_participant) REFERENCES PARTICIPANT(id_participant)
);

CREATE TABLE EQUIPE(
   id_equipe INT,
   nom_equipe VARCHAR(50) NOT NULL UNIQUE,
   id_createur INT NOT NULL,
   id_capitaine INT NOT NULL UNIQUE,
   PRIMARY KEY(id_equipe),
   FOREIGN KEY(id_createur) REFERENCES JOUEUR(id_participant),
   FOREIGN KEY(id_capitaine) REFERENCES JOUEUR(id_participant)
);

CREATE TABLE ADHESION(
   id_adhesion INT,
   date_adhesion DATE NOT NULL,
   date_depart DATE,
   id_equipe INT NOT NULL,
   id_joueur INT NOT NULL,
   PRIMARY KEY(id_adhesion),
   FOREIGN KEY(id_equipe) REFERENCES EQUIPE(id_equipe),
   FOREIGN KEY(id_joueur) REFERENCES JOUEUR(id_participant)
);

CREATE TABLE EVENEMENT(
   id_evenement INT,
   nom_evenement VARCHAR(100) NOT NULL,
   description VARCHAR(500),
   date_heure_debut DATETIME NOT NULL,
   date_heure_fin DATETIME NOT NULL,
   id_organisateur INT NOT NULL,
   PRIMARY KEY(id_evenement),
   FOREIGN KEY(id_organisateur) REFERENCES ORGANISATEUR(id_participant)
);

CREATE TABLE S_INSCRIT(
   id_equipe INT,
   id_evenement INT,
   date_inscription_evt DATE NOT NULL,
   date_disqualification DATETIME,
   motif_disqualification VARCHAR(255),
   PRIMARY KEY(id_equipe, id_evenement),
   FOREIGN KEY(id_equipe) REFERENCES EQUIPE(id_equipe),
   FOREIGN KEY(id_evenement) REFERENCES EVENEMENT(id_evenement)
);

CREATE TABLE DOMAINE(
   id_domaine INT,
   nom_domaine VARCHAR(50) NOT NULL UNIQUE,
   PRIMARY KEY(id_domaine)
);

CREATE TABLE EPREUVE(
   id_epreuve INT,
   titre VARCHAR(100) NOT NULL,
   enonce VARCHAR(1000) NOT NULL,
   difficulte VARCHAR(10) NOT NULL,
   points INT NOT NULL,
   flag_hache CHAR(64) NOT NULL,
   id_evenement INT NOT NULL,
   id_domaine INT NOT NULL,
   id_organisateur INT NOT NULL,
   PRIMARY KEY(id_epreuve),
   FOREIGN KEY(id_evenement) REFERENCES EVENEMENT(id_evenement),
   FOREIGN KEY(id_domaine) REFERENCES DOMAINE(id_domaine),
   FOREIGN KEY(id_organisateur) REFERENCES ORGANISATEUR(id_participant),
   CHECK(difficulte IN ('facile', 'moyen', 'difficile')),
   CHECK(points > 0)
);

CREATE TABLE INDICE(
   id_indice INT,
   texte VARCHAR(500) NOT NULL,
   cout_points INT NOT NULL,
   id_epreuve INT NOT NULL,
   PRIMARY KEY(id_indice),
   FOREIGN KEY(id_epreuve) REFERENCES EPREUVE(id_epreuve),
   CHECK(cout_points >= 0)
);

CREATE TABLE DEBLOQUE(
   id_equipe INT,
   id_indice INT,
   date_deblocage DATETIME NOT NULL,
   PRIMARY KEY(id_equipe, id_indice),
   FOREIGN KEY(id_equipe) REFERENCES EQUIPE(id_equipe),
   FOREIGN KEY(id_indice) REFERENCES INDICE(id_indice)
);

CREATE TABLE SOUMISSION(
   id_soumission INT,
   date_heure DATETIME NOT NULL,
   flag_propose VARCHAR(255) NOT NULL,
   resultat VARCHAR(10) NOT NULL,
   id_joueur INT NOT NULL,
   id_epreuve INT NOT NULL,
   id_equipe INT NOT NULL,
   PRIMARY KEY(id_soumission),
   FOREIGN KEY(id_joueur) REFERENCES JOUEUR(id_participant),
   FOREIGN KEY(id_epreuve) REFERENCES EPREUVE(id_epreuve),
   FOREIGN KEY(id_equipe) REFERENCES EQUIPE(id_equipe),
   CHECK(resultat IN ('valide', 'invalide'))
);
