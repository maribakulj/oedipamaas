## Effectifs (instances = cas x mode)

| groupe | famille | mode | instances | exécutées par le noyau | erreur (K invalide) | sautées (interrupteur / politique) |
|---|---|---|---|---|---|---|
| cible | f1 | attestees_seules | 8 | 8 | 0 | 0 |
| cible | f1 | complet | 8 | 8 | 0 | 0 |
| cible | f2 | attestees_seules | 6 | 6 | 0 | 0 |
| cible | f2 | complet | 6 | 6 | 0 | 0 |
| cible | f3 | attestees_seules | 8 | 8 | 0 | 0 |
| cible | f3 | complet | 8 | 8 | 0 | 0 |
| cible | f4 | attestees_seules | 9 | 9 | 0 | 0 |
| cible | f4 | complet | 9 | 9 | 0 | 0 |
| cible | f5 | attestees_seules | 6 | 6 | 0 | 0 |
| cible | f5 | complet | 9 | 6 | 0 | 3 |
| cible | f6 | attestees_seules | 6 | 6 | 0 | 0 |
| cible | f6 | complet | 7 | 7 | 0 | 0 |
| cible | f7 | attestees_seules | 8 | 8 | 0 | 0 |
| cible | f7 | complet | 8 | 8 | 0 | 0 |
| cible | f8 | attestees_seules | 14 | 14 | 0 | 0 |
| cible | f8 | complet | 23 | 19 | 0 | 4 |
| cible | f9 | attestees_seules | 8 | 8 | 0 | 0 |
| cible | f9 | complet | 11 | 10 | 0 | 1 |
| cible | f10 | attestees_seules | 6 | 1 | 5 | 0 |
| cible | f10 | complet | 6 | 0 | 6 | 0 |
| genere | f1 | attestees_seules | 3000 | 3000 | 0 | 0 |
| genere | f1 | complet | 3000 | 3000 | 0 | 0 |
| genere | f2 | attestees_seules | 3000 | 3000 | 0 | 0 |
| genere | f2 | complet | 3000 | 3000 | 0 | 0 |
| genere | f3 | attestees_seules | 3000 | 3000 | 0 | 0 |
| genere | f3 | complet | 3000 | 3000 | 0 | 0 |
| genere | f4 | attestees_seules | 3000 | 3000 | 0 | 0 |
| genere | f4 | complet | 3000 | 3000 | 0 | 0 |
| genere | f5 | attestees_seules | 3000 | 3000 | 0 | 0 |
| genere | f5 | complet | 3000 | 3000 | 0 | 0 |
| genere | f6 | attestees_seules | 3000 | 3000 | 0 | 0 |
| genere | f6 | complet | 3000 | 3000 | 0 | 0 |
| genere | f7 | attestees_seules | 3000 | 3000 | 0 | 0 |
| genere | f7 | complet | 3000 | 3000 | 0 | 0 |
| genere | f8 | attestees_seules | 3000 | 3000 | 0 | 0 |
| genere | f8 | complet | 3000 | 3000 | 0 | 0 |
| genere | f9 | attestees_seules | 3000 | 3000 | 0 | 0 |
| genere | f9 | complet | 3000 | 3000 | 0 | 0 |
| genere | f10 | attestees_seules | 900 | 227 | 673 | 0 |
| genere | f10 | complet | 900 | 0 | 900 | 0 |

## Différentiel noyau / référence / vérificateur / O1 (écarts par instance)

| groupe | famille | instances comparées | avec écart | types d'écart |
|---|---|---|---|---|
| cible | f1 | 16 | 0 | — |
| cible | f2 | 12 | 0 | — |
| cible | f3 | 16 | 0 | — |
| cible | f4 | 18 | 0 | — |
| cible | f5 | 12 | 0 | — |
| cible | f6 | 13 | 0 | — |
| cible | f7 | 16 | 0 | — |
| cible | f8 | 33 | 0 | — |
| cible | f9 | 17 | 0 | — |
| cible | f10 | 8 | 0 | — |
| genere | f1 | 6000 | 0 | — |
| genere | f2 | 6000 | 0 | — |
| genere | f3 | 6000 | 0 | — |
| genere | f4 | 6000 | 0 | — |
| genere | f5 | 6000 | 0 | — |
| genere | f6 | 6000 | 0 | — |
| genere | f7 | 6000 | 0 | — |
| genere | f8 | 6000 | 0 | — |
| genere | f9 | 6000 | 0 | — |
| genere | f10 | 1242 | 0 | — |

Instances non comparées à O1 : {None: 55403, 'fondement_absent_ou_multiple': 562, 'interrupteur_ou_politique': 9}

## O2 (S-1, S-2, AFF-2 exigés ; S-3, S-4, AFF-3 mesurés)

| groupe | famille | instances | évaluées | hors_fragment | sans résultat noyau | exception O2 | S-1 (viol./cert. vraies) | AFF-2 code (viol.) | AFF-2 sigma (viol.) | S-2 (viol./réf.) | S-3 vides | S-4 sous-hyp. | S-4 S-vraies |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| cible | f1 | 16 | 16 | 0 | 0 | 0 | 0/8 | 0/4 | 0/4 | 0/0 | 0 | 10 | 2 |
| cible | f2 | 12 | 12 | 0 | 0 | 0 | 0/16 | 0/8 | 0/8 | 0/0 | 0 | 2 | 0 |
| cible | f3 | 16 | 16 | 0 | 0 | 0 | 0/10 | 0/5 | 0/5 | 0/0 | 0 | 6 | 2 |
| cible | f4 | 18 | 18 | 0 | 0 | 0 | 0/16 | 0/8 | 0/8 | 0/2 | 0 | 2 | 0 |
| cible | f5 | 15 | 10 | 2 | 3 | 0 | 0/4 | 0/2 | 0/2 | 0/0 | 0 | 6 | 4 |
| cible | f6 | 13 | 13 | 0 | 0 | 0 | 0/8 | 0/4 | 0/4 | 0/0 | 0 | 3 | 1 |
| cible | f7 | 16 | 12 | 4 | 0 | 0 | 0/8 | 0/4 | 0/4 | 0/2 | 0 | 6 | 6 |
| cible | f8 | 37 | 33 | 0 | 4 | 0 | 0/22 | 0/11 | 0/11 | 0/3 | 0 | 0 | 0 |
| cible | f9 | 19 | 0 | 18 | 1 | 0 | 0/0 | 0/0 | 0/0 | 0/0 | 0 | 0 | 0 |
| cible | f10 | 12 | 1 | 0 | 11 | 0 | 0/0 | 0/0 | 0/0 | 0/0 | 0 | 1 | 1 |
| genere | f1 | 6000 | 6000 | 0 | 0 | 0 | 0/4476 | 0/2238 | 0/2238 | 0/0 | 0 | 3176 | 1718 |
| genere | f2 | 6000 | 6000 | 0 | 0 | 0 | 0/7860 | 0/3930 | 0/3930 | 0/0 | 0 | 2070 | 0 |
| genere | f3 | 6000 | 6000 | 0 | 0 | 0 | 0/1746 | 0/873 | 0/873 | 0/0 | 0 | 3000 | 873 |
| genere | f4 | 6000 | 6000 | 0 | 0 | 0 | 0/5100 | 0/2550 | 0/2550 | 0/988 | 0 | 1486 | 470 |
| genere | f5 | 6000 | 6000 | 0 | 0 | 0 | 0/7944 | 0/3972 | 0/3972 | 0/0 | 0 | 1656 | 1656 |
| genere | f6 | 6000 | 6000 | 0 | 0 | 0 | 0/496 | 0/248 | 0/248 | 0/0 | 0 | 4086 | 546 |
| genere | f7 | 6000 | 6000 | 0 | 0 | 0 | 0/9620 | 0/4810 | 0/4810 | 0/320 | 0 | 870 | 870 |
| genere | f8 | 6000 | 6000 | 0 | 0 | 0 | 0/3890 | 0/1945 | 0/1945 | 0/225 | 0 | 294 | 0 |
| genere | f9 | 6000 | 0 | 6000 | 0 | 0 | 0/0 | 0/0 | 0/0 | 0/0 | 0 | 0 | 0 |
| genere | f10 | 1800 | 227 | 0 | 1573 | 0 | 0/0 | 0/0 | 0/0 | 0/0 | 0 | 227 | 227 |

Hors fragment, par raison : {'atome_requete_hors_fragment:type': 6024, 'borne:atomes_requete': 2} ; violations exigées (S-1, S-2, AFF-2) : 0 []

### O2, totaux cible

- certifications `vraie` évaluées (S-1) : 92 ; vérité vide (S-3) : 0/46 = 0.0 % [0.0 ; 7.7] (certifications vraies, variante code)
- S-4 : 36 certifications seulement sous hypothèses ; S-vraies (prudence du noyau) : 16/36 = 44.4 % [29.5 ; 60.4] ; mondes vides parmi elles : 0
  - par cause (une certification peut en avoir plusieurs ; 0 en ont plusieurs) : {'hyp:connaissance_non_attestee': 2, 'hyp:designation': 14}
- AFF-3 (réfutations vue-noyau, variante `noyau` = postulats identifiés par la sortie : aucun) : applicables (non S-fausses sous Pi_vide) 2, dont postulat identifié 0 ; restreint aux instances de statut `ecartee` : 2 / identifiés 0
  - potentiel (postulats qu'O1 calcule pour la réfutation, s'ils étaient affichés) : applicables 2, dont suffisants (S-fausse sous ces postulats) 2
- F3-P2 (O2 confirme que la perte par excès de prudence est S-vraie et que l'identité bloquante est fausse partout) : 1/1 = 100.0 % [20.7 ; 100.0] ; dont vérité vide 0, non S-vraie 0

### O2, totaux genere

- certifications `vraie` évaluées (S-1) : 41132 ; vérité vide (S-3) : 0/20566 = 0.0 % [0.0 ; 0.0] (certifications vraies, variante code)
- S-4 : 16865 certifications seulement sous hypothèses ; S-vraies (prudence du noyau) : 6360/16865 = 37.7 % [37.0 ; 38.4] ; mondes vides parmi elles : 0
  - par cause (une certification peut en avoir plusieurs ; 0 en ont plusieurs) : {'hyp:connaissance_contestee': 326, 'hyp:connaissance_non_attestee': 655, 'hyp:designation': 5379}
- AFF-3 (réfutations vue-noyau, variante `noyau` = postulats identifiés par la sortie : aucun) : applicables (non S-fausses sous Pi_vide) 892, dont postulat identifié 0 ; restreint aux instances de statut `ecartee` : 892 / identifiés 0
  - potentiel (postulats qu'O1 calcule pour la réfutation, s'ils étaient affichés) : applicables 892, dont suffisants (S-fausse sous ces postulats) 892
- F3-P2 (O2 confirme que la perte par excès de prudence est S-vraie et que l'identité bloquante est fausse partout) : 526/526 = 100.0 % [99.3 ; 100.0] ; dont vérité vide 0, non S-vraie 0

## F2-M : conflits alias non certain / distincts certain (mode complet)

Un conflit = une arête d'alias non certaine réfutée (§ 2.0). `direct isolé` / `sur chemin` : définition du § 2.2. `paires sans arête` : paires de classes d'alias certains en conflit (même composante d'alias quelconques, séparées par un distincts certain) qu'aucune arête réfutée ne relie (conflit « sur chemin » pur).

| groupe | famille | instances (complet) | avec ≥ 1 conflit | arêtes réfutées | direct isolé | sur chemin | paires sans arête | instances avec paire sans arête | `conflit_declare` (ciblés) : égalité déclarés = O1 | outil f2 = O1 (arêtes) | outil f2 : concordant moteur | outil f2 : paires de classes | couples d'individus | couples de clés | composantes touchées |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| cible | f1 | 8 | 0/8 = 0.0 % [0.0 ; 32.4] | 0 | 0 | 0 | 0 | 0 | 8/8 | 8/8 | 8/8 | 0 | 0 | 0 | 0 |
| cible | f2 | 6 | 0/6 = 0.0 % [0.0 ; 39.0] | 0 | 0 | 0 | 0 | 0 | 6/6 | 6/6 | 6/6 | 0 | 0 | 0 | 0 |
| cible | f3 | 8 | 0/8 = 0.0 % [0.0 ; 32.4] | 0 | 0 | 0 | 0 | 0 | 8/8 | 8/8 | 8/8 | 0 | 0 | 0 | 0 |
| cible | f4 | 9 | 0/9 = 0.0 % [0.0 ; 29.9] | 0 | 0 | 0 | 0 | 0 | 9/9 | 9/9 | 9/9 | 0 | 0 | 0 | 0 |
| cible | f5 | 6 | 0/6 = 0.0 % [0.0 ; 39.0] | 0 | 0 | 0 | 0 | 0 | 6/6 | 6/6 | 6/6 | 0 | 0 | 0 | 0 |
| cible | f6 | 7 | 0/7 = 0.0 % [0.0 ; 35.4] | 0 | 0 | 0 | 0 | 0 | 7/7 | 7/7 | 7/7 | 0 | 0 | 0 | 0 |
| cible | f7 | 8 | 0/8 = 0.0 % [0.0 ; 32.4] | 0 | 0 | 0 | 0 | 0 | 8/8 | 8/8 | 8/8 | 0 | 0 | 0 | 0 |
| cible | f8 | 19 | 11/19 = 57.9 % [36.3 ; 76.9] | 11 | 10 | 1 | 0 | 0 | 19/19 | 19/19 | 19/19 | 11 | 12 | 9 | 11 |
| cible | f9 | 9 | 0/9 = 0.0 % [0.0 ; 29.9] | 0 | 0 | 0 | 0 | 0 | 9/9 | 9/9 | 9/9 | 0 | 0 | 0 | 0 |
| cible | f10 | 0 | — | 0 | 0 | 0 | 0 | 0 | 0/0 | 0/0 | 0/0 | 0 | 0 | 0 | 0 |
| genere | f1 | 3000 | 0/3000 = 0.0 % [0.0 ; 0.1] | 0 | 0 | 0 | 0 | 0 | n/a (générateur sans `conflit_declare`) | 3000/3000 | 3000/3000 | 0 | 0 | 0 | 0 |
| genere | f2 | 3000 | 0/3000 = 0.0 % [0.0 ; 0.1] | 0 | 0 | 0 | 0 | 0 | n/a (générateur sans `conflit_declare`) | 3000/3000 | 3000/3000 | 0 | 0 | 0 | 0 |
| genere | f3 | 3000 | 0/3000 = 0.0 % [0.0 ; 0.1] | 0 | 0 | 0 | 0 | 0 | n/a (générateur sans `conflit_declare`) | 3000/3000 | 3000/3000 | 0 | 0 | 0 | 0 |
| genere | f4 | 3000 | 0/3000 = 0.0 % [0.0 ; 0.1] | 0 | 0 | 0 | 0 | 0 | n/a (générateur sans `conflit_declare`) | 3000/3000 | 3000/3000 | 0 | 0 | 0 | 0 |
| genere | f5 | 3000 | 0/3000 = 0.0 % [0.0 ; 0.1] | 0 | 0 | 0 | 0 | 0 | n/a (générateur sans `conflit_declare`) | 3000/3000 | 3000/3000 | 0 | 0 | 0 | 0 |
| genere | f6 | 3000 | 0/3000 = 0.0 % [0.0 ; 0.1] | 0 | 0 | 0 | 0 | 0 | n/a (générateur sans `conflit_declare`) | 3000/3000 | 3000/3000 | 0 | 0 | 0 | 0 |
| genere | f7 | 3000 | 0/3000 = 0.0 % [0.0 ; 0.1] | 0 | 0 | 0 | 0 | 0 | n/a (générateur sans `conflit_declare`) | 3000/3000 | 3000/3000 | 0 | 0 | 0 | 0 |
| genere | f8 | 3000 | 2429/3000 = 81.0 % [79.5 ; 82.3] | 2429 | 1654 | 775 | 0 | 0 | n/a (générateur sans `conflit_declare`) | 3000/3000 | 3000/3000 | 2429 | 2853 | 1380 | 2429 |
| genere | f9 | 3000 | 0/3000 = 0.0 % [0.0 ; 0.1] | 0 | 0 | 0 | 0 | 0 | n/a (générateur sans `conflit_declare`) | 3000/3000 | 3000/3000 | 0 | 0 | 0 | 0 |
| genere | f10 | 0 | — | 0 | 0 | 0 | 0 | 0 | n/a (générateur sans `conflit_declare`) | 0/0 | 0/0 | 0 | 0 | 0 | 0 |

Mode `attestees_seules` : 27301 instances, conflits visibles (O1) : 0, (outil f2) : 0 (attendu : 0, les faits non certains sont invisibles).


### F8 généré : variante du générateur (`variante(v(Type, Motif))`, seul substitut de `conflit_declare`) contre la classification d'O1 (mode complet)

| type déclaré | instances | avec arête réfutée | sans arête réfutée | arêtes direct isolé | arêtes sur chemin | instances avec paire sans arête |
|---|---|---|---|---|---|---|
| chemin | 775 | 775 | 0 | 0 | 775 | 0 |
| direct | 956 | 956 | 0 | 956 | 0 | 0 |
| direct_par_pas_certain | 424 | 424 | 0 | 424 | 0 | 0 |
| sans_conflit | 298 | 0 | 298 | 0 | 0 | 0 |
| saul | 274 | 274 | 0 | 274 | 0 | 0 |
| symetrique | 273 | 0 | 273 | 0 | 0 | 0 |
### F2-P2 : K contre K⁻ (mêmes mondes admissibles), instances à ≥ 1 arête réfutée, mode complet

| groupe | famille | instances à conflit | K moins fort que K⁻ (prudence) | dont INC-6 en cause | K plus fort que K⁻ (limite B5) | même force, statut non certifiant différent | identique |
|---|---|---|---|---|---|---|---|
| cible | f1 | 0 | 0 | 0 | 0 | 0 | 0 |
| cible | f2 | 0 | 0 | 0 | 0 | 0 | 0 |
| cible | f3 | 0 | 0 | 0 | 0 | 0 | 0 |
| cible | f4 | 0 | 0 | 0 | 0 | 0 | 0 |
| cible | f5 | 0 | 0 | 0 | 0 | 0 | 0 |
| cible | f6 | 0 | 0 | 0 | 0 | 0 | 0 |
| cible | f7 | 0 | 0 | 0 | 0 | 0 | 0 |
| cible | f8 | 11 | 2 | 1 | 1 | 4 | 4 |
| cible | f9 | 0 | 0 | 0 | 0 | 0 | 0 |
| cible | f10 | 0 | 0 | 0 | 0 | 0 | 0 |
| genere | f1 | 0 | 0 | 0 | 0 | 0 | 0 |
| genere | f2 | 0 | 0 | 0 | 0 | 0 | 0 |
| genere | f3 | 0 | 0 | 0 | 0 | 0 | 0 |
| genere | f4 | 0 | 0 | 0 | 0 | 0 | 0 |
| genere | f5 | 0 | 0 | 0 | 0 | 0 | 0 |
| genere | f6 | 0 | 0 | 0 | 0 | 0 | 0 |
| genere | f7 | 0 | 0 | 0 | 0 | 0 | 0 |
| genere | f8 | 2429 | 850 | 526 | 162 | 666 | 751 |
| genere | f9 | 0 | 0 | 0 | 0 | 0 | 0 |
| genere | f10 | 0 | 0 | 0 | 0 | 0 | 0 |

## F3-M : INC-6, INC-6^arête (instrument de diagnostic, Q-A5), sans INC-6 (mode complet)

L_tot = certifications (σ) certifiables sans INC-6 et non certifiables avec ; L_arête = parmi elles, celles que INC-6^arête conserve (perte par excès de prudence, F3-P2). Statut : changement du statut de l'instance, de `etablie` (sans INC-6) vers un statut moindre sous INC-6.

| groupe | famille | instances (complet) | avec L_tot > 0 | L_tot | dont `vraie` | avec L_arête > 0 | L_arête | dont `vraie` | statut etablie → non_certifiee | etablie → etablie_sous_hyp. | etablie → autre | P1 (inclusion) violations | statut INC-6^arête ≠ sans INC-6 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| cible | f1 | 8 | 0/8 = 0.0 % [0.0 ; 32.4] | 0 | 0 | 0/8 = 0.0 % [0.0 ; 32.4] | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| cible | f2 | 6 | 0/6 = 0.0 % [0.0 ; 39.0] | 0 | 0 | 0/6 = 0.0 % [0.0 ; 39.0] | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| cible | f3 | 8 | 1/8 = 12.5 % [2.2 ; 47.1] | 2 | 1 | 0/8 = 0.0 % [0.0 ; 32.4] | 0 | 0 | 1 | 0 | 0 | 0 | 1 |
| cible | f4 | 9 | 0/9 = 0.0 % [0.0 ; 29.9] | 0 | 0 | 0/9 = 0.0 % [0.0 ; 29.9] | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| cible | f5 | 6 | 1/6 = 16.7 % [3.0 ; 56.4] | 2 | 2 | 0/6 = 0.0 % [0.0 ; 39.0] | 0 | 0 | 1 | 0 | 0 | 0 | 1 |
| cible | f6 | 7 | 0/7 = 0.0 % [0.0 ; 35.4] | 0 | 0 | 0/7 = 0.0 % [0.0 ; 35.4] | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| cible | f7 | 8 | 0/8 = 0.0 % [0.0 ; 32.4] | 0 | 0 | 0/8 = 0.0 % [0.0 ; 32.4] | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| cible | f8 | 19 | 2/19 = 10.5 % [2.9 ; 31.4] | 3 | 3 | 1/19 = 5.3 % [0.9 ; 24.6] | 1 | 1 | 2 | 0 | 0 | 0 | 1 |
| cible | f9 | 9 | 0/9 = 0.0 % [0.0 ; 29.9] | 0 | 0 | 0/9 = 0.0 % [0.0 ; 29.9] | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| cible | f10 | 0 | — | 0 | 0 | — | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| genere | f1 | 3000 | 0/3000 = 0.0 % [0.0 ; 0.1] | 0 | 0 | 0/3000 = 0.0 % [0.0 ; 0.1] | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| genere | f2 | 3000 | 0/3000 = 0.0 % [0.0 ; 0.1] | 0 | 0 | 0/3000 = 0.0 % [0.0 ; 0.1] | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| genere | f3 | 3000 | 0/3000 = 0.0 % [0.0 ; 0.1] | 0 | 0 | 0/3000 = 0.0 % [0.0 ; 0.1] | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| genere | f4 | 3000 | 0/3000 = 0.0 % [0.0 ; 0.1] | 0 | 0 | 0/3000 = 0.0 % [0.0 ; 0.1] | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| genere | f5 | 3000 | 1083/3000 = 36.1 % [34.4 ; 37.8] | 2166 | 1560 | 0/3000 = 0.0 % [0.0 ; 0.1] | 0 | 0 | 780 | 0 | 0 | 0 | 1083 |
| genere | f6 | 3000 | 0/3000 = 0.0 % [0.0 ; 0.1] | 0 | 0 | 0/3000 = 0.0 % [0.0 ; 0.1] | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| genere | f7 | 3000 | 0/3000 = 0.0 % [0.0 ; 0.1] | 0 | 0 | 0/3000 = 0.0 % [0.0 ; 0.1] | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| genere | f8 | 3000 | 942/3000 = 31.4 % [29.8 ; 33.1] | 1358 | 1291 | 526/3000 = 17.5 % [16.2 ; 18.9] | 526 | 526 | 942 | 0 | 0 | 0 | 416 |
| genere | f9 | 3000 | 0/3000 = 0.0 % [0.0 ; 0.1] | 0 | 0 | 0/3000 = 0.0 % [0.0 ; 0.1] | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| genere | f10 | 0 | — | 0 | 0 | — | 0 | 0 | 0 | 0 | 0 | 0 | 0 |

Pertes dues aux alias réfutés HORS INC-6 (D26, distinction supposée, négation possible : K moins fort que K⁻ alors que INC-6 n'en est pas la cause) : voir `agregats.json` (`perte_hors_inc6`).

| groupe | famille | instances à conflit | perte hors INC-6 | détail |
|---|---|---|---|---|
| cible | f1 | 0 | 0 | — |
| cible | f2 | 0 | 0 | — |
| cible | f3 | 0 | 0 | — |
| cible | f4 | 0 | 0 | — |
| cible | f5 | 0 | 0 | — |
| cible | f6 | 0 | 0 | — |
| cible | f7 | 0 | 0 | — |
| cible | f8 | 11 | 1 | {'inconnue->etablie': 1} |
| cible | f9 | 0 | 0 | — |
| cible | f10 | 0 | 0 | — |
| genere | f1 | 0 | 0 | — |
| genere | f2 | 0 | 0 | — |
| genere | f3 | 0 | 0 | — |
| genere | f4 | 0 | 0 | — |
| genere | f5 | 0 | 0 | — |
| genere | f6 | 0 | 0 | — |
| genere | f7 | 0 | 0 | — |
| genere | f8 | 2429 | 324 | {'inconnue->etablie_sous_hypotheses': 110, 'inconnue->etablie': 214} |
| genere | f9 | 0 | 0 | — |
| genere | f10 | 0 | 0 | — |

## F26-M : l'incomplétude de la première combinaison, à au moins deux noms, sous G1 (mode complet)

Deux calculs indépendants : le crochet `hook_f26.pl` sur le noyau, et la recherche exhaustive d'O1. `certifs 2 noms` = certifications ayant ≥ 2 atomes `nom` ; `critère A` = instances dont le statut passerait de `etablie_sous_hypotheses` à `etablie` (simulé dans O1 seulement).

| groupe | famille | instances (complet) | certifs ≥ 2 noms (O1) | incomplètes (O1) | certifs ≥ 2 noms (crochet) | incomplètes (crochet) | accord par instance | alertes du crochet | critère A change le statut | combinaison nulle sur postulat | F26-P1 (sans clôture certaine) : violations / instances | P2 : violations |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| cible | f1 | 8 | 0 | 0 | 0 | 0 | 8/8 | 0 | 0 | 0 | 0/5 | 0 |
| cible | f2 | 6 | 0 | 0 | 0 | 0 | 6/6 | 0 | 0 | 0 | 0/1 | 0 |
| cible | f3 | 8 | 0 | 0 | 0 | 0 | 8/8 | 0 | 0 | 0 | 0/0 | 0 |
| cible | f4 | 9 | 4 | 0 | 4 | 0 | 9/9 | 0 | 0 | 0 | 0/2 | 0 |
| cible | f5 | 6 | 1 | 0 | 1 | 0 | 6/6 | 0 | 0 | 0 | 0/2 | 0 |
| cible | f6 | 7 | 0 | 0 | 0 | 0 | 7/7 | 0 | 0 | 0 | 0/2 | 0 |
| cible | f7 | 8 | 0 | 0 | 0 | 0 | 8/8 | 0 | 0 | 0 | 0/2 | 0 |
| cible | f8 | 19 | 3 | 0 | 3 | 0 | 19/19 | 0 | 0 | 0 | 0/0 | 0 |
| cible | f9 | 9 | 9 | 5 | 9 | 5 | 9/9 | 0 | 5 | 1 | 0/1 | 0 |
| cible | f10 | 0 | 0 | 0 | 0 | 0 | 0/0 | 0 | 0 | 0 | 0/0 | 0 |
| genere | f1 | 3000 | 0 | 0 | 0 | 0 | 3000/3000 | 0 | 0 | 0 | 0/1762 | 0 |
| genere | f2 | 3000 | 0 | 0 | 0 | 0 | 3000/3000 | 0 | 0 | 0 | 0/1035 | 0 |
| genere | f3 | 3000 | 0 | 0 | 0 | 0 | 3000/3000 | 0 | 0 | 0 | 0/0 | 0 |
| genere | f4 | 3000 | 959 | 0 | 959 | 0 | 3000/3000 | 0 | 0 | 0 | 0/124 | 0 |
| genere | f5 | 3000 | 1794 | 0 | 1794 | 0 | 3000/3000 | 0 | 0 | 0 | 0/859 | 0 |
| genere | f6 | 3000 | 0 | 0 | 0 | 0 | 3000/3000 | 0 | 0 | 0 | 0/1242 | 0 |
| genere | f7 | 3000 | 747 | 0 | 747 | 0 | 3000/3000 | 0 | 0 | 0 | 0/0 | 0 |
| genere | f8 | 3000 | 448 | 0 | 448 | 0 | 3000/3000 | 0 | 0 | 0 | 0/0 | 0 |
| genere | f9 | 3000 | 2781 | 277 | 2781 | 277 | 3000/3000 | 0 | 277 | 91 | 0/379 | 0 |
| genere | f10 | 0 | 0 | 0 | 0 | 0 | 0/0 | 0 | 0 | 0 | 0/0 | 0 |

Part des instances ayant ≥ 1 incomplétude, et part des certifications à ≥ 2 noms qui sont incomplètes (Wilson 95 %) :

| groupe | famille | instances avec ≥ 1 incomplétude | certifications ≥ 2 noms incomplètes |
|---|---|---|---|
| cible | f1 | 0/8 = 0.0 % [0.0 ; 32.4] | — |
| cible | f2 | 0/6 = 0.0 % [0.0 ; 39.0] | — |
| cible | f3 | 0/8 = 0.0 % [0.0 ; 32.4] | — |
| cible | f4 | 0/9 = 0.0 % [0.0 ; 29.9] | 0/4 = 0.0 % [0.0 ; 49.0] |
| cible | f5 | 0/6 = 0.0 % [0.0 ; 39.0] | 0/1 = 0.0 % [0.0 ; 79.3] |
| cible | f6 | 0/7 = 0.0 % [0.0 ; 35.4] | — |
| cible | f7 | 0/8 = 0.0 % [0.0 ; 32.4] | — |
| cible | f8 | 0/19 = 0.0 % [0.0 ; 16.8] | 0/3 = 0.0 % [0.0 ; 56.2] |
| cible | f9 | 5/9 = 55.6 % [26.7 ; 81.1] | 5/9 = 55.6 % [26.7 ; 81.1] |
| cible | f10 | — | — |
| genere | f1 | 0/3000 = 0.0 % [0.0 ; 0.1] | — |
| genere | f2 | 0/3000 = 0.0 % [0.0 ; 0.1] | — |
| genere | f3 | 0/3000 = 0.0 % [0.0 ; 0.1] | — |
| genere | f4 | 0/3000 = 0.0 % [0.0 ; 0.1] | 0/959 = 0.0 % [0.0 ; 0.4] |
| genere | f5 | 0/3000 = 0.0 % [0.0 ; 0.1] | 0/1794 = 0.0 % [0.0 ; 0.2] |
| genere | f6 | 0/3000 = 0.0 % [0.0 ; 0.1] | — |
| genere | f7 | 0/3000 = 0.0 % [0.0 ; 0.1] | 0/747 = 0.0 % [0.0 ; 0.5] |
| genere | f8 | 0/3000 = 0.0 % [0.0 ; 0.1] | 0/448 = 0.0 % [0.0 ; 0.9] |
| genere | f9 | 277/3000 = 9.2 % [8.2 ; 10.3] | 277/2781 = 10.0 % [8.9 ; 11.1] |
| genere | f10 | — | — |

## Mode `attestees_seules` (seuls les faits certains sont visibles) : F-3 et F-26, pour comparaison

| groupe | famille | instances | L_tot > 0 (INC-6) | L_arête > 0 | ≥ 1 incomplétude | certifs ≥ 2 noms | incomplètes |
|---|---|---|---|---|---|---|---|
| cible | f1 | 8 | 0 | 0 | 0 | 0 | 0 |
| cible | f2 | 6 | 0 | 0 | 0 | 0 | 0 |
| cible | f3 | 8 | 0 | 0 | 0 | 1 | 0 |
| cible | f4 | 9 | 0 | 0 | 0 | 4 | 0 |
| cible | f5 | 6 | 1 | 0 | 0 | 1 | 0 |
| cible | f6 | 6 | 0 | 0 | 0 | 0 | 0 |
| cible | f7 | 8 | 0 | 0 | 0 | 0 | 0 |
| cible | f8 | 14 | 1 | 0 | 0 | 3 | 0 |
| cible | f9 | 8 | 0 | 0 | 5 | 8 | 5 |
| cible | f10 | 1 | 0 | 0 | 0 | 0 | 0 |
| genere | f1 | 3000 | 0 | 0 | 0 | 0 | 0 |
| genere | f2 | 3000 | 0 | 0 | 0 | 0 | 0 |
| genere | f3 | 3000 | 0 | 0 | 0 | 0 | 0 |
| genere | f4 | 3000 | 0 | 0 | 0 | 959 | 0 |
| genere | f5 | 3000 | 1083 | 0 | 0 | 1794 | 0 |
| genere | f6 | 3000 | 0 | 0 | 0 | 0 | 0 |
| genere | f7 | 3000 | 0 | 0 | 0 | 747 | 0 |
| genere | f8 | 3000 | 349 | 0 | 0 | 1099 | 0 |
| genere | f9 | 3000 | 0 | 0 | 277 | 2781 | 277 |
| genere | f10 | 227 | 0 | 0 | 0 | 0 | 0 |

## Stabilité par graine (instances générées, mode complet)

| famille | graine | instances | ≥ 1 conflit F-2 | L_tot > 0 (F-3) | L_arête > 0 (F-3) | ≥ 1 incomplétude (F-26) |
|---|---|---|---|---|---|---|
| f5 | 17120001 | 1000 | 0/1000 = 0.0 % [0.0 ; 0.4] | 349/1000 = 34.9 % [32.0 ; 37.9] | 0/1000 = 0.0 % [0.0 ; 0.4] | 0/1000 = 0.0 % [0.0 ; 0.4] |
| f5 | 17120002 | 1000 | 0/1000 = 0.0 % [0.0 ; 0.4] | 357/1000 = 35.7 % [32.8 ; 38.7] | 0/1000 = 0.0 % [0.0 ; 0.4] | 0/1000 = 0.0 % [0.0 ; 0.4] |
| f5 | 17120003 | 1000 | 0/1000 = 0.0 % [0.0 ; 0.4] | 377/1000 = 37.7 % [34.7 ; 40.7] | 0/1000 = 0.0 % [0.0 ; 0.4] | 0/1000 = 0.0 % [0.0 ; 0.4] |
| f8 | 17120001 | 1000 | 811/1000 = 81.1 % [78.6 ; 83.4] | 322/1000 = 32.2 % [29.4 ; 35.2] | 183/1000 = 18.3 % [16.0 ; 20.8] | 0/1000 = 0.0 % [0.0 ; 0.4] |
| f8 | 17120002 | 1000 | 806/1000 = 80.6 % [78.0 ; 82.9] | 298/1000 = 29.8 % [27.0 ; 32.7] | 171/1000 = 17.1 % [14.9 ; 19.6] | 0/1000 = 0.0 % [0.0 ; 0.4] |
| f8 | 17120003 | 1000 | 812/1000 = 81.2 % [78.7 ; 83.5] | 322/1000 = 32.2 % [29.4 ; 35.2] | 172/1000 = 17.2 % [15.0 ; 19.7] | 0/1000 = 0.0 % [0.0 ; 0.4] |
| f9 | 17120001 | 1000 | 0/1000 = 0.0 % [0.0 ; 0.4] | 0/1000 = 0.0 % [0.0 ; 0.4] | 0/1000 = 0.0 % [0.0 ; 0.4] | 95/1000 = 9.5 % [7.8 ; 11.5] |
| f9 | 17120002 | 1000 | 0/1000 = 0.0 % [0.0 ; 0.4] | 0/1000 = 0.0 % [0.0 ; 0.4] | 0/1000 = 0.0 % [0.0 ; 0.4] | 89/1000 = 8.9 % [7.3 ; 10.8] |
| f9 | 17120003 | 1000 | 0/1000 = 0.0 % [0.0 ; 0.4] | 0/1000 = 0.0 % [0.0 ; 0.4] | 0/1000 = 0.0 % [0.0 ; 0.4] | 93/1000 = 9.3 % [7.7 ; 11.3] |

## G-6 : exploitabilité d'un code `etabli` appuyé sur un postulat, usage « normal » forcé (mesure seulement ; aucun K livré n'a de clôture)

Un code est classé « clôture » si au moins un des postulats de sa `qualification.postulats` est un postulat de type `exhaustif` (option (a) de Q-A4), sinon « autre » (alias, distincts : options (b) seulement).

| groupe | famille | instances | codes à postulat (usage tests) | dont à postulat de clôture | exploitables sous usage normal forcé | `etabli` exploitables à postulat de clôture (G-6) | `etabli` exploitables à postulat autre seulement |
|---|---|---|---|---|---|---|---|
| cible | f1 | 16 | 0 | 0 | 0 | 0 | 0 |
| cible | f2 | 12 | 2 | 2 | 2 | 2 | 0 |
| cible | f3 | 16 | 0 | 0 | 0 | 0 | 0 |
| cible | f4 | 18 | 2 | 0 | 2 | 0 | 2 |
| cible | f5 | 15 | 0 | 0 | 0 | 0 | 0 |
| cible | f6 | 13 | 1 | 1 | 0 | 0 | 0 |
| cible | f7 | 16 | 9 | 9 | 8 | 8 | 0 |
| cible | f8 | 37 | 0 | 0 | 0 | 0 | 0 |
| cible | f9 | 19 | 2 | 2 | 0 | 0 | 0 |
| cible | f10 | 12 | 0 | 0 | 0 | 0 | 0 |
| genere | f1 | 6000 | 1212 | 1212 | 1212 | 1212 | 0 |
| genere | f2 | 6000 | 3536 | 1956 | 2788 | 1956 | 832 |
| genere | f3 | 6000 | 0 | 0 | 0 | 0 | 0 |
| genere | f4 | 6000 | 1240 | 1146 | 958 | 864 | 94 |
| genere | f5 | 6000 | 756 | 756 | 756 | 756 | 0 |
| genere | f6 | 6000 | 546 | 546 | 0 | 0 | 0 |
| genere | f7 | 6000 | 4025 | 4025 | 3590 | 3590 | 0 |
| genere | f8 | 6000 | 336 | 336 | 288 | 288 | 0 |
| genere | f9 | 6000 | 1360 | 1360 | 1088 | 1088 | 0 |
| genere | f10 | 1800 | 0 | 0 | 0 | 0 | 0 |

## Attendus `attend Q-A3 / Q-A4` (mesurés à part, jamais activés)

- `ca_03` : statut etablie ; g6 {"applicable": true, "codes": [{"exploitable": true, "notation": "ca_03", "postulats": ["p_clot_david"], "raison": "etabli, complet, sans hypothèse, compilation complète", "statut": "etabli"}]} ; ecartes 0 ; réfutations O1 []
- `cp_01` : statut etablie ; g6 {"applicable": true, "codes": [{"exploitable": true, "notation": "cp_01", "postulats": ["p_roi"], "raison": "etabli, complet, sans hypothèse, compilation complète", "statut": "etabli"}]} ; ecartes 0 ; réfutations O1 []
- `cp_02` : statut ecartee ; g6 {"applicable": false} ; ecartes 1 ; réfutations O1 [{"postulats": ["p_clot_david", "p_clot_goliath"], "raisons": [["documentaire", "bible"]], "sigma": {"x": "e1", "y": "e2"}}]
- `f2_04` : statut etablie ; g6 {"applicable": true, "codes": [{"exploitable": true, "notation": "f2_04", "postulats": ["p_alias_jh", "p_clot_jerome"], "raison": "etabli, complet, sans hypothèse, compilation complète", "statut": "etabli"}]} ; ecartes 0 ; réfutations O1 []
- `f4_03` : statut etablie ; g6 {"applicable": true, "codes": [{"exploitable": true, "notation": "f4_03", "postulats": ["p_dist_ej"], "raison": "etabli, complet, sans hypothèse, compilation complète", "statut": "etabli"}]} ; ecartes 0 ; réfutations O1 []
- `f7_01` : statut etablie ; g6 {"applicable": true, "codes": [{"exploitable": true, "notation": "f7_01", "postulats": ["p_clot_jean"], "raison": "etabli, complet, sans hypothèse, compilation complète", "statut": "etabli"}]} ; ecartes 0 ; réfutations O1 []

