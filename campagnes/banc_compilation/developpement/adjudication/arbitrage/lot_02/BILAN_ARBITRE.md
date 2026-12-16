# Lot 02 : bilan de l'arbitre A2 (second temps)

**Le périmètre.**
- 47 unités adjugées : 26 en anglais, 21 en français.
- Pour chaque unité, une décision `decisions/<notation>_<langue>.json` (schéma decision-arbitre/2) et une fiche adjugée `adjugees/<id>.json` (annotateur `adjudication`).
- Il y a 100 points de décision en tout.
- Les lectures premières (`premiere/`), le journal R-1 à R-18 et les paquets n'ont pas été modifiés. Le guide v2.1 et O-1 à O-14 s'appliquent.

**La validation.** Elle s'est faite par script, dans le brouillon de l'arbitre.
- Décisions : 47/47 sont conformes au schéma decision-arbitre/2. Le script contrôle aussi les empreintes de `SCELLE_PREMIERE.sha256` recalculées, les chemins, l'unité et la cohérence entre le classement et la fiche adjugée.
- Fiches adjugées : 47/47 passent le schéma 2.1, les contrôles croisés du § 10, R-F1 et un contrôle `oc:` du q_ref (voir § 7).

## 1. Les classements

| classement | points | en | fr | fiche fautive |
|---|---|---|---|---|
| erreur_annotation | 78 | 38 | 40 | X : 43, Y : 35 |
| erreur_des_deux | 10 | 5 | 5 | X et Y : 10 |
| desaccord_de_forme | 10 | 4 | 6 | — |
| intrinseque | 2 | 0 | 2 | — |
| lecture_ajoutee | 0 | 0 | 0 | — |

**Les points retenus.** X sur 36 points, Y sur 52, la lecture première sur 9, une lecture nouvelle sur 1 (6ac35733) et les deux lectures sur 2.

**Les sortes de points.**
- 46 `lN.phi`, dont 12 points de sorte, écrits `l1.phi` avec la mention « point de sorte » (O-8). X est fautive sur 7 d'entre eux, Y sur 5.
- 30 points de marquage.
- 11 points `constructions`, 6 `cN.etendue` et 3 `cN.fonctions`.
- 2 points `ambiguite` et 2 points `l1.representabilite`.

**Plusieurs points de même étiquette.** Un même `l1.phi`, ou `constructions` (6ac35733), peut porter plusieurs sous-points de sens opposé, chacun avec sa décision. Le schéma le permet, mais il ne donne pas d'étiquette de sous-point.

**Les ambiguïtés intrinsèques.**
- 14e5d965 (71E222 fr) : le rattachement de « sur l'autel ».
- 73ed61b9 (71C3183 fr) : la portée de « pendant que ».
- Dans les deux cas, aucune source n'exclut l'autre lecture (§ 4.1). La lecture première n'en gardait qu'une. Sur ce point, la décision rejoint X.

## 2. La ventilation O-11 (et O-13)

Un point compte « avec règle » s'il cite une règle R-n dans `regles`, ou une règle A2-n dans son motif (O-13).

| classement | texte du guide seul | avec règle | dont règle A2-n |
|---|---|---|---|
| erreur_annotation | 69 | 9 | 0 |
| erreur_des_deux | 6 | 4 | 3 |
| desaccord_de_forme | 7 | 3 | 2 |
| intrinseque | 1 | 1 | 0 |

**Les règles citées.**
- R-n : R-4 ×8 (sortes), R-7 ×3, R-15 ×2, R-3 ×1, R-11 ×1.
- A2-n : A2-1 ×2, A2-2 ×2, A2-3 ×1 (voir `regles_proposees.md`).

## 3. Les accords rouverts (O-9, O-14), comptés à part

Il y en a 7, tous en `erreur_des_deux`.

**Les unités venues par O-4, rouvertes sur le point de conformité (O-14) ou dans leur périmètre.**

| unité | point | motif |
|---|---|---|
| f7c30164 92N1 fr | constructions | pas de D1 ; chaîne de noms d'un même dieu (R-15). C'est le cas cité par O-14 pour le lot 04. |
| 90315b94 92E51 fr | constructions | pas de D1 pour le « ; » (R-15, A2-3) |
| 92514278 11Q611 en | marquage:e1 | non distinctif, impliqué par le parent 11Q61 |

**Les accords contraires à un texte explicite du guide (O-9).**

| unité | point | texte contredit |
|---|---|---|
| abe589af 71F21882 en | l1.phi | 5.6 : le complément d'agent du passif est l'agent, non un instrument |
| fb851a43 25FF24(WINGED HORSE) en | l1.phi | 4.3 et 5.12 : l'aspect du theme doit être complet |
| f28e52a5 11I62(JESUS SIRACH)5 fr | constructions | 2.2 et 2.1 : étendue du D10 entre parenthèses, la marque seule ; donc une seule construction |
| 170f1d7f 98B(AQUILIUS, M'.)1 en | l1.representabilite | 7.1 : q_ref illisible dans les deux fiches (apostrophe non échappée) |

**Deux unités O-4 où l'accord a été examiné sans être rouvert, parce qu'il est conforme au texte.**
- 7d2828ca : `lex:played_at` (5.2). La non-conformité R-F1 de Y venait de l'étendue du D1, tranchée comme désaccord.
- 92514278 : l'étendue du « or » ; l'indétermination R-F1 ne tient qu'à des mots d'union plus larges que l'étendue.

## 4. Les accords contraires à une règle née après eux, non rouverts (O-10)

Ils sont à reprendre pour la réannotation v2.2.

| unité | ce que disent X et Y | règle contredite |
|---|---|---|
| cfc5ee14 42B122 fr | « fille(s) » de sorte entite | R-8 |
| 7b160a44 48C3535 en | prédicats `lex:damascening`, `lex:niello_ing` | R-16 |
| 0dc6a400 43C716 en | terme `lex:imitating_adult` | R-16 |
| abe589af 71F21882 en | rôle lieu pour « on the head » | R-3 |
| b79fcc3a 71F271 en | les ânons en patient de « ride on » (l1, l2) | R-3 |
| 17eb51b1 11H(WILLIBRORD) fr | D1 epithetes_coordonnees sur une chaîne d'appositions par virgule | R-15 |
| 6ac35733 11H(SIMEON)4 fr | « le Vieillard » sans élément type | R-15 |
| f28e52a5 11I62(JESUS SIRACH)5 fr | seconde exclusion hors de l'aspect du theme | R-12 |

## 5. L'ancrage (§ 6 du guide d'adjudication)

| mesure | valeur |
|---|---|
| décision égale à la lecture première | 82 points sur 100 (82 %) ; 75 sur 93 hors accords rouverts (81 %) |
| lecture première d'accord avec X | 34 sur 100 |
| lecture première d'accord avec Y | 44 sur 100 |
| unités où la décision diffère de la lecture première (`premiere_differe`) | 24 sur 47 |

**La décision s'écarte de la lecture première sur 18 points, dans 13 unités.**
- 0dc6a400, 1518f37a, 2c1c4d09, 2ce8dd4d, 6575b95b, ab5bb713, afc1c248, b2bc7c10 : 1 point chacune.
- 6ac35733, b79fcc3a, f28e52a5 : 2 points chacune.
- 73ed61b9 : 3 points.
- 14e5d965 : 1 point (ambiguïté intrinsèque).
- Dans ces cas, la lecture première est corrigée par :
  - un texte du guide qu'elle avait manqué (ab5bb713 : le « sauf » du 4.5 ; 14e5d965 et 73ed61b9 : l'ambiguïté du 4.1) ;
  - ou l'absence de source qui exclue la lecture d'une fiche (afc1c248 : critère C6 ; b2bc7c10 : l'appartenance au groupe, retenue d'après l'autre langue) ;
  - ou une erreur de la lecture première elle-même (2ce8dd4d : critère C8 et étendue du D1 ; 6ac35733 : étendue de c2).

**Les 11 autres unités marquées `premiere_differe`** ne diffèrent de la décision que par des accords de X et Y non rouverts (O-9, O-10) :
- c25f6902, 17eb51b1, 92514278, 7d2828ca, cfc5ee14, 7b160a44, cd163eb0, abe589af, 15840695, 7fe66b24, 704eb232.
- Exemples : C1 dans 7fe66b24 et cd163eb0 ; R-16 dans 7b160a44 ; D2 oublié par la lecture première dans 15840695.

**Le lien entre décision et lecture première reste fort** : 82 %, ou 81 % hors accords rouverts, du même ordre que le pilote (81 %).
- La justesse repose sur un seul jugement. Un contrôle par un second arbitre sur un échantillon est souhaitable.

## 6. Les unités non tranchées et les doutes

**Aucune unité n'est restée non tranchée.**

**Les doutes signalés.** Ils sont écrits dans les motifs et dans les commentaires des fiches adjugées.
- **C1 n'est appliqué à aucune décision.**
  - Unités concernées : 7fe66b24, 2c1c4d09, 6575b95b, cd163eb0.
  - Un enfant d'épisode voisin pourrait rendre la scène trop étroite (§ 8.2). L'articulation avec le § 3.3 (Φ littéral d'une désignation d'épisode) n'est pas tranchée.
  - **C'est une dépendance nommée pour l'orchestrateur et la v2.2.**
- **3a18804c (71Q fr), sous A2-1.** Des enfants ne nomment pas Esther (71Q1, 71Q3, 71Q4, 71Q8). Aucune lecture ne les couvre si le sujet d'un `theme` doit être figuré : ils n'excluent rien.
  - La règle du 4.9 peut donc être plus étroite que la notation : c'est un point pour la v2.2.
- **1518f37a (42A23 fr).** Le « en » d'une locution d'état (« en couches ») fait un D5 par la lettre du 2.1. C'est un point pour la v2.2.
- **b2bc7c10 (11HH(CECILIA)0 fr).** Le guide ne dit pas comment écrire l'appartenance à un groupe (« groupe de saintes »). La relation `lex:de` de X est retenue d'après l'autre langue.
- **73ed61b9 (71C3183 fr).** Le nom d'action « départ », patient de « préparer », est une variable à la fois événement et participant (O-7).

## 7. Les écarts entre le validateur de l'arbitre et les fiches des paquets

**Le validateur de l'arbitre.** `valider2.py` contrôle le schéma, le § 10 et R-F1. `controle_oc_qref.py` vérifie qu'un concept `oc:` de Φ est écrit `'oc:…'` dans le q_ref.

| fiche | rejet par l'arbitre | le relevé |
|---|---|---|
| 170f1d7f X et Y | q_ref illisible (`'AQUILIUS M'.'`, apostrophe non échappée) | ne l'a pas signalé (Φ normalisés identiques). Corrigé dans la fiche adjugée, point rouvert. |
| 90315b94 X et Y | R-F1 (D1 sans union) | relevé non_conforme, envoyé par O-4 |
| f7c30164 X et Y | R-F1 (D1 sans union) | relevé non_conforme, envoyé par O-4 |
| c54a711f X | concept `oc:apotre_de_germanie` écrit sans apostrophes ni préfixe dans le q_ref | non signalé (lectures non appariées par inclusion) |
| 17eb51b1 X | même défaut (`oc:apotre_de_la_frise`) | non signalé |
| 409fb7e2 Y | même défaut (`oc:apostle_of_germany`) | signalé (écart q_ref/Φ, O-6) |

Les autres fiches sont valides : 44 fiches X et 44 fiches Y sur 47 passent `valider2.py`. Avertissements sans rejet (D9 : une précision pour deux marques « : »/« ~ ») : 6ac35733 X c1 et Y c2, sur des marques exclues à juste titre. La fiche adjugée 6ac35733 garde le même avertissement (c4).

**Les désaccords réels que le relevé n'a pas listés.** Ils ont été décidés quand même.
- Étendues différentes de constructions appariées : 1518f37a (D4), 2c1c4d09 (D1), 6575b95b (D2), 7d2828ca (D1), b79fcc3a (D2).
- Point de sorte dans une paire « à juger » : ab5bb713. Points de sorte d'éléments d'aspect : f28e52a5, 514f8056.

## 8. Les fichiers

**Dans `arbitrage/lot_02/` :**
- `decisions/` (47 fichiers) ;
- `adjugees/` (47 fichiers) ;
- `regles_proposees.md` (A2-1 à A2-3) ;
- ce bilan.

**Dans le brouillon de l'arbitre (`arbitre_A2/p2/`), hors des données :**
- les spécifications par unité ;
- le constructeur (`faire.py`) ;
- les validateurs : `valider2.py`, `valider_decisions.py`, `controle_oc_qref.py` ;
- le calcul des comptes (`bilan.py`).
