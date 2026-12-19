# Mesure 2 des lots D0-b et D-r sur le banc R (développement) : état APRÈS = f4af39c4 (amendement 2)

Rôle : python-engineer (Sonnet). Date : 19/12/2026. Mêmes scripts, protocole et budget que la mesure 1
(`../RESULTATS.md`, non modifiée). Aucun fichier du moteur, des tests, de l'étalon ni de la base n'a été modifié. Aucun fichier scellé ouvert.

## 0. Résultat en bref

| Critère | Verdict |
|---|---|
| **X1 / A6** : 0 code >= `conditionnel` en C4 et C8 à ancrage requis | **NON ATTEINT, mais presque** : 9 codes dans 1 document sur 64 (`monnaie-dictateur-F7.en`), identiques en C4, C8-cartel, C8-savant, C8-strict. Mesure 1 : 99 codes / 4 documents ; avant : 2 033 / 62. |
| C1/C2 : identité avant/après | **64/64** et **64/64** identiques, avec la seule exclusion d'environnement `versions.reglages.index_perime` (comme en mesure 1). |
| X2 en C1 contre l'étalon | **Inchangé** : identique avant = après, au chiffre près. |
| Proxy « description lue comme notice » (hors critère) | Rappel 0,507 -> **0,068** (mesure 1 : 0,242). |

## 1. Objets mesurés (empreintes)

- AVANT : `/home/user/wt-r-avant`, `ec1dec2b9107d4d82e6491bee5ec6a66c5aa2d4f`, propre. Code inchangé (sha256 de `interpretation.pl`, `oedipamaas.pl`, `protocole.pl`, `commande.pl` identiques à la mesure 1 : `c418b0df…`, `7c5877ac…`, `7d148115…`, `18c4f46b…`). **Sorties réutilisées** de la mesure 1 (copiées dans `sorties/avant/brut/`), leurs sha256 sont identiques à ceux consignés en mesure 1 (liste § 6). Base, entrées et banc : empreintes identiques.
- APRÈS : `/home/user/wt-r-impl`, `f4af39c4965162f5fc638c44ad38834665eb12f3`, propre (0 modification). sha256 : `interpretation.pl` `59cf17d3…1991` (mesure 1 : `3a66ee26…`), `oedipamaas.pl` `b7f6a50d…` , `protocole.pl` `c7df3c55…`, `commande.pl` `18c4f46b…` (inchangés depuis la mesure 1), `marqueurs_recit.pl` `cd6ca62a…`. Protocole 1.5.
- Base : `/home/user/brouillons/r-tests/base`, les 32 fichiers vérifiés identiques après les lancements (`sorties/base_avant_lancement.sha256`, sha256 `d922620f…f56601ca…`, 32/32 OK). Surcouche `sorties/apres/base_lecture` (liens + copie des `requetes_index.qlf*`). Index périmé accepté (`OEDIPAMAAS_INDEX_PERIME=accepter`), toujours signalé dans `versions.reglages.index_perime`.
- Entrées (8 configurations, `entrees/docs/`), banc `cas_v1_1_developpement.jsonl` (`28313194…`), étalon `etalon_gele_developpement.jsonl` (`1ca215a5…`) : copies identiques à la mesure 1 (sha256 vérifiés).
- Budget et délai : `--budget 300000 --delai-ms 3600000`, `ulimit -v 7300000`, mêmes variables d'environnement. Aucun document interrompu (`incomplets` = 0), 0 erreur côté APRÈS.
- Scripts (`scripts/`) : `analyser.py`, `construire_entrees.py`, `diag_assertions.pl` identiques à la mesure 1 ; `lancer.sh` : seule la ligne `R=` change (nouveau dossier de sortie). 
- Durées APRÈS : C1 492 s, C2 451 s, les autres 36 à 133 s.

## 2. X1 (A6) : codes >= conditionnel (statuts : etabli, etablissable, candidat, conditionnel, conditionnel_par_derivation)

| Config. | AVANT (codes / docs) | APRÈS mesure 1 (94d37788) | **APRÈS f4af39c4 (codes / docs)** | Critère (=0) |
|---|---|---|---|---|
| C4 (notice) | 2 033 / 62 | 99 / 4 | **9 / 1** | non atteint |
| C8 cartel | 2 033 / 62 | 99 / 4 | **9 / 1** | non atteint |
| C8 savant | 2 033 / 62 | 99 / 4 | **9 / 1** | non atteint |
| C8 inconnu strict | refusé en 1.4 (64 `options.strict`) ; équivalent 1.4 : 2 033 / 62 | 99 / 4 | **9 / 1** | non atteint |
| C8 inconnu non strict (témoin) | 2 033 / 62 | 2 033 / 62 | 2 033 / 62 (inchangé, 64/64 identique) | sans critère |
| (info) C1 / C2 | 12 601 / 64 | 12 601 / 64 | 12 601 / 64 | — |
| (info) P1-notice (proxy) | 12 601 / 64 | 6 377 / 59 | **2 274 / 33** | — |

- Tous statuts, C4/C8 : 9 codes >= cond. et aucun autre code (2 045 avant). `lecture` conforme : C4/C8 `ancrage` = `requis` (64/64), C8-strict `{"ancrage":"requis","genre":"inconnu","strict":true}`, témoin `par_construction`, C1/C2 `par_construction`. Manifeste C4 : `documents_par_ancrage` = `{requis: 64, par_construction: 0}`.
- Les 9 codes sont les mêmes (code par code, 64/64 documents) en C4, C8-cartel, C8-savant, C8-strict ; tous au statut `conditionnel` : `11Q611`, `45E`, `45E1`, `46A54`, `48C514`, `49E3949`, `98B(AUGUSTUS)`, `98B(AUGUSTUS)4`, `98B(AUGUSTUS)9`.
- Les 4 documents en échec de la mesure 1 (`salome-tete-F1.en`, `bethsabee-bain-F3.fr/.en`, `noces-cana-F3.en`) passent à 0 code. **Un document nouveau échoue** : `monnaie-dictateur-F7.en`, sujet déclaré « Roman silver denarius, portrait of Augustus. », qui avait 0 code >= cond. en mesure 1.
- Cause mécanique (`analyse/diag_assertions_C4_monnaie_en.txt`, `assertions_de_figure/3`, lecture seule) : `portee(e_1_5, represente)` pour « portrait » (e_1_5), « denarius » (e_1_3, coréférent, `represente`) et « Augustus » (e_1_7 `represente`, relation `of` r_1_7, `represente`) ; « silver », « Roman » restent `non_ancre`. Je ne tranche pas si ce texte est « sans ancrage » au sens de A6 : « portrait of X » est un nom de représentation. Le critère fixé d'avance est un décompte de 0 codes ; il vaut 9. À examiner par l'orchestrateur (spécification muette, à mon sens, sur « portrait de » dans un sujet déclaré : je ne sais pas si l'ancrage est voulu).
- 63 documents sur 64 (98 %) sans code >= conditionnel (mesure 1 : 60 ; avant : 2).

## 3. Identité C1/C2 avant/après

Hors champs exclus du contrat (`protocole`, `versions.regles`, `couts_ms`, `lecture`, `versions.marqueurs_recit`) et hors `versions.reglages.index_perime` (exclusion d'environnement hors contrat : le texte « accepté malgré : … » liste les fichiers modifiés par rapport à l'index, il dépend du worktree et non de la lecture ; à valider, comme en mesure 1).

| Config. | Documents | Identiques (exclusions du contrat seules) | Identiques (avec l'exclusion d'environnement) |
|---|---|---|---|
| C1 | 64 | 0 | **64** |
| C2 | 64 | 0 | **64** |

Aucun écart restant. Les assertions de C1 sous le code f4af39c4 : portées `represente` x 1 792, `oeuvre` x 8, `source` x 0 ; aucun `cite(` (`analyse/diag_assertions_C1_apres.txt`) ; identique à la mesure 1 : aucune des 64 descriptions ne contient de marqueur de M (D-r non exercé par ce banc).
Réserve : sur une base reconstruite par le code APRÈS, l'identité serait à l'octet près ; non reconstruite (hors périmètre).

## 4. X2 (R4) : précision et rappel en C1 contre l'étalon (micro, 64 lignes, filtre >= conditionnel ; outils inchangés)

| Config., côté | Codes | Corrects | Jugés | Précision stricte | Précision sur jugés | Bases retrouvées / bases | Rappel | Rappel thèmes | Interdits |
|---|---|---|---|---|---|---|---|---|---|
| C1 avant | 12 601 | 249 | 12 591 | 0,0198 | 0,7781 | 157 / 310 | 0,5065 | 0,1827 | 21 |
| C1 après | 12 601 | 249 | 12 591 | 0,0198 | 0,7781 | 157 / 310 | 0,5065 | 0,1827 | 21 |
| C2 avant = après | 12 601 | 249 | 12 591 | 0,0198 | 0,7781 | 157 / 310 | 0,5065 | 0,1827 | 21 |

Variante « tous les codes » : identique avant = après (0,0197 ; rappel 0,5065). Gains et pertes par document : aucun (C1, C2).

## 5. Proxy hors critère : description_figuree lue comme `notice` (P1-notice)

Le banc n'a pas de notice décrivant l'image ; ce proxy lit la description de l'image comme une notice, même étalon `codes_figure`.

| | Codes >= cond. | Corrects | Précision stricte | Précision sur jugés | Bases retrouvées | Rappel | Rappel thèmes | Interdits |
|---|---|---|---|---|---|---|---|---|
| AVANT (1.4) | 12 601 | 249 | 0,0198 | 0,7781 | 157 / 310 | 0,5065 | 0,1827 | 21 |
| APRÈS mesure 1 (94d37788) | 6 377 | 114 | 0,0179 | 0,7651 | 75 / 310 | 0,2419 | 0,1250 | 14 |
| **APRÈS f4af39c4** | 2 274 | 37 | 0,0163 | 0,8605 | 21 / 310 | **0,0677** | 0,0288 | 3 |

- Perte de 136 bases sur 157 (-87 %) ; 54 documents perdent au moins une base, aucun n'en gagne ; 0 code gagné. Codes perdus : 10 327 (10 043 hors étalon, 130 exacts, 89 généralisations, 47 surspécifications, 16 `identification_par_titre`, 2 `accomplissement_presume`).
- Pour mémoire (hors figure) : rappel des `codes_sujet` par C4 : 20 / 84 avant, 1 / 84 après (mesure 1 : 2 / 84).
- La restriction de l'ancrage (amendement 2) réduit donc encore le rappel de ce proxy, de 0,242 à 0,068. C'est la conséquence attendue de A6 sur des textes qui ne sont pas des notices ; pas de seuil dans la spécification (non comparable à l'étude F3 : notices rédigées).

## 6. Limites

1. Le critère A6 est un décompte de codes. Je n'ai pas jugé si `monnaie-dictateur-F7.en` est « sans ancrage » ; diagnostic mécanique seulement.
2. Banc d'un seul auteur, sans notice ni cartel réels, sans marqueur de récit : D-r non exercé (R1, R2 testés par `tests/plunit/`, non par ce banc). Le proxy P1-notice n'est pas une mesure de notices.
3. Substituts pour `ic.py` et `construire_etalon.py` (hiérarchique non calculée) comme en mesure 1 ; pas d'intervalles de confiance ; un passage par configuration et par côté.
4. Délai neutralisé par une heure (pas d'option « sans délai »).
5. Index périmé accepté des deux côtés (exclusion d'environnement du § 3).
6. AVANT réutilisé : sorties de la mesure 1, vérifiées par sha256 (code, entrées, base inchangés).

## 7. Fichiers et empreintes

- `entrees/` (copie identique), `sorties/avant/brut/` (copie, sha256 identiques à la mesure 1), `sorties/apres/brut/CONFIG.jsonl` (+ manifestes, stdout, stderr), `sorties/lancer_apres.log`, `sorties/base_avant_lancement.sha256`.
- `analyse/analyse.json` (sha256 `e5807e3d…`) : X1 détaillé par document, identité, X2, gains/pertes, empreintes complètes ; `analyse/diag_assertions_C4_monnaie_en.txt`, `analyse/diag_assertions_C1_apres.txt`.
- sha256 des sorties APRÈS (préfixes, complets dans `analyse.json`, `empreintes.sorties_brutes`) : C1 `3543e5b2`, C2 `e3be5b09`, C4 `0c3a454b`, C8cartel `02735086`, C8savant `ba16cf89`, C8inconnu `bb5ea8c7`, C8strict `c95b6d7f`, P1notice `eceb484d`.
- sha256 des sorties AVANT (identiques à la mesure 1) : C1 `5b4b7d8b`, C2 `e6c8cf20`, C4 `51b80c54`, C8cartel `f40c8d0f`, C8savant `a0ffd64f`, C8inconnu `027b4162`, C8strict `2704ec52`, P1notice `831aa797`.
