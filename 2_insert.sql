USE ctfdb;

INSERT INTO PARTICIPANT (id_participant, pseudo, email, mot_de_passe_hache, date_inscription, pays) VALUES
(1, 'orga_alice',   'alice@ctf.local',  REPEAT('a', 64), '2026-11-01', 'France'),
(2, 'player_bob',   'bob@ctf.local',    REPEAT('b', 64), '2026-11-02', 'France'),
(3, 'player_chloe', 'chloe@ctf.local',  REPEAT('c', 64), '2026-11-02', 'Belgique'),
(4, 'player_dan',   'dan@ctf.local',    REPEAT('d', 64), '2026-11-03', 'France'),
(5, 'player_emma',  'emma@ctf.local',   REPEAT('e', 64), '2026-11-04', 'Suisse');

INSERT INTO ORGANISATEUR (id_participant) VALUES (1);
INSERT INTO JOUEUR (id_participant) VALUES (2), (3), (4), (5);

INSERT INTO EQUIPE (id_equipe, nom_equipe, id_createur, id_capitaine) VALUES
(10, 'RootBreakers', 2, 2),
(20, 'NullPointers', 3, 3),
(30, 'ByteWolves',   5, 5);

INSERT INTO ADHESION (id_adhesion, date_adhesion, date_depart, id_equipe, id_joueur) VALUES
(1, '2026-11-02', NULL, 10, 2),
(2, '2026-11-03', NULL, 10, 4),
(3, '2026-11-02', NULL, 20, 3),
(4, '2026-11-04', NULL, 30, 5);

INSERT INTO EVENEMENT (id_evenement, nom_evenement, description, date_heure_debut, date_heure_fin, id_organisateur) VALUES
(100, 'CTF Winter 2026', 'Édition annuelle du CTF', '2026-12-01 09:00:00', '2026-12-10 23:00:00', 1);

INSERT INTO S_INSCRIT (id_equipe, id_evenement, date_inscription_evt, date_disqualification, motif_disqualification) VALUES
(10, 100, '2026-11-20', NULL,                  NULL),
(20, 100, '2026-11-21', NULL,                  NULL),
(30, 100, '2026-11-22', '2026-12-05 18:00:00', 'Partage de flag');

INSERT INTO DOMAINE (id_domaine, nom_domaine) VALUES
(1, 'Web'),
(2, 'Crypto'),
(3, 'Reverse');

INSERT INTO EPREUVE (id_epreuve, titre, enonce, difficulte, points, flag_hache, id_evenement, id_domaine, id_organisateur) VALUES
(1001, 'SQLi 101',   'Injection SQL basique',  'facile',    100, REPEAT('1', 64), 100, 1, 1),
(1002, 'RSA Weak',   'Facteurs RSA proches',   'moyen',     250, REPEAT('2', 64), 100, 2, 1),
(1003, 'CrackMe 01', 'Analyse binaire simple', 'difficile', 400, REPEAT('3', 64), 100, 3, 1);

INSERT INTO INDICE (id_indice, texte, cout_points, id_epreuve) VALUES
(501, 'Vérifie le paramètre id', 20, 1001),
(502, 'Utilise Fermat',          50, 1002);

INSERT INTO DEBLOQUE (id_equipe, id_indice, date_deblocage) VALUES
(10, 501, '2026-12-01 10:00:00');

INSERT INTO SOUMISSION (id_soumission, date_heure, flag_propose, resultat, id_joueur, id_epreuve, id_equipe) VALUES
(9001, '2026-12-01 10:30:00', 'CTF{sqli_ok}',  'valide',   2, 1001, 10),
(9002, '2026-12-01 11:15:00', 'CTF{sqli_ok}',  'valide',   4, 1001, 10),
(9003, '2026-12-02 15:00:00', 'CTF{rsa_ok}',   'valide',   2, 1002, 10),
(9004, '2026-12-02 12:00:00', 'CTF{crack_ok}', 'valide',   3, 1003, 20),
(9005, '2026-12-03 09:00:00', 'CTF{mauvais}',  'invalide', 5, 1001, 30),
(9006, '2026-12-03 09:10:00', 'CTF{sqli_ok}',  'valide',   5, 1001, 30);