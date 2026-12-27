# Plateforme de gestion de compétitions CTF

## Informations sur le projet

- **Module :** XTI107 – Bases de données 1
- **Sujet :** Sujet 1 – CTF (Capture The Flag)
- **Groupe :** Console, Yagmur, Janushka


## Présentation du projet

Dans le cadre de ce projet, nous avons imaginé une plateforme destinée à faciliter l'organisation de compétitions CTF (*Capture The Flag*).

Le principe d'une compétition CTF est simple : plusieurs équipes s'affrontent en résolvant des épreuves techniques dans différents domaines de la cybersécurité. Chaque épreuve permet de retrouver un élément appelé *flag*. Lorsqu'une équipe trouve le bon flag et le soumet correctement, elle remporte des points.

La gestion de ce type de compétition peut rapidement devenir compliquée lorsque les informations sont réparties sur plusieurs supports. Nous avons donc choisi de concevoir une base de données permettant de regrouper toutes ces informations au même endroit.

Notre objectif est de gérer :

- **Les participants :** avec deux rôles possibles, joueur ou organisateur.
- **Les équipes :** composées de 1 à 5 joueurs, avec un capitaine désigné.
- **Les événements :** avec leurs dates, leurs inscriptions et les éventuelles disqualifications.
- **Les épreuves :** organisées par domaine (Web, Crypto, Reverse, Forensics, OSINT, etc.).
- **Les soumissions :** pour conserver les tentatives des joueurs et vérifier les flags proposés.
- **Les indices :** que les équipes peuvent débloquer en échange de points.
- **Les scores et classements :** calculés à partir des épreuves réussies et des indices utilisés.

L'objectif est de disposer d'une base de données cohérente qui centralise la gestion des compétitions tout en évitant les répétitions inutiles d'informations.

---

## Principales règles de gestion

### Participants

- Chaque participant possède un pseudo et une adresse e-mail uniques.
- Le mot de passe est enregistré sous forme d'empreinte hachée de taille fixe. Il n'est jamais stocké en clair.
- La date d'inscription est conservée.
- Le pays est facultatif.
- Un participant possède obligatoirement un seul rôle : JOUEUR ou ORGANISATEUR. Il ne peut pas avoir les deux en même temps.

### Équipes

- Chaque équipe possède un nom unique.
- Une équipe est créée par un joueur, qui devient automatiquement son capitaine.
- Le capitaine fait obligatoirement partie de son équipe.
- Une équipe doit compter entre 1 et 5 joueurs.
- Un joueur ne peut appartenir qu'à une seule équipe à la fois, mais peut également ne faire partie d'aucune équipe.
- Les dates d'adhésion et de départ sont conservées afin de garder un historique des appartenances aux équipes.

### Événements

- Chaque événement est créé par un organisateur.
- Il possède un nom, une description, une date de début et une date de fin.
- Une équipe peut participer à plusieurs événements, et un événement peut accueillir plusieurs équipes.
- La date d'inscription de chaque équipe est enregistrée.
- Une équipe inscrite peut être disqualifiée. Dans ce cas, la date et le motif de la disqualification sont conservés.
- Une équipe disqualifiée ne peut plus apparaître dans le classement de l'événement concerné.

### Épreuves et domaines

- Chaque événement doit proposer au moins une épreuve.
- Une épreuve appartient à un seul événement et est créée par un organisateur.
- Chaque épreuve est associée à un domaine précis (Web, Crypto, Reverse, etc.).
- Le nom de chaque domaine est unique.
- Une épreuve possède un titre, un énoncé, un niveau de difficulté, une valeur en points et un flag stocké sous forme hachée.
- Les niveaux de difficulté possibles sont : facile, moyen et difficile.

### Soumissions

- Un joueur peut tenter plusieurs fois de résoudre une même épreuve.
- Pour chaque tentative, la date et l'heure, le flag proposé et le résultat sont conservés.
- Une soumission est autorisée uniquement si :
  - L'équipe du joueur est inscrite à l'événement concerné.
  - L'équipe n'a pas été disqualifiée.
  - La soumission est effectuée pendant la période de l'événement.
- Si plusieurs joueurs d'une même équipe réussissent la même épreuve, les points ne sont attribués qu'une seule fois à l'équipe.

### Indices

- Une épreuve peut proposer plusieurs indices, ou aucun.
- Chaque indice contient un texte et un coût en points.
- Une équipe peut débloquer un indice, et la date du déblocage est enregistrée.
- Le coût de l'indice est ensuite déduit du score de l'équipe.
- Les mêmes conditions que pour les soumissions doivent être respectées pour débloquer un indice.

### Scores et classements

Le score d'une équipe pour un événement est calculé de la manière suivante :

**Score = points des épreuves distinctes réussies − coût des indices débloqués**

Les équipes sont ensuite classées selon leur score, du plus élevé au plus faible.

En cas d'égalité, l'équipe qui a atteint son score en premier est placée devant l'autre.

Les équipes disqualifiées sont exclues du classement.

---

## Choix de modélisation et justifications

Certains choix de conception méritent d'être expliqués, car ils permettent de garder une base de données claire et cohérente.

### Gestion des rôles

Nous avons choisi d'utiliser une spécialisation exclusive de PARTICIPANT en deux catégories : JOUEUR et ORGANISATEUR.

Cela permet de regrouper les informations communes dans une seule entité, tout en conservant des rôles distincts. Les contraintes d'unicité sur le pseudo et l'e-mail s'appliquent ainsi à tous les participants.

### Stockage des mots de passe et des flags

Les mots de passe et les flags ne sont jamais enregistrés en clair. Nous avons choisi de stocker uniquement leurs empreintes hachées.

Cette solution limite les risques en cas de fuite de données. Pour vérifier un flag proposé par un joueur, il suffit de comparer son empreinte avec celle enregistrée pour l'épreuve.

### Adhésion à une équipe

Nous avons choisi de conserver les adhésions avec leurs dates de début et de départ afin de garder un historique des appartenances aux équipes.

Cela permet notamment de retrouver l'équipe d'un joueur à une date donnée, même s'il a changé d'équipe depuis.

### Gestion du capitaine

Pour identifier le capitaine, nous avons choisi une association spécifique entre JOUEUR et EQUIPE.

Cela permet de distinguer le rôle de capitaine de la simple appartenance à une équipe et de garantir qu'une équipe possède un seul capitaine.

### Inscriptions et disqualifications

Nous avons choisi de représenter les inscriptions avec une association entre EQUIPE et EVENEMENT.

Cette relation permet de gérer le lien plusieurs-à-plusieurs, tout en conservant la date d'inscription.

Les informations liées à la disqualification (date et motif) sont également conservées avec l'inscription. Cela correspond mieux à la réalité : une équipe ne peut être disqualifiée d'un événement que si elle y est inscrite.

### Domaines et difficultés

Nous avons créé une entité DOMAINE afin d'éviter les différences d'écriture pour un même domaine (par exemple « Web » et « web »).

Pour la difficulté, nous avons préféré utiliser un attribut avec des valeurs limitées à facile, moyen et difficile. Comme il n'y a que trois possibilités fixes, créer une entité supplémentaire aurait inutilement complexifié le modèle.

### Gestion des soumissions

Nous avons choisi de créer une entité SOUMISSION plutôt qu'une simple association entre JOUEUR et EPREUVE.

Cela permet de conserver toutes les tentatives d'un joueur, y compris lorsqu'il essaie plusieurs fois de résoudre la même épreuve.

Nous avons également conservé le lien avec l'équipe représentée lors de la soumission. Cela permet d'identifier directement l'équipe concernée, tout en vérifiant que le joueur en était bien membre au moment de la tentative.

### Gestion des indices

Les indices sont représentés par une entité INDICE, associée à une équipe lors de leur déblocage.

Cette solution permet de savoir précisément quel indice a été débloqué, à quelle date et avec quel coût. Elle empêche également qu'une même équipe débloque plusieurs fois le même indice.

### Calcul des scores et classement

Nous avons décidé de ne pas stocker directement les scores dans la base de données.

Ils sont calculés à partir des épreuves réussies et des indices débloqués. Cela évite les problèmes de synchronisation entre les données et le score affiché.

Pour départager deux équipes ayant le même score, nous utilisons le moment où elles ont atteint ce score, plutôt qu'un rang enregistré manuellement.

---

## Respect de la troisième forme normale (3FN) et contraintes d'intégrité

### Respect des formes normales

Nous avons conçu notre modèle en respectant les trois premières formes normales (3FN).

**Première forme normale (1FN)**

Toutes les colonnes contiennent des valeurs atomiques : aucune colonne ne contient de liste ou de groupe de valeurs.

Chaque table possède une clé primaire. Les relations multiples, comme les adhésions, les inscriptions, les soumissions et les déblocages d'indices, sont représentées séparément.

**Deuxième forme normale (2FN)**

Dans les tables possédant une clé primaire composée, chaque attribut dépend de l'ensemble de la clé.

Par exemple, la date d'inscription dépend du couple formé par l'équipe et l'événement, et non uniquement de l'un des deux.

**Troisième forme normale (3FN)**

Aucun attribut non-clé ne doit dépendre d'un autre attribut non-clé.

Nous avons donc évité plusieurs redondances :
- Le nom du domaine n'est pas répété dans chaque épreuve.
- Les informations relatives aux équipes et aux joueurs sont séparées.
- Le score n'est pas enregistré directement, puisqu'il peut être calculé à partir des autres données.

### Contraintes supplémentaires

Certaines règles ne peuvent pas être garanties uniquement avec les cardinalités du modèle. Nous avons donc prévu de les gérer avec des contraintes SQL (`CHECK`), des triggers, des transactions ou des contrôles applicatifs.

**Limite de joueurs par équipe**

Un trigger doit empêcher l'ajout d'un sixième joueur dans une équipe.

La création de l'équipe et l'ajout de son capitaine doivent se faire dans une même transaction. Il faut également empêcher le départ du dernier membre.

**Présence obligatoire du capitaine**

Le capitaine doit automatiquement être ajouté comme membre lors de la création de l'équipe.

Il ne peut pas être retiré de son équipe tant qu'il conserve son rôle de capitaine.

**Historique des adhésions**

Un joueur ne peut pas avoir deux adhésions actives simultanément. Les dates de départ et d'adhésion doivent également rester cohérentes.

**Au moins une épreuve par événement**

La création d'un événement doit être accompagnée de la création de sa première épreuve dans une même transaction.

Il faut également empêcher la suppression de la dernière épreuve d'un événement.

**Vérification des soumissions**

Avant chaque nouvelle soumission, un trigger doit vérifier plusieurs conditions :

1. Le joueur appartient à l'équipe représentée par la soumission à la date concernée.
2. Cette équipe est inscrite à l'événement de l'épreuve.
3. Elle n'a pas été disqualifiée.
4. La date de soumission se situe bien entre le début et la fin de l'événement.

Si l'une de ces conditions n'est pas respectée, la soumission doit être refusée.

**Déblocage des indices**

Les mêmes vérifications sont appliquées lorsqu'une équipe souhaite débloquer un indice : inscription valide, absence de disqualification et respect des dates de l'événement.

**Épreuves réussies plusieurs fois**

Pour éviter de compter plusieurs fois les points d'une même épreuve, la requête de calcul du score utilise `DISTINCT` sur le couple équipe/épreuve.

**Contraintes sur les valeurs**

Plusieurs contrôles doivent également être appliqués :

- `date_fin > date_debut`
- `points > 0`
- `coût >= 0`
- Difficulté limitée à `facile`, `moyen` ou `difficile`.
- Les informations de disqualification (date et motif) doivent être renseignées ensemble ou rester toutes les deux vides.

**Vérification du flag**

Le résultat d'une soumission est déterminé en comparant l'empreinte du flag proposé avec celle du flag enregistré pour l'épreuve.

---

## Améliorations possibles et répartition du travail

### Pistes d'amélioration

Notre modèle couvre les fonctionnalités principales de la plateforme. Cependant, plusieurs améliorations pourraient être ajoutées dans une version future :

- **Système d'invitations :** permettre aux joueurs d'inviter d'autres participants à rejoindre leur équipe, ou d'envoyer des demandes d'adhésion.
- **Transfert du rôle de capitaine :** permettre de changer de capitaine tout en conservant une trace des changements.
- **Système de points évolutif :** intégrer des points dégressifs ou des bonus pour la première équipe à résoudre une épreuve (*First Blood*).
- **Pièces jointes :** permettre aux organisateurs d'ajouter des fichiers ou des ressources directement aux épreuves.
- **Vues SQL :** créer des vues dédiées au calcul des scores et à l'affichage des classements afin de simplifier leur consultation.

### Répartition du travail

Le travail a été réparti entre les trois membres du groupe afin de couvrir les différentes étapes du projet.

**Yagmur**
- Modélisation des participants et des équipes.
- Modélisation des événements et des inscriptions.
- Participation à l'assemblage et à la vérification du MCD.
- Participation à la relecture du README.

**Janushka**
- Modélisation des épreuves et des domaines.
- Modélisation des soumissions et des indices.
- Vérification des contraintes et des règles de gestion.
- Participation à l'assemblage et à la vérification du MCD.
- Participation à la relecture du README.

**Console**
- Rédaction et mise en forme du README.

Le README a été préparé par Console et relu par l'ensemble du groupe.

---

## Modèle conceptuel de données (MCD)

Après avoir défini les différentes entités, associations et règles de gestion, nous avons regroupé notre travail dans un MCD réalisé avec Looping.

Ce schéma représente l'organisation de notre base de données ainsi que les relations entre les participants, les équipes, les événements, les épreuves, les soumissions et les indices.


<img width="849" height="403" alt="etape 9" src="https://github.com/user-attachments/assets/fae99115-4113-43a3-914a-431fff51810c" />

### MCD corrigé (partie 2)

Avant de passer au MLD, nous avons corrigé le MCD : les noms d'attributs ont été nettoyés (suppression du préfixe « a » ajouté par erreur), l'unicité de `nom_equipe` a été rétablie et l'association `ATTACHEO` a été renommée `ATTACHE_A`. La structure du modèle (entités, associations et cardinalités) est inchangée.

![MCD corrigé](MCD_final.png)

---

## Modèle logique de données (MLD)

Le MLD a été obtenu à partir du MCD en appliquant les règles de transformation. Les clés primaires sont soulignées et les clés étrangères sont précédées de `#`.

- **PARTICIPANT** (<u>id_participant</u>, pseudo, email, mot_de_passe_hache, date_inscription, pays)
- **JOUEUR** (<u>#id_participant</u>)
- **ORGANISATEUR** (<u>#id_participant</u>)
- **EQUIPE** (<u>id_equipe</u>, nom_equipe, #id_createur, #id_capitaine)
- **ADHESION** (<u>id_adhesion</u>, date_adhesion, date_depart, #id_equipe, #id_joueur)
- **EVENEMENT** (<u>id_evenement</u>, nom_evenement, description, date_heure_debut, date_heure_fin, #id_organisateur)
- **S_INSCRIT** (<u>#id_equipe</u>, <u>#id_evenement</u>, date_inscription_evt, date_disqualification, motif_disqualification)
- **DOMAINE** (<u>id_domaine</u>, nom_domaine)
- **EPREUVE** (<u>id_epreuve</u>, titre, enonce, difficulte, points, flag_hache, #id_evenement, #id_domaine, #id_organisateur)
- **INDICE** (<u>id_indice</u>, texte, cout_points, #id_epreuve)
- **DEBLOQUE** (<u>#id_equipe</u>, <u>#id_indice</u>, date_deblocage)
- **SOUMISSION** (<u>id_soumission</u>, date_heure, flag_propose, resultat, #id_joueur, #id_epreuve, #id_equipe)

### Règles de transformation appliquées

- **Entités :** chaque entité devient une table, et son identifiant devient la clé primaire.
- **Spécialisation (XT) :** JOUEUR et ORGANISATEUR deviennent des tables dont la clé primaire est aussi une clé étrangère vers PARTICIPANT. Les autres tables font référence à JOUEUR ou à ORGANISATEUR, ce qui garantit que seul un participant ayant le bon rôle peut, par exemple, créer une équipe ou un événement.
- **Associations 1,1 – 0,N / 1,N :** la clé de l'entité côté 0,N ou 1,N migre comme clé étrangère dans la table côté 1,1 (par exemple `id_evenement` dans EPREUVE, `id_epreuve` dans INDICE).
- **CREE et EST_CAPITAINE :** les deux associations relient EQUIPE et JOUEUR. Elles donnent deux clés étrangères distinctes, `id_createur` et `id_capitaine`. Comme un joueur est capitaine d'au plus une équipe (cardinalité 0,1), `id_capitaine` est unique.
- **Associations N,N :** S_INSCRIT et DEBLOQUE deviennent des tables dont la clé primaire est composée des deux clés étrangères. Leurs attributs (dates, motif) y sont placés.

### Contraintes d'unicité et attributs facultatifs

- Uniques : `PARTICIPANT.pseudo`, `PARTICIPANT.email`, `EQUIPE.nom_equipe`, `DOMAINE.nom_domaine`, `EQUIPE.id_capitaine`.
- Facultatifs : `PARTICIPANT.pays`, `ADHESION.date_depart`, `S_INSCRIT.date_disqualification`, `S_INSCRIT.motif_disqualification`.

Le MLD est également disponible au format texte dans le fichier `MLD.txt`.

---

## Implémentation SQL, Requêtes et Tests (Partie 2)

### Environnement de validation
- **SGBD :** MySQL Community Server 8.0.40 (`ctfdb`)
- **Outil :** MySQL Workbench

### Fichiers SQL fournis
- `1_creation.sql` : création du schéma `ctfdb`, des tables, clés primaires/étrangères et contraintes (`CHECK`, `UNIQUE`, PK composites).
- `2_insert.sql` : jeu de données de test (5 participants, 3 équipes, 3 épreuves, 2 indices, 1 déblocage, 6 soumissions).
- `3_requetes.sql` : contrôles de cohérence, classement par événement (avec exclusion des équipes disqualifiées et départage par date de validation), statistiques par domaine et taux de réussite.
- `4_tests.sql` : tests de non-régression et violations volontaires de contraintes.

### Résultats de validation
- **Contrôles de cohérence :** 0 soumission hors fenêtre temporelle et 0 équipe non inscrite.
- **Classement (CTF Winter 2026) :**
  1. **NullPointers** — 400 pts (0 pt d'indices)
  2. **RootBreakers** — 330 pts (350 pts − 20 pts d'indices)
  - *ByteWolves* exclu du classement (disqualifié).
- **Tests de contraintes :** violation `CHECK` confirmée (`Error 3819: Check constraint 'epreuve_chk_1' is violated` sur `difficulte`) ; les cas `UNIQUE` et clé primaire composite sont inclus dans `4_tests.sql`.



