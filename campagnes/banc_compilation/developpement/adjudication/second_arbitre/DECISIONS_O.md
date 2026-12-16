# Décisions de l'orchestrateur O-1 à O-19 (extrait pour le second arbitre)

Extrait mécanique de arbitrage/DECISIONS_ORCHESTRATEUR.md : seules les entrées O-n, sans les observations sur les lots.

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

- O-13. Le schéma decision-arbitre/2 refuse `A<n>-k` dans `regles` et `regles_creees` (motif `^R-[1-9][0-9]*$`). Le schéma
  reste figé et les décisions ne sont jamais réécrites après coup. Pendant une vague, une règle proposée par un arbitre
  est citée dans le motif de la décision (« règle A4-2 »), et `regles` ne porte que des R-n ; les comptes O-11 rangent
  ces points parmi les décisions « avec règle ». À la fusion des propositions au journal, chaque `A<n>-k` reçoit un
  numéro R-n, et la table de correspondance (A<n>-k → R-n) est inscrite au journal ; les comptes la lisent.
- O-14. Une unité venue par O-4 (non-conformité R-F1 d'un accord) est rouverte sur ce point, et la décision applique les
  règles du journal en vigueur au moment où elle est prise, même nées après l'annotation : O-10 ne vaut que pour les
  accords qui ne sont pas l'objet de l'adjudication. Cas : 92N1 (lot 04), R-15. Compté parmi les accords rouverts.

- O-15. Classement des désaccords de rôle (patient/theme) : R-7 (lot 01) les classe en erreur, R-20 en forme. Pas de
  réécriture ; les points de rôle sont comptés à part dans le bilan final ; à trancher en v2.2 (dépendance nommée).
- O-16. Conflit entre une fiche exemplaire du guide v2.1 (figé) et une règle du journal (signalé par A5 : 98B(HYPERIDES)68,
  sorte `concept` de « antiquité », contre R-25 qui donnerait `individu`). Le guide figé l'emporte sur le cas exact que
  l'exemplaire couvre ; la règle s'applique ailleurs. Les unités touchées sont listées au bilan ; point v2.2 (R-25 à
  réécrire ou l'exemplaire à corriger), sans réouverture des lots adjugés.
- O-17. Portée de R-9 (signalé par A5, unité cf26c4f9) : R-9 s'applique telle qu'écrite pendant le développement (option a
  de A5) ; sa restriction éventuelle aux participes d'état est un point v2.2. L'arbitre qui juge la lecture conjointe trop
  étroite le dit dans le motif ; il ne classe pas l'unité en ambiguïté intrinsèque pour contourner la règle.
- O-18. Unité 207485a9 (11FF4322, fr) : la qualification FF (à droite) contredit la position de base (à gauche) ; le 4.10
  demande leur conjonction, qui serait contradictoire. L'unité reste NON TRANCHÉE (aucun défaut retenu par défaut) ; elle
  est comptée à part et sortie des taux. La question (conjonction littérale, ambiguïté, ou la qualification remplace ce
  qu'elle contredit) est un point v2.2 qui touche aussi 11FF4321, 11FF4323, 11FF4324, et un point à vérifier dans la
  compilation (chantier A : comment le compilateur combine base et qualification contradictoires).
- O-19. O-17 ne prime pas sur O-10 : un accord des deux fiches contraire à R-9 (5072a5b0, d8d489e7) n'est pas rouvert ; il
  est listé (O-10). O-17 règle seulement l'application de R-9 aux points en désaccord. A10-3 (sujets d'un theme) s'écarte
  de la lettre du 4.3 : point v2.2.
