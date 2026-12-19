# Mesure 3 des lots D0-b et D-r sur le banc R (développement) : état APRÈS = f7122e0d (amendement 3)

Rôle : python-engineer (Sonnet). Date : 19/12/2026. Mêmes scripts, protocole, configurations, base et budget que les mesures 1 et 2
(`../RESULTATS.md`, `../mesure2_f4af39c4/RESULTATS.md`, non modifiées). Aucun fichier du moteur, des tests, de l'étalon ni de la base n'a été
modifié ; aucun fichier interdit ouvert.

## 0. Résultat en bref

| Critère | Verdict |
|---|---|
| **X1 / A6** : 0 code >= `conditionnel` en C4 et C8 à ancrage requis | **NON ATTEINT, inchangé par rapport à la mesure 2** : 9 codes dans 1 document sur 64 (`monnaie-dictateur-F7.en`, « Roman silver denarius, portrait of Augustus. »), identiques code par code et statut par statut à la mesure 2, en C4, C8-cartel, C8-savant, C8-strict. **C'est le seul document qui a des codes** (tous statuts : 9 codes, tous `conditionnel`, 63 documents à 0 code). |
| C1/C2 : identité avant/après | **64/64** et **64/64**, avec la seule exclusion d'environnement `versions.reglages.index_perime` (0/64 sans elle, comme en mesures 1 et 2). |
| X2 en C1 contre l'étalon | **Inchangé** : identique avant = après, au chiffre près. |
| Proxy « description lue comme notice » (hors critère) | Rappel 0,507 -> **0,061** (mesure 2 : 0,068 ; mesure 1 : 0,242). |
| `lecture.marqueurs_sans_portee` | Présent (protocole 1.5, 64/64 documents, 8/8 configurations). 0 sur 63 documents, 1 sur 1 document (`navire-etat-F5.fr`, « Allégorie politique d'après Platon. ») pour C4, C8x4 ; 0 partout pour C1, C2, P1notice. § 5. |

## 1. Objets mesurés (empreintes)

- AVANT : `/home/user/wt-r-avant`, `ec1dec2b9107d4d82e6491bee5ec6a66c5aa2d4f`, propre ; sha256 de `interpretation.pl`, `oedipamaas.pl`, `protocole.pl`, `commande.pl`
  vérifiés identiques à la mesure 1 (`c418b0df…`, `7c5877ac…`, `7d148115…`, `18c4f46b…`). **Sorties réutilisées** (copiées de la mesure 2 dans `sorties/avant/brut/`,
  `diff -r` identique ; sha256 identiques à la mesure 1, § 7). Entrées (`diff -r` avec la mesure 2 : identiques), banc, étalon : empreintes identiques ; base : voir ci-dessous (32/32).
- APRÈS : `/home/user/wt-r-impl`, `f7122e0d1fda26bf30766adc4b98bf8dcbc851d0` (amendement 3), propre (0 modification). sha256 : `interpretation.pl` `2ead6e6d…`,
  `oedipamaas.pl` `bea578cd…`, `protocole.pl` `e809ffc0…`, `commande.pl` `18c4f46b…` (inchangé), `marqueurs_recit.pl` `cd6ca62a…` (inchangé). Protocole 1.5 (`protocole` = `"1.5"`, 64/64 par configuration).
- Base : `/home/user/brouillons/r-tests/base`, les 32 fichiers vérifiés identiques après les lancements (`sorties/base_avant_lancement.sha256`, 32/32 OK) ; surcouche `sorties/apres/base_lecture`
  comparée octet à octet à la base (0 écart). Index périmé accepté (`OEDIPAMAAS_INDEX_PERIME=accepter`), toujours signalé dans `versions.reglages.index_perime` (8 stderr : avertissement).
- Entrées : 8 configurations, banc `cas_v1_1_developpement.jsonl` (`28313194…`), étalon `etalon_gele_developpement.jsonl` (`1ca215a5…`), copies identiques à la mesure 2.
- Budget et délai : `--budget 300000 --delai-ms 3600000`, `ulimit -v 7300000`, mêmes variables d'environnement. Aucun document incomplet, 0 erreur côté APRÈS (8 manifestes : `erreurs` 0, `incomplets` 0).
- Scripts (`scripts/`) : `construire_entrees.py`, `diag_assertions.pl` identiques à la mesure 2 ; `lancer.sh` : seule la ligne `R=` change ; `analyser.py` : ajout de champs (distribution de
  `lecture.marqueurs_sans_portee`, documents concernés, versions de protocole, clés de premier niveau), sans changer les calculs.
- Exécution : deux flux en parallèle (C1+C2 ; puis les six autres) : les durées (C1 634 s, C2 563 s, autres 52 à 211 s) sont donc majorées par rapport aux mesures précédentes. Les sorties ne dépendent pas de la durée.

## 2. X1 (A6) : codes >= conditionnel (statuts : etabli, etablissable, candidat, conditionnel, conditionnel_par_derivation)

| Config. | AVANT (codes / docs) | APRÈS mesure 1 (94d37788) | APRÈS mesure 2 (f4af39c4) | **APRÈS mesure 3 (f7122e0d)** | Critère (=0) |
|---|---|---|---|---|---|
| C4 (notice) | 2 033 / 62 | 99 / 4 | 9 / 1 | **9 / 1** | non atteint |
| C8 cartel | 2 033 / 62 | 99 / 4 | 9 / 1 | **9 / 1** | non atteint |
| C8 savant | 2 033 / 62 | 99 / 4 | 9 / 1 | **9 / 1** | non atteint |
| C8 inconnu strict | refusé en 1.4 (64 `options.strict`) ; équivalent 1.4 : 2 033 / 62 | 99 / 4 | 9 / 1 | **9 / 1** | non atteint |
| C8 inconnu non strict (témoin) | 2 033 / 62 | 2 033 / 62 | 2 033 / 62 | 2 033 / 62 (inchangé, 64/64 identique) | sans critère |
| (info) C1 / C2 | 12 601 / 64 | 12 601 / 64 | 12 601 / 64 | 12 601 / 64 | — |
| (info) P1-notice (proxy) | 12 601 / 64 | 6 377 / 59 | 2 274 / 33 | **2 026 / 33** | — |

- Tous statuts, C4/C8 à ancrage requis : 9 codes au total (AVANT : 2 045), tous du même document. `lecture` conforme : C4/C8-cartel/C8-savant `ancrage` = `requis`, C8-strict `{"ancrage":"requis","genre":"inconnu","strict":true}`,
  témoin `par_construction`, C1/C2 `par_construction` (`genre` = `description`).
- **Document hors critère « sans ancrage » à compter à part : `monnaie-dictateur-F7.en`** (sujet déclaré « Roman silver denarius, portrait of Augustus. », contient le pont « portrait of »). Ses 9 codes (tous `conditionnel`) :
  `11Q611`, `45E`, `45E1`, `46A54`, `48C514`, `49E3949`, `98B(AUGUSTUS)`, `98B(AUGUSTUS)4`, `98B(AUGUSTUS)9`. Identiques à la mesure 2 (comparaison code/statut, 64/64 documents, 4 configurations). Reste du banc : **63 documents sur 64 (98 %) sans aucun code**, donc
  **ce document est le seul de C4/C8 à avoir des codes** : en excluant ce document, le décompte A6 « issus d'un texte sans ancrage » vaut 0 / 63 (C4, C8x3). Je ne tranche pas moi-même si ce texte est « avec ancrage » au sens de A6 : le diagnostic mécanique
  (`analyse/diag_assertions_C4_monnaie_en.txt`, `assertions_de_figure/3`) donne `portee(e_1_5, represente)` (« portrait »), `portee(e_1_7, represente)` (« Augustus »), `portee(r_1_7, represente)` (relation `of`), « denarius » (e_1_3, coréférent de e_1_5) ;
  « Roman » (e_1_1) et « silver » (e_1_2) restent `non_ancre`. Résultat identique à la mesure 2.
- Les 4 documents en échec de la mesure 1 restent à 0 code (acquis de la mesure 2).
- Seul écart de sortie C4/C8 entre mesures 2 et 3, hors exclusions du contrat : 1 document par configuration (le document « monnaie » en C4, C8-cartel, C8-savant, C8-strict) dont les seuls écarts sont dans le terme des `preuves` : le
  condensat du graphe est écrit entre apostrophes (`graphe('08989c43…')` au lieu de `graphe(e49440…)`) ; codes et statuts identiques. (Aucune analyse plus poussée ; texte de preuve, hors critère.)

## 3. Identité C1/C2 avant/après

Hors champs exclus du contrat (`protocole`, `versions.regles`, `couts_ms`, `lecture`, `versions.marqueurs_recit`) et hors `versions.reglages.index_perime` (exclusion d'environnement hors contrat : le texte « accepté malgré : … » liste les fichiers
modifiés par rapport à l'index, il dépend du worktree et non de la lecture ; à valider, comme en mesures 1 et 2).

| Config. | Documents | Identiques (exclusions du contrat seules) | Identiques (avec l'exclusion d'environnement) |
|---|---|---|---|
| C1 | 64 | 0 | **64** |
| C2 | 64 | 0 | **64** |

Aucun écart restant. `lecture` en C1/C2 = `{"ancrage":"par_construction","genre":"description","marqueurs_sans_portee":0,"strict":false}` pour 64/64 ; aucune clé de premier niveau en plus ou en moins que `lecture` (liste dans `analyse.json`, `cles_toplevel`).
Réserve : sur une base reconstruite par le code APRÈS, l'identité serait à l'octet près ; non reconstruite (hors périmètre). Sorties C1/C2 APRÈS de la mesure 3 comparées à celles de la mesure 2 : mêmes documents, mêmes codes et statuts, hors exclusions : 0 écart.

## 4. X2 (R4) : précision et rappel en C1 contre l'étalon (micro, 64 lignes, filtre >= conditionnel ; outils inchangés)

| Config., côté | Codes | Corrects | Jugés | Précision stricte | Précision sur jugés | Bases retrouvées / bases | Rappel | Rappel thèmes | Interdits |
|---|---|---|---|---|---|---|---|---|---|
| C1 avant | 12 601 | 249 | 12 591 | 0,0198 | 0,7781 | 157 / 310 | 0,5065 | 0,1827 | 21 |
| C1 après | 12 601 | 249 | 12 591 | 0,0198 | 0,7781 | 157 / 310 | 0,5065 | 0,1827 | 21 |
| C2 avant = après | 12 601 | 249 | 12 591 | 0,0198 | 0,7781 | 157 / 310 | 0,5065 | 0,1827 | 21 |

Variante « tous les codes » : identique avant = après (0,0197 ; rappel 0,5065). Gains et pertes par document : aucun (C1, C2). **X2 : inchangé.**

## 5. Distribution de `lecture.marqueurs_sans_portee` par configuration (APRÈS, 64 documents chacune)

| Config. | Valeur 0 | Valeur 1 | Document concerné |
|---|---|---|---|
| C1, C2 | 64 | 0 | — |
| C4 (notice) | 63 | 1 | `navire-etat-F5.fr` (« Allégorie politique d'après Platon. ») |
| C8 cartel | 63 | 1 | idem |
| C8 savant | 63 | 1 | idem |
| C8 inconnu non strict | 63 | 1 | idem |
| C8 inconnu strict | 63 | 1 | idem |
| P1-notice | 64 | 0 | — |

- AVANT : champ `lecture` absent (protocole 1.4, `lecture` = `null` pour 64/64 de chaque configuration). Aucune valeur autre que 0 ou 1 observée ; aucun document avec `marqueurs_sans_portee` > 1.
- C1/C2/P1-notice : les descriptions de figure du banc ne contiennent pas de marqueur de récit ; le seul document du banc concerné par la valeur 1 est un sujet déclaré de type cartel/notice (même texte dans C4 et C8, d'où 1 par configuration).
- `navire-etat-F5.fr` n'a aucun code en C4/C8 à ancrage requis (donc hors des 9 codes du § 2), et ses codes en C8-inconnu non strict sont inchangés (sortie identique à la mesure 2).

## 6. Proxy hors critère : description_figuree lue comme `notice` (P1-notice)

Le banc n'a pas de notice décrivant l'image ; ce proxy lit la description de l'image comme une notice, même étalon `codes_figure`.

| | Codes >= cond. | Corrects | Précision stricte | Précision sur jugés | Bases retrouvées | Rappel | Rappel thèmes | Interdits |
|---|---|---|---|---|---|---|---|---|
| AVANT (1.4) | 12 601 | 249 | 0,0198 | 0,7781 | 157 / 310 | 0,5065 | 0,1827 | 21 |
| APRÈS mesure 1 (94d37788) | 6 377 | 114 | 0,0179 | 0,7651 | 75 / 310 | 0,2419 | 0,1250 | 14 |
| APRÈS mesure 2 (f4af39c4) | 2 274 | 37 | 0,0163 | 0,8605 | 21 / 310 | 0,0677 | 0,0288 | 3 |
| **APRÈS mesure 3 (f7122e0d)** | 2 026 | 37 | 0,0183 | 0,9250 | 19 / 310 | **0,0613** | 0,0288 | 2 |

- Perte de 138 bases sur 157 (-88 %) vs AVANT ; 64 documents perdent au moins un code, 53 perdent au moins une base, aucun document n'en gagne par rapport à AVANT ; 0 code gagné par rapport à AVANT. Codes perdus : 10 575 (10 288 hors étalon, 132 exacts, 87 généralisations, 49 surspécifications, 17 `identification_par_titre`, 2 `accomplissement_presume`).
- Par rapport à la mesure 2 : codes -248 (6 documents changent : 5 perdent 27, 68, 124, 41 et 49 codes ; `monnaie-dictateur-F7.fr` en gagne 63, qu'AVANT avait déjà) ; rappel 0,0677 -> 0,0613 (21 -> 19 bases). Pas de seuil dans la spécification (proxy hors critère, non comparable aux notices rédigées).
- Pour mémoire (hors figure) : rappel des `codes_sujet` par C4 : 20 / 84 avant, 1 / 84 après (identique à la mesure 2 ; mesure 1 : 2 / 84).

## 7. Limites

1. Le critère A6 est un décompte de codes. Je n'ai pas jugé si `monnaie-dictateur-F7.en` est « sans ancrage » (spécification muette, à mon sens, sur « portrait of » dans un sujet déclaré) ; diagnostic mécanique seulement. Le verdict « non atteint » est le décompte brut ; sans ce document, 0.
2. Banc d'un seul auteur, sans notice ni cartel réels, sans marqueur de récit : D-r non exercé (R1, R2 testés par `tests/plunit/`, non par ce banc). `marqueurs_sans_portee` n'est exercé que par un seul document (« d'après Platon ») ; aucune mesure de la portée d'une assertion sous marqueur.
3. Le proxy P1-notice n'est pas une mesure de notices.
4. Substituts pour `ic.py` et `construire_etalon.py` (hiérarchique non calculée) comme en mesures 1 et 2 ; pas d'intervalles de confiance ; un passage par configuration et par côté.
5. Délai neutralisé par une heure (pas d'option « sans délai »). Deux lancements parallèles (durées majorées).
6. Index périmé accepté des deux côtés (exclusion d'environnement du § 3).
7. AVANT réutilisé : sorties de la mesure 1, vérifiées par sha256 (code, entrées, base inchangés).
8. Écart de texte de preuve (graphe entre apostrophes) entre mesures 2 et 3 non investigué.

## 8. Fichiers et empreintes

- `entrees/` (copie identique à la mesure 2), `sorties/avant/brut/` (copie, sha256 identiques à la mesure 1), `sorties/apres/brut/CONFIG.jsonl` (+ manifestes, stdout, stderr), `sorties/lancer_apres_a.log`, `sorties/lancer_apres_b.log`, `sorties/base_avant_lancement.sha256`.
- `analyse/analyse.json` (sha256 `2b08148b…`) : X1 détaillé par document, distribution `marqueurs_sans_portee`, identité, X2, gains/pertes, empreintes complètes ; `analyse/diag_assertions_C4_monnaie_en.txt` (diagnostic de `monnaie-dictateur-F7.en`, code f7122e0d).
- Scripts : `analyser.py` `81ce7e5b…`, `construire_entrees.py` `96acf95f…`, `diag_assertions.pl` `153aa0de…`, `lancer.sh` `15899b69…`.
- sha256 des sorties APRÈS (préfixes, complets dans `analyse.json`, `empreintes.sorties_brutes`) : C1 `5294edda`, C2 `23b24e84`, C4 `01692ddd`, C8cartel `3f5fb0b7`, C8savant `9c991a3c`, C8inconnu `c1b4a237`, C8strict `fb6ba04e`, P1notice `756ba04c`.
- sha256 des sorties AVANT (identiques aux mesures 1 et 2) : C1 `5b4b7d8b`, C2 `e6c8cf20`, C4 `51b80c54`, C8cartel `f40c8d0f`, C8savant `a0ffd64f`, C8inconnu `027b4162`, C8strict `2704ec52`, P1notice `831aa797`.
