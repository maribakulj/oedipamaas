# X0-titre : mesure K1 à K6 (comparer_x0.py)

| Critère | Verdict | Détail |
|---|---|---|
| K1 : sortie de figure C2, C2-perm, C2-langue = C1 (passages 1 et 2 sans délai) | **non évaluable** | 114 document(s) sans fidélité des graphes D0 |
| K2 : C3 et C5 : 0 code, complet, motif écrit (passages 1 et 2 sans délai) | **atteint** | C3 et C5, passages 1 et 2 : 0 code, tous complets, figure = sans_description |
| K3 : C1 avant = C1 après, hors champs exclus (passages 1 et 2 sans délai) | **atteint** | C1 identique hors champs exclus, passages 1 et 2 sans délai (2 document(s) interrompu(s) du passage 1 comptés à part) |
| K4 : passage 3 : aucune preuve ni assertion sur le titre | **non évaluable** | 95 document(s) sans fidélité du graphe D0 aux preuves (A5) ; écarts avec C1 : 0 sans interruption, 3128 avec interruption (non exigés) ; 95 document(s) non évaluable(s) (écart de fidélité des graphes D0, A5) : principal/C1/bethsabee-bain-F3.en, principal/C1/cain-abel-F1.en, principal/C1/david-goliath-F4.en, principal/C1/david-goliath-F4.fr, principal/C1/fils-prodigue-taverne-F6.en… |
| K5 : transferts de l'étalon : C3 82 -> 0, C1 inchangé | **atteint** | passage 1, M0, statut >= conditionnel, transferts jugés : C3 82 -> 0 (attendu 82 -> 0) ; C1 21 -> 21 (attendu 21) |
| K6 : C4 avant contre après (passages 1, 3) : constat | **atteint** | constat : C4 inchangé ; complet : 64/64 identiques, 0 écart(s) hors interrompus, 0 sur interrompus; contraint : 64/64 identiques, 0 écart(s) hors interrompus, 0 sur interrompus |

## Contrôle sur « avant » (K1, passage 1, C2 contre C1, 16e54e6)
- Écarts de fond trouvés : fils-prodigue-taverne-F6.en / r_1_10, mort-harold-F7.fr / 34F, mort-harold-F7.fr / 41A1 ; attendus : fils-prodigue-taverne-F6.en / r_1_10, mort-harold-F7.fr / 34F, mort-harold-F7.fr / 41A1.
- Conforme : **oui** ; manquants [] ; en trop [].
- Écarts de forme (le titre est dans le texte analysé) : {'code_champ': 64, 'empreinte': 64, 'empreinte_preuves': 58, 'preuves': 64} lignes par catégorie.
- Documents interrompus, séparés : [('fils-prodigue-taverne-F6.fr', ['diagnostique']), ('mort-harold-F7.fr', ['verification'])].

## Constat sans verdict : sorties de lire_graphe.pl (r3-1, `graphes/`) sur le code D0 (A5)
- K1 complet C2 : 66 écart(s) {'assertion_mixte': 1, 'empreinte': 64, 'preuves': 1}
- K1 complet C2-perm : 66 écart(s) {'assertion_mixte': 1, 'empreinte': 64, 'preuves': 1}
- K1 complet C2-langue : 65 écart(s) {'empreinte': 64, 'preuves': 1}
- K1 budget C2 : 70 écart(s) {'assertion_mixte': 1, 'code_champ': 2, 'empreinte': 64, 'preuves': 2, 'statut': 1}
- K1 budget C2-perm : 70 écart(s) {'assertion_mixte': 1, 'code_champ': 2, 'empreinte': 64, 'preuves': 2, 'statut': 1}
- K1 budget C2-langue : 65 écart(s) {'empreinte': 64, 'preuves': 1}
- K1 budget_sans_delai C2 : 65 écart(s) {'assertion_mixte': 1, 'empreinte': 64}
- K1 budget_sans_delai C2-perm : 65 écart(s) {'assertion_mixte': 1, 'empreinte': 64}
- K1 budget_sans_delai C2-langue : 64 écart(s) {'empreinte': 64}
- K1 contraint C2 : 1216 écart(s) {'assertion_mixte': 1, 'cause': 1, 'cause_diagnostique': 4, 'code_champ': 753, 'code_seul': 10, 'complet': 1, 'complet_diagnostic': 4, 'ecartes': 1, 'empreinte': 64, 'phase': 5, 'preuves': 188, 'statut': 184}
- K1 contraint C2-perm : 1165 écart(s) {'assertion_mixte': 1, 'cause': 2, 'cause_diagnostique': 4, 'code_champ': 781, 'complet': 2, 'complet_diagnostic': 4, 'ecartes': 2, 'empreinte': 64, 'phase': 6, 'preuves': 151, 'statut': 148}
- K1 contraint C2-langue : 941 écart(s) {'cause': 2, 'cause_diagnostique': 2, 'code_champ': 584, 'complet': 2, 'complet_diagnostic': 2, 'ecartes': 2, 'empreinte': 64, 'phase': 4, 'preuves': 141, 'statut': 138}
- K4 principal C1 : {'assertions_mixtes': 0, 'assertions_modalite_titre': 0, 'documents': 64, 'fin_titre_positive': 0, 'preuves': 24946, 'preuves_appuyees_titre': 0, 'preuves_lexicales_titre': 0}
- K4 principal C2 : {'assertions_mixtes': 1, 'assertions_modalite_titre': 252, 'documents': 64, 'fin_titre_positive': 64, 'preuves': 24996, 'preuves_appuyees_titre': 530, 'preuves_lexicales_titre': 325, 'texte_analyse_different': 64}
- K4 principal C3 : {'assertions_mixtes': 0, 'assertions_modalite_titre': 0, 'documents': 64, 'fin_titre_positive': 0, 'preuves': 0, 'preuves_appuyees_titre': 0, 'preuves_lexicales_titre': 0}
- K4 principal C4 : {'assertions_mixtes': 0, 'assertions_modalite_titre': 0, 'documents': 64, 'fin_titre_positive': 0, 'preuves': 2254, 'preuves_appuyees_titre': 0, 'preuves_lexicales_titre': 0}
- K4 principal C5 : {'assertions_mixtes': 0, 'assertions_modalite_titre': 251, 'documents': 64, 'fin_titre_positive': 64, 'preuves': 0, 'preuves_appuyees_titre': 0, 'preuves_lexicales_titre': 0}
- K4 perm C2 : {'assertions_mixtes': 1, 'assertions_modalite_titre': 211, 'documents': 64, 'fin_titre_positive': 64, 'preuves': 24994, 'preuves_appuyees_titre': 544, 'preuves_lexicales_titre': 49, 'texte_analyse_different': 64}
- K4 langue C2 : {'assertions_mixtes': 0, 'assertions_modalite_titre': 149, 'documents': 64, 'fin_titre_positive': 64, 'preuves': 24994, 'preuves_appuyees_titre': 104, 'preuves_lexicales_titre': 0, 'texte_analyse_different': 64}

## Passage 2 historique (délai 30 000 ms), publié sans verdict (A4)
- avant C2 : 12126 écart(s) hors interrompus, 2 couple(s) interrompu(s) (2 par délai), 1082 écart(s) sur interrompus
- avant C2-perm : 12126 écart(s) hors interrompus, 2 couple(s) interrompu(s) (2 par délai), 1082 écart(s) sur interrompus
- avant C2-langue : 12125 écart(s) hors interrompus, 2 couple(s) interrompu(s) (2 par délai), 1084 écart(s) sur interrompus
- apres C2 : 0 écart(s) hors interrompus, 2 couple(s) interrompu(s) (2 par délai), 5 écart(s) sur interrompus
- apres C2-perm : 0 écart(s) hors interrompus, 2 couple(s) interrompu(s) (2 par délai), 5 écart(s) sur interrompus
- apres C2-langue : 0 écart(s) hors interrompus, 2 couple(s) interrompu(s) (2 par délai), 1 écart(s) sur interrompus

## Alertes (publiées, non tranchées)
- apres/budget : passage 2 historique, delai_ms=30000 : publié avec le traitement A1, sans verdict (A4)
- apres/langue_budget : passage 2 historique, delai_ms=30000 : publié avec le traitement A1, sans verdict (A4)
- apres/perm_budget : passage 2 historique, delai_ms=30000 : publié avec le traitement A1, sans verdict (A4)
- avant/budget : passage 2 historique, delai_ms=30000 : publié avec le traitement A1, sans verdict (A4)
- avant/langue_budget : passage 2 historique, delai_ms=30000 : publié avec le traitement A1, sans verdict (A4)
- avant/perm_budget : passage 2 historique, delai_ms=30000 : publié avec le traitement A1, sans verdict (A4)

Détail ligne par ligne : rapport_x0.json.
