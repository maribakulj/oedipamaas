# Décision Q1 : l'exhaustivité des inventaires de sens (préparée le 14/12)

Rappel (NOYAU_0_4.md, arbitrages du 06/12) : le mécanisme d'exhaustivité est implémenté sous deux formes.
- **Option A** : une relation `exhaustivite` par mot.
- **Option B** : une règle par ressource et par périmètre, qualifiée comme la règle de passage.

Aucune des deux n'est attestée. Sans attestation, une conclusion lexicale porte l'hypothèse `inventaire_non_exhaustif` (`sens_inventorie`). Restent à la propriétaire **le seuil et le relecteur humain nommé** qui attesterait l'exhaustivité.

Ce document chiffre l'effet de cette attestation sur c5. Une mesure du 14/12 change la question : elle montre que la justesse des codes ainsi certifiés est bornée par la compilation des définitions Iconclass, et non par l'exhaustivité.

Données et scripts : `/home/user/donnees/bancs_phase1/v3/decision_q1_exhaustivite/` (`scripts/analyser_q1.py`, `resultats_q1.json`). La précision vient de l'échantillon adjugé `precision_codage_libre/` (moteur 6c9eadb, K iconclass_04).

## 1. Ce que l'attestation changerait (mesuré)

Un code devient certifiable si l'une de ses preuves n'a pour seule hypothèse que `inventaire_non_exhaustif`. Une requête dont la compilation n'est que partielle ne donne jamais un code exploitable : le code reste « candidat ». Seules les requêtes entièrement compilées comptent donc.

| | fr | en |
|---|---|---|
| codes conditionnels en c5 | 69 808 | 18 714 |
| dont certifiables par la seule exhaustivité | 9 | 1 935 |
| dont à requête entièrement compilée (seraient certifiés) | 1 | 972 |

- **En français**, l'attestation ne change presque rien. Les preuves françaises portent aussi `lecture_sens` ou `connaissance_non_attestee` : le défaut d'inventaire et d'alignement (E1, diagnostic X7.1) domine.
- **En anglais**, 972 codes deviendraient certifiés, dont 544 à requête d'un seul type et 408 à requête en union (`ou`).

## 2. Justesse de ces codes (observée, échantillon adjugé, anglais, strate S1)

| forme de la requête compilée | justes / jugés | précision | IC 95 % (Wilson) |
|---|---|---|---|
| un seul type | 11 / 15 | 73 % | 48–89 |
| union `ou` | 2 / 7 | 29 % | 8–64 |
| ensemble des requêtes entièrement compilées | 13 / 22 | 59 % | 39–77 |
| requêtes partielles (non certifiées) | 4 / 18 | 22 % | 9–45 |

**Observé.** Sur ces codes, une attestation d'exhaustivité produirait des codes certifiés faux environ 4 fois sur 10.

## 3. Pourquoi : la compilation, non le noyau

La certification est valide **relativement à K et à la requête compilée**. Elle le reste ici : le vérificateur accepte les preuves. Les erreurs viennent de requêtes plus faibles que le sens de la notation.

1. **« and » lu comme une union de classes** (règle de FONDEMENTS.md, § des formes : « , » et « and » font une union de classes, avec l'exemple « hearth and stove »).
   - Cette lecture est juste pour les énumérations d'objets.
   - Elle est fausse pour les intitulés relationnels :
     - 73C9 « Christ and prayer » devient `ou(christ, prayer)` : une prière de saint Benoît suffit ;
     - 24C216 « Mercury and his children » devient `ou(mercury, child)` ;
     - 42B741 « father and child(ren), man and child(ren) » devient `ou(father, child, man, child)`.
2. **Une partie de l'intitulé est perdue alors que le statut reste `compilee`.**
   - 11D3281 « Christ as woman » est compilé en anglais en `type(woman)`, alors que le français donne `et(femme, christ, relation en)`.
   - 71F2 « Judges 6-12 » (le livre biblique) est compilé en `type(judge)`.
3. **Erreurs de sens ou de lecture** (minoritaires ici) : « enemy » seulement évoqué, une bouche cachée par l'éventail.

Les points 1 et 2 sont des défauts de fidélité de la compilation. Une requête `compilee` est censée valoir condition suffisante pour la notation ; pour ces intitulés, elle ne l'est pas.

## 4. Options pour la propriétaire

| option | effet attendu | remarque |
|---|---|---|
| **(a)** ne rien attester (statu quo) | aucun code certifié en c5 ; rien ne change | aucun risque nouveau ; le levier reste fermé |
| **(b)** attester l'exhaustivité des noms anglais de WordNet (règle B), seuil et relecteur à désigner | 972 codes en certifiés, d'une précision observée de 59 % | « certifié » cesserait de signifier « juste » pour 4 codes sur 10 ; **déconseillé en l'état** |
| **(c)** comme (b), mais en restreignant la certification aux requêtes d'un seul type | 544 codes, précision observée 73 % (n = 15) | réduit l'erreur sans la supprimer ; restriction arbitraire tant que la compilation n'est pas qualifiée |
| **(d)** d'abord qualifier et corriger la compilation, puis revenir à Q1 avec une mesure : distinguer les « and » relationnels des énumérations, et marquer `partielle` toute perte d'une partie de l'intitulé | retardé ; la précision des codes certifiables est à mesurer après la correction | **recommandé**. Cela touche une règle de FONDEMENTS.md, d'où la question Q1-bis ci-dessous |

**Q1-bis (arbitrage nouveau).** La règle « "and" = union de classes » de FONDEMENTS.md doit-elle être restreinte aux énumérations d'objets ? Les intitulés relationnels (personnage et action, « X and his Y », « X as Y ») deviendraient alors des conjonctions, ou seraient marqués `partielle` tant qu'aucune règle sûre ne les compile.
- Effet attendu : moins de codes conclus (rappel en baisse) et une précision plus haute des codes restants.
- Ces deux effets sont à mesurer sur c5 avant toute fusion.

## 5. Limites

- Développement seulement.
- Les effectifs sont petits : 22 codes jugés parmi ceux qui seraient certifiés.
- Annotateurs agents.
- La forme de la requête est lue dans `requetes_index.pl` de la base de développement.
- L'effet (b) ne compte que les preuves déjà émises en c5. Il suppose que l'attestation ne change pas l'exploration, ce qui est attendu : elle retire une hypothèse sans en ajouter.

## Décision de la propriétaire (14/12)

Option (d) retenue, avec le principe de révision de Q1-bis. Aucune attestation générale d'exhaustivité à ce stade ; Q1 sera
repris après la qualification de la compilation, par une étude des conditions où une déclaration d'exhaustivité est
scientifiquement défendable, de son périmètre et de ses limites. La simulation de ce document est conservée comme
contre-épreuve diagnostique. La règle d'union n'est pas remplacée par une règle générale de conjonction : les fonctions
de la coordination dans Iconclass sont étudiées d'abord (chantier A, `docs/BILAN_NOYAU_0_4.md`, D-2). Ne pas généraliser
les résultats obtenus sur les 22 codes jugés.
