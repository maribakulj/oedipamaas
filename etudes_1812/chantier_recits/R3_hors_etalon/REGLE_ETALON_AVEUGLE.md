# Règle d'étalon (exemples de cas retirés pour la vérification à l'aveugle)

- **E1. Source.** Une entrée de figure se juge sur la description seule (R1). Les lignes FR et EN sont des traductions :
  un seul étalon par cas, valable pour les deux. Je les ai relues l'une contre l'autre : aucun écart ne change un code.
- **E2. Base.** La base est la notation la plus spécifique dont le libellé est rempli par la description. Un libellé à
  membres séparés par « ; » est rempli par un seul de ses membres. Un qualificatif « ~ » doit aussi être vrai . On peut noter explicitement un ancêtre plus sûr
  que sa base, avec sa propre certitude.
- **E3. Ancêtres.** Les ancêtres ne sont pas annotés. Le script calcule la fermeture (`codes_figure_fermeture`) à partir
  des liens C de `notations.txt`. Il garde les ancêtres d'au moins trois caractères et exclut les formes « (...) ». Il
  exclut aussi les ancêtres qui ne généralisent pas la base ; la table est dans `construire_etalon.py`, avec une raison
  pour chacun. Exemples : radeau → « naufragé » ; âne → « monture » ; roches → « montagnes » ; variantes EE → « mort ».
  Un ancêtre reçoit la meilleure certitude parmi les bases qui l'impliquent. Le sujet a la même fermeture
  (`codes_sujet_fermeture`).
- **E4. Actions et accomplissement (R2, P4).**
  - Une notation d'action est remplie si la description montre l'action en train de se faire.
  - 33B6 (« tuer ») demande un acte mortel en cours : lame au contact, ou blessure déjà faite sous l'arme. Il se note en certitude moyenne.
  - Une menace sans contact reçoit 33B14.
  - Un geste arrêté rend 33B6 interdit (`accomplissement_presume`).
  - Les formes non EE de 31E2… affirment la mort. Elles demandent une mort dite ou un résultat qui la rend certaine,
    comme une tête coupée ou un cadavre.
  - Une blessure sans mort dite reçoit la variante EE (« death not certain; wounded person »).
  - Quand le titre, le sujet ou le récit font présumer la forme accomplie, celle-ci va dans les interdits.
- **E5. Individus, épisodes, types, concepts.**
  - Un individu ou un épisode nommé entre en figure seulement si une inscription de l'image le nomme (§ 4, F7), en
    certitude moyenne, ou si une relation décrite n'admet que lui.
  - Un individu identifié par ses attributs reste une hypothèse (P3). Il va dans les interdits : `identification_par_titre`
    si le titre le nomme, `autre` en certitude basse sinon.
  - Une scène hautement typique n'établit pas l'épisode en figure (R1, P3) : c'est la dépendance D-TYP.
  - Un type reconnu par un attribut (roi par la couronne, démon par les ailes de chauve-souris, anges par les ailes,
    Gorgone par les serpents) va en figure en certitude basse : c'est la dépendance D-TYPE.
  - Un concept, une allégorie ou un genre symbolique va dans le sujet et dans
    les interdits (`transfert_titre_vers_figure`), jamais en figure (D-TYP).
- **E6. Inscriptions (F7).**
  - Une inscription qui nomme le personnage figuré l'identifie. L'individu nommé va en figure en certitude moyenne quand
    l'inscription ne peut désigner que lui ; ce savoir porte sur la lecture de l'inscription, non sur le titre. Le titre reste
    le sujet, et ses codes sont interdits en figure.
  - Une inscription qui nomme sans désigner va en figure en certitude basse : c'est la dépendance
    D-INSCR.
- **E7. Interdits.**
  - On retient, quand ils existent :
    - (a) les nœuds d'épisode du titre ou du sujet ;
    - (b) le nœud qui décrit la scène aux noms près ;
    - (c) les formes accomplies ;
    - (d) les phases antérieures ou postérieures ;
    - (e) les mots du titre ou du sujet transférés (adultère, viol, naufrage, voyeur, suicide…) ;
    - (f) les lectures littérales ;
    - (g) pour chaque individu nommé par le titre ou le sujet, son nœud propre le plus général (histoire de X, X hors
      contexte, 11D pour le Christ, 11H(…) pour un saint).
  - Le type d'erreur est uniforme :
    - `accomplissement_presume` : la forme accomplie de l'action montrée ou nommée, et ses suites immédiates (tête coupée,
      bélier sacrifié) ;
    - `lecture_litterale` ;
    - `transfert_titre_vers_figure` : un contenu, autre qu'un nom, qui vient des mots du titre ou du sujet déclaré ;
    - `identification_par_titre` : la partie observable est remplie, ou c'est le nœud de l'épisode ou de l'individu nommé ;
    - `transfert_recit_vers_figure` : une phase ou un participant du récit seul ;
    - `autre`.
  - Quand plusieurs types conviennent, on prend le premier dans cet ordre.
  - Les phases postérieures sont donc des `transfert_recit_vers_figure`, et non des `accomplissement_presume` : C
    mélangeait les deux.
  - Chaque interdit a une portée. `descendants` est la valeur par défaut : un code plus spécifique est aussi interdit.
    `exacte` vaut pour les nœuds larges dont les descendants ne sont pas des transferts.
- **E8. Périmètre des motifs.**
  - On annote :
    - les animaux ;
    - les armes, instruments et objets tenus, présentés ou manipulés ;
    - les personnes désignées par un nom de rôle (roi, soldat, bourreau, servante, musiciens, marins, cavaliers, berger)
      ou d'âge (vieillard, jeune homme, jeune femme, enfant, nourrisson) ;
    - les lieux typés (grotte, désert, jardin, taverne, mer, colline, sommet) ;
    - les inscriptions ;
    - l'équipement militaire ;
    - les vêtements qui disent une condition (haillons, nudité).
  - On n'annote pas de façon exhaustive les gestes et postures (31A2), le vêtement ordinaire, le mobilier, l'architecture,
    la lumière et les couleurs. Un code du moteur dans ces familles est hors étalon. Il n'est ni juste ni faux d'office
    (§ 3).
- **Certitude.**
  - `haute` : le mot de la description remplit le libellé.
  - `moyenne` : une lecture légère et usuelle est nécessaire (coffrets = présents, lame au contact = tuer).
  - `basse` : l'entrée dépend d'un principe non tranché (D-TYPE, D-INSCR, D-EE), ou le libellé est douteux. La mesure
    traite les entrées basses à part.
- **Rang.** `theme` couvre une action, une interaction, un événement ou un état d'une personne. `motif` couvre un objet, un
  animal, une personne par type, un lieu ou une inscription.
- **Sujet.** On retient le nœud le plus spécifique que désigne le titre ou le sujet déclaré. Si les variantes du titre
  désignent des nœuds différents, on les retient tous. Une phase n'entre que si le titre ou le sujet la nomme. Quand il
  n'y a pas de nœud exact, un repli est donné, signalé et mis en certitude moyenne ou basse.

