Plateforme de gestion de compétitions CTF - Étape 10
Module : XT1107 - Bases de données 1
Sujet 1 : CTF (Capture The Flag)
Groupe : Console, Yagmur, Janushka
Rendu : Partie 1 - 11/12 à 23h59
10.1 Présentation du projet, contexte et objectifs
Une association étudiante de cybersécurité organise des compétitions CTF (Capture The Flag) : des équipes résolvent des épreuves techniques pour retrouver un secret, le flag, et gagnent des points en le soumettant.
Aujourd'hui, tout cela se gère de façon éparpillée. Notre projet consiste à concevoir la base de données d'une plateforme qui centralise :
les participants, qui sont soit joueurs, soit organisateurs (deux rôles exclusifs) ;
les équipes de 1 à 5 joueurs, avec un capitaine ;
les événements, leurs inscriptions et les éventuelles disqualifications ;
les épreuves, classées par domaine (Web, Crypto, Reverse, Forensics, OSINT...) ;
les soumissions des joueurs et les indices débloquables ;
le score et le classement de chaque équipe, calculés sans redondance.
10.2 Principales règles de gestion
Participants
Le pseudo et l'email sont uniques.
Le mot de passe est stocké sous forme d'empreinte hachée de taille fixe, jamais en clair.
La date_inscription est enregistrée ; le pays est facultatif.
Un participant est soit JOUEUR, soit ORGANISATEUR, jamais les deux.
Équipes
Le nom d'une équipe est unique.
Elle est créée par un joueur, qui devient son capitaine et en reste membre.
Elle compte entre 1 et 5 joueurs.
Un joueur est dans une seule équipe à la fois, ou dans aucune. Sa date d'adhésion est conservée.
Événements
Un événement est créé par un organisateur et a un nom, une description, un début et une fin.
Une équipe peut s'inscrire à plusieurs événements, et un événement accueille plusieurs équipes. La date d'inscription est conservée.
Une équipe peut être disqualifiée d'un événement (date et motif conservés). Elle sort alors du classement de cet événement.
Épreuves et domaines
Un événement propose au moins une épreuve.
Une épreuve appartient à un seul événement, est créée par un organisateur et relève d'un domaine (nom unique).
Elle a un titre, un énoncé, une difficulté (facile, moyen, difficile), des points et un flag haché.
Soumissions
Un joueur peut tenter plusieurs fois la même épreuve.
Il ne peut soumettre que si son équipe est inscrite à l'événement, non disqualifiée, et pendant la période de l'événement.
Une épreuve validée plusieurs fois par une équipe n'est comptée qu'une seule fois.
Indices
Une épreuve a 0 à plusieurs indices (texte et coût en points).
Une équipe peut en débloquer un (date conservée) ; son coût est déduit du score. Les conditions sont les mêmes que pour une soumission.
Score et classement
Score d'une équipe pour un événement = points des épreuves distinctes validées - coût des indices débloqués.
Classement par score décroissant. En cas d'égalité, l'équipe qui a atteint son score en premier passe devant.
Les équipes disqualifiées ne sont pas classées.
10.3 Choix de modélisation non évidents et justifications
Rôles. Utiliser une spécialisation exclusive de PARTICIPANT (JOUEUR / ORGANISATEUR) plutôt que deux entités séparées permet de partager les attributs communs, de garder pseudo et email uniques sur tout le monde, et d'empêcher qu'une personne cumule les deux rôles.
Mots de passe et flags. Utiliser une empreinte plutôt que la valeur en clair permet de ne rien révéler en cas de fuite. Pour vérifier un flag, on compare simplement les empreintes.
Adhésion à une équipe. Utiliser une association ADHERER portant date_adhesion plutôt qu'une clé étrangère dans JOUEUR permet de conserver cette date et d'éviter les valeurs vides pour les joueurs sans équipe. La cardinalité 0,1 côté joueur porte la règle « une seule équipe à la fois ».
Capitaine. Utiliser une association dédiée de cardinalité 1,1 côté équipe plutôt qu'un booléen « est_capitaine » permet de garantir qu'il y a toujours exactement un capitaine. Un booléen aurait pu en autoriser zéro ou plusieurs.
Inscription et disqualification. Utiliser une association EQUIPE-ÉVÉNEMENT plutôt qu'une entité intermédiaire permet d'exprimer le lien plusieurs-à-plusieurs et la date d'inscription, avec un couple (équipe, événement) qui empêche les doublons. Placer date_disqualification et motif dans cette même association plutôt que dans une entité séparée reflète le fait qu'on ne peut disqualifier qu'une équipe inscrite, et simplifie l'exclusion du classement.
Domaine et difficulté. Utiliser une entité DOMAINE plutôt qu'un texte libre permet d'éviter les variantes (« Web », « web »...) et de renommer un domaine en un seul endroit. À l'inverse, utiliser un simple attribut contraint pour la difficulté plutôt qu'une entité permet de garder un modèle léger pour trois valeurs fixes.
Soumission. Utiliser une entité SOUMISSION plutôt qu'une association JOUEUR-ÉPREUVE permet d'enregistrer plusieurs tentatives d'un même joueur sur une même épreuve.
Équipe d'une soumission. La déduire de l'adhésion du joueur plutôt que la stocker permet d'éviter une redondance et les incohérences qui vont avec.
Indices. Utiliser une entité INDICE et une association de déblocage ÉQUIPE-INDICE plutôt qu'un simple compteur permet de savoir quel indice a été débloqué, quand et à quel coût, et d'empêcher un double déblocage.
Score et départage. Calculer le score par requête plutôt que le stocker permet de toujours rester cohérent avec les soumissions et les indices. De même, départager avec l'heure de la dernière première validation de l'équipe plutôt qu'avec un rang stocké garde le classement toujours à jour.
10.4 Respect de la 3FN et contraintes d'intégrité supplémentaires
Formes normales
1FN : toutes les valeurs sont atomiques (pas de liste dans une colonne) et chaque table a une clé primaire. Les relations multiples (adhésions, inscriptions, soumissions, déblocages) ont leurs propres tables.
2FN : dans les tables à clé composée (inscription, déblocage), chaque attribut dépend de toute la clé. Par exemple date_inscription dépend du couple (équipe, événement), pas d'un seul des deux.
3FN : aucun attribut non clé ne dépend d'un autre attribut non clé. Le nom du domaine n'est pas répété dans l'épreuve, l'équipe d'une soumission n'est pas stockée, et le score non plus.
Contraintes que les cardinalités ne suffisent pas à exprimer
Elles seront à garantir avec des CHECK, des triggers, des transactions ou des contrôles applicatifs.
1 à 5 joueurs par équipe : un trigger refuse une 6e adhésion. L'équipe et l'adhésion de son capitaine sont créées dans la même transaction, et on interdit le départ du dernier membre.
Le capitaine est membre de son équipe : il est ajouté automatiquement à la création et ne peut pas être retiré tant qu'il est capitaine.
Au moins une épreuve par événement : création de l'événement et de sa première épreuve dans la même transaction, et refus de supprimer la dernière épreuve.
Soumission autorisée seulement si l'équipe du joueur est inscrite à l'événement de l'épreuve, n'est pas disqualifiée, et que la date de soumission est comprise entre le début et la fin de l'événement. Un trigger avant insertion vérifie ces trois points.
Déblocage d'indice : mêmes vérifications que pour une soumission.
Une épreuve validée plusieurs fois compte une seule fois : la requête de score utilise DISTINCT sur (équipe, épreuve).
Contraintes de valeurs : date_fin > date_debut, points > 0, coût >= 0, difficulté dans (facile, moyen, difficile), et date/motif de disqualification renseignés ensemble ou pas du tout.
Résultat de la soumission : calculé en comparant l'empreinte du flag proposé à celle du flag de l'épreuve.
10.5 Améliorations éventuelles (bonus) et répartition du travail
Pistes d'amélioration
Historique d'adhésion (date_depart ou table d'historique) : permet de retrouver l'équipe exacte d'un joueur au moment d'une soumission, même s'il a changé d'équipe depuis.
Invitations et demandes d'adhésion aux équipes.
Transfert du rôle de capitaine, avec traçabilité.
Points dégressifs et bonus de première résolution (first blood).
Pièces jointes pour les épreuves, et vues SQL pour le score et le classement.
