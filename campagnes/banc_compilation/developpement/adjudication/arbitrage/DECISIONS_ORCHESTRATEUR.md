# Décisions de l'orchestrateur pour l'adjudication du développement (guide v2.1)

Ces décisions encadrent l'adjudication ; elles ne modifient ni le guide d'annotation v2.1, ni le guide d'adjudication
(figés), ni les fiches. Elles sont transmises aux arbitres dans leur consigne.

## Avant le lot 01 (relevé)
- O-1. La représentabilité ne se compare que sur des lectures correspondantes.
- O-2. Une précision sans effet sur Φ est un désaccord de forme (§ 4.2 bis).
- O-3. Le marquage large de l'élément `type` (§ 5.13) est conservé.
- O-4. Les unités dont les deux fiches s'accordent mais sont non conformes ou indéterminées à R-F1 vont à l'arbitre (E-5).
- O-5. Un désaccord de sorte d'un référent apparié retient l'unité (motif « sorte »), même si les q_ref sont
  mutuellement inclus : la sorte change la sémantique de compilation et le q_ref ne la porte pas.
- O-6. Un écart entre Φ et son q_ref retient l'unité (motif « écart q_ref/Φ ») : un oui d'inclusion ne vaut que si le
  q_ref dit Φ.
- O-7. Les variables à la fois événement et référent (§ 7.1 muet sur leur sorte) : paire « à juger » à la main
  (`SORTES_MIXTES_ADMISES = False`) ; point pour la v2.2.

## Après le pilote (lot 01, arbitre A1), 15/12
- O-8. Point de sorte : le motif `point` du schéma decision-arbitre/2 n'admet pas `lN.sorte:eK`. Le schéma reste figé ;
  un point de sorte s'écrit `lN.phi`, avec la mention « point de sorte » dans la décision (pratique de A1, retenue).
- O-9. Un accord de X et de Y n'est rouvert que dans deux cas : l'unité est venue par O-4, ou l'accord contredit un
  texte explicite du guide v2.1. Les points rouverts sont comptés à part (« accords rouverts ») : ils ne sont tirés que
  parmi des unités déjà en désaccord, et ne mesurent pas la justesse des accords en général.
- O-10. Un accord contraire à une règle du journal née après lui n'est pas rouvert (une règle ne rétroagit pas) ; il est
  listé pour la réannotation de la v2.2.
- O-11. Dans les comptes, les points `erreur_annotation` et `erreur_des_deux` sont ventilés selon que la décision
  repose sur le texte du guide seul, ou aussi sur une règle du journal (champ `regles` non vide). La justesse de
  l'annotation au sens strict ne se mesure qu'avec la première part ; la seconde mesure l'écart à des critères nés
  pendant l'adjudication. Lot 01 : erreur_annotation 34 (texte) + 17 (règle) ; erreur_des_deux 6 + 6 ; forme 11 + 12.
- O-12. Vagues : le journal est figé pendant une vague (lots traités en parallèle par des arbitres distincts) ; chaque
  arbitre écrit ses propositions dans `lot_NN/regles_proposees.md`. L'orchestrateur les fusionne au journal entre deux
  vagues (numérotation continue, conflits signalés, aucune réécriture silencieuse). Vague 1 : lot 01 (A1), journal
  R-1 à R-18, sha256 12b8b2daa26a4dc3069b443a84b077a7c62aa82473eeffe3d2c2628b2c89a595. Vague 2 : lots 02 (A2),
  03 (A3), 04 (A4).

## Observations du pilote (pour le bilan, sans décision)
- Ancrage : la décision égale la lecture première sur 81 % des points, alors que la lecture première ne s'accorde qu'avec
  X sur 42 % et Y sur 34 %. L'arbitre suit surtout sa propre lecture première ; ce n'est pas un défaut en soi, mais la
  justesse des références dépend fortement d'un seul jugement. Un contrôle par un second arbitre sur un échantillon
  est à prévoir avant le gel des références de développement.
- Aucune ambiguïté intrinsèque nouvelle sur 49 unités (deux maintenues, où X et Y s'accordaient déjà).
- 18 règles sur 49 unités : le guide v2.1 laisse beaucoup de cas ouverts ; la liste alimente la v2.2.
- Lot 01 : le validateur de l'arbitre rejette 2 fiches X et 3 fiches Y des paquets (R-F1, rôle sur référent processus
  admis par R-10, appui sur un parent sans notation pour 73G3261 Y) ; écart de validateurs à examiner.

## Pendant la vague 2 (signalements de A4), 15/12
- O-13. Le schéma decision-arbitre/2 refuse `A<n>-k` dans `regles` et `regles_creees` (motif `^R-[1-9][0-9]*$`). Le schéma
  reste figé et les décisions ne sont jamais réécrites après coup. Pendant une vague, une règle proposée par un arbitre
  est citée dans le motif de la décision (« règle A4-2 »), et `regles` ne porte que des R-n ; les comptes O-11 rangent
  ces points parmi les décisions « avec règle ». À la fusion des propositions au journal, chaque `A<n>-k` reçoit un
  numéro R-n, et la table de correspondance (A<n>-k → R-n) est inscrite au journal ; les comptes la lisent.
- O-14. Une unité venue par O-4 (non-conformité R-F1 d'un accord) est rouverte sur ce point, et la décision applique les
  règles du journal en vigueur au moment où elle est prise, même nées après l'annotation : O-10 ne vaut que pour les
  accords qui ne sont pas l'objet de l'adjudication. Cas : 92N1 (lot 04), R-15. Compté parmi les accords rouverts.

## Fin de la vague 2, 15/12
- Lots 02 (A2, 47 unités), 03 (A3, 49), 04 (A4, 42) adjugés. Règles A2-1 à A4-2 fusionnées au journal sous R-19 à R-27
  (table de correspondance au journal) ; journal de la vague 1 gardé dans `journal_regles_dev.vague1.md`.
- O-15. Classement des désaccords de rôle (patient/theme) : R-7 (lot 01) les classe en erreur, R-20 en forme. Pas de
  réécriture ; les points de rôle sont comptés à part dans le bilan final ; à trancher en v2.2 (dépendance nommée).
- Observation : les accords rouverts retiennent presque tous la lecture première de l'arbitre (lot 03 : 10/10). Le
  contrôle par un second arbitre portera en priorité sur ces points et sur les erreurs fondées sur une règle.
- Vague 3 : lots 05 (A5), 06 (A6), 07 (A7), journal R-1 à R-27, sha256
  58e44c51090e8e14b0072938d4240123ee3026d2823b5b72533ce116b76c8f7f.
- Lectures premières scellées (15/12) : lot 05, SCELLE_PREMIERE.sha256 de sha256 c4ce9d85cc0532f0177f91a70d436e29437944ae72929fdd79012143522c36e5 ;
  lot 06, 3390818818dc63ff905fbe3cc6b516ff0724475def4258f17c62b7fd641c5191 ; lot 07,
  f9d96033bba6170a65b24c9080767c233e44198c0aee62ee803c07217c62b391.
- O-16. Conflit entre une fiche exemplaire du guide v2.1 (figé) et une règle du journal (signalé par A5 : 98B(HYPERIDES)68,
  sorte `concept` de « antiquité », contre R-25 qui donnerait `individu`). Le guide figé l'emporte sur le cas exact que
  l'exemplaire couvre ; la règle s'applique ailleurs. Les unités touchées sont listées au bilan ; point v2.2 (R-25 à
  réécrire ou l'exemplaire à corriger), sans réouverture des lots adjugés.
- O-17. Portée de R-9 (signalé par A5, unité cf26c4f9) : R-9 s'applique telle qu'écrite pendant le développement (option a
  de A5) ; sa restriction éventuelle aux participes d'état est un point v2.2. L'arbitre qui juge la lecture conjointe trop
  étroite le dit dans le motif ; il ne classe pas l'unité en ambiguïté intrinsèque pour contourner la règle.
- Questions de principe de A6 (épisode à sous-scènes, cadre « X sings: », succession « et puis », « autres » renvoyant aux
  termes coordonnés) : tranchées par l'arbitre au second temps avec le texte du guide et les règles en vigueur ; un critère
  nouveau devient une règle A6-k. Candidates v2.2.
- Lot 07 adjugé (A7, 50 unités, 88 points : 72 erreur_annotation, 5 erreur_des_deux, 11 forme, 0 intrinsèque ; ancrage
  75 %). Points de cohérence entre lots signalés par A7, à examiner à la fusion de la vague 3 : sorte d'un nom d'action
  écrit comme référent (31A4629(ERGOTISM), R-25 contre 5.6 ; voisin de O-7) ; lecture de « implique » au § 6 pour le
  marquage (4 unités) ; étendue d'un D2 (instrument et lieu comptés comme participants) ; R-11 étendue au-delà de sa
  parenthèse (11HH(MARY MAGDALENE)41).
- Lot 06 adjugé (A6, 52 unités, 94 points : 63 erreur_annotation, 12 erreur_des_deux, 17 forme, 2 intrinsèque ; ancrage
  75/94). A6-4 (« rubrique ~ figure » : theme de sujet la figure) déroge à la lettre du 4.3 ; A5 (G-1) et A7 (G4) ont
  adopté le même critère indépendamment en lecture première : à examiner à la fusion de la vague 3, avec la contradiction
  4.3/4.9 comme point v2.2. 50fcee28 (« X sings: ») maintenu par O-9, point v2.2.
- Lot 05 adjugé (A5, 42 unités, 85 points : 50 erreur_annotation, 10 erreur_des_deux, 25 forme, 0 intrinsèque ; une
  unité non tranchée, 207485a9 ; ancrage 66/85).
- O-18. Unité 207485a9 (11FF4322, fr) : la qualification FF (à droite) contredit la position de base (à gauche) ; le 4.10
  demande leur conjonction, qui serait contradictoire. L'unité reste NON TRANCHÉE (aucun défaut retenu par défaut) ; elle
  est comptée à part et sortie des taux. La question (conjonction littérale, ambiguïté, ou la qualification remplace ce
  qu'elle contredit) est un point v2.2 qui touche aussi 11FF4321, 11FF4323, 11FF4324, et un point à vérifier dans la
  compilation (chantier A : comment le compilateur combine base et qualification contradictoires).
- Vague 3 close. Règles A5-1 à A7-3 fusionnées au journal sous R-28 à R-36 (table de correspondance au journal) ; journal
  de la vague 2 gardé dans `journal_regles_dev.vague2.md`. Journal R-1 à R-36, sha256
  e157fe31484b7fc08072433eb71cd891a64a27342bbd7c318d5343846bda6848.
- Vague 4 : lots 08 (A8), 09 (A9), 10 (A10), journal R-1 à R-36 figé, décisions O-1 à O-18.
- Lecture première du lot 10 scellée (15/12) : SCELLE_PREMIERE.sha256 de sha256 62aad5db6e5ec1ee9c577084cef351e9aaaab29334906fb55abbb0d3bbc41db9.
- Lecture première du lot 09 scellée (15/12) : SCELLE_PREMIERE.sha256 de sha256 6da36317c65e2f1bad88906b49c2f9e4b6f73fd7335618c514e7761c32ab5949.
- Lecture première du lot 08 scellée (15/12) : SCELLE_PREMIERE.sha256 de sha256 3f8cc5c52641108df62054524a7e597398cf0afe840aa0edd46f43798e146d30.
- Lot 10 adjugé (A10, 47 unités, 46 décidées, 87 points : 65 erreur_annotation, 17 erreur_des_deux, 5 forme, 0
  intrinsèque ; ancrage 89 % ; 10 points d'accords rouverts, tous dans le sens de la lecture première : priorité du
  contrôle par un second arbitre). Unité non tranchée : 7195d83c (43C3963 en, « tournament » : un nom d'événement non
  formé sur un verbe est-il un nom d'action au sens du 5.6 ?), sortie des taux, point v2.2.
- O-19. O-17 ne prime pas sur O-10 : un accord des deux fiches contraire à R-9 (5072a5b0, d8d489e7) n'est pas rouvert ; il
  est listé (O-10). O-17 règle seulement l'application de R-9 aux points en désaccord. A10-3 (sujets d'un theme) s'écarte
  de la lettre du 4.3 : point v2.2.
- Lot 09 adjugé (A9, 47 unités, 97 points : 78 erreur_annotation, 5 erreur_des_deux, 10 forme, 4 intrinsèque ; ancrage
  75 %). Décisions marquées `dependance` sur deux points ouverts entre lots : sorte d'un nom d'action écrit comme référent
  (20045593, ef9bb669, 999aa721) ; lecture de « implique » au § 6 (687390bf, 3 points). Défaut de ressource : le parent
  95B(POLYXENA) porte « Scylla » en fr (déjà E-7).
- Lot 08 adjugé (A8, 47 unités, 96 points : 65 erreur_annotation, 22 erreur_des_deux, 9 forme, 0 intrinsèque ; ancrage
  83 %). Points dépendant des questions ouvertes (« implique » au § 6 : 71C1291 en, 71H751 en, 11HH(SOPHIA)7 fr ; sorte
  d'un nom d'action référent : 41B123 fr) listés au bilan de l'arbitre.
- Vague 4 close : les dix lots de développement sont adjugés. Règles A8-1 à A10-4 fusionnées sous R-37 à R-49 ; journal
  de la vague 3 gardé dans journal_regles_dev.vague3.md. Journal final R-1 à R-49, sha256 a21ba68df3293025f7712537789c3a1e57112516543b19564e6fdf36fc70bd23.
