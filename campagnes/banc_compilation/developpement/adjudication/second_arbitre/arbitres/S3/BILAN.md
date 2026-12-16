# Bilan du second arbitre S3 : second temps

Périmètre : les 40 unités de `unites.txt` (u083 à u122). Seuls les points listés dans `points.md` sont décidés, soit 44
points. Les décisions sont dans `decisions/<u>.json`, au schéma decision-arbitre/2.

Elles sont prises selon le guide v2.1, les règles R-1 à R-49 (journal figé) et O-1 à O-19. Aucune règle n'est créée
(`regles_creees` vide partout).

## Contrôles

- Les 40 décisions sont valides contre `decision_arbitre.schema.json` (jsonschema, Draft 2020-12, `python3 -I`).
- Chaque point de `points.md` est décidé une fois et une seule. Le nom, `valeur_X` et `valeur_Y` sont recopiés à
  l'identique, dans le même ordre. Le contrôle repose sur deux analyses indépendantes de `points.md`.
- Quatre contre-épreuves sont rejetées : une valeur altérée, un point en double, un classement incohérent, un
  `pourquoi` manquant.
- `premiere.empreinte` est recalculée sur `premiere/<u>.json` et comparée au sceau. `sha256sum -c SCELLE_PREMIERE.sha256`
  ne relève aucun échec. `premiere/` et `difficultes_premiere.md` n'ont pas été modifiés.

## Comptes (44 points)

Par classement, ventilé selon O-11 (texte du guide seul / avec une règle du journal) :

| classement | texte | règle | total |
|---|---|---|---|
| erreur_annotation | 7 | 16 | 23 |
| erreur_des_deux | 10 | 8 | 18 |
| desaccord_de_forme | 3 | 0 | 3 |
| intrinseque | 0 | 0 | 0 |
| lecture_ajoutee | 0 | 0 | 0 |

Par retenue :

| retenue | nombre |
|---|---|
| X | 10 |
| Y | 16 |
| premiere | 16 |
| nouvelle | 2 |
| les_deux | 0 |

Comptes à part, qui recoupent les précédents :

- **Points de rôle (O-15)** : u095, u099 et u100, soit 3 points. Ils sont classés en erreur, selon R-7 et R-14.
- **Points de sorte (O-8)** : 12 points.
  - u083 (point 2), u084, u086, u091, u097 ;
  - u098 (point 2), u104, u107, u108 ;
  - u110, u112 (point 2), u116.
- **Unités venues par O-4** : 7 points, rouverts sous O-14.
  - u085, u090, u102 et u119 : R-F1 non conforme ;
  - u106, u111 et u118 : R-F1 indéterminé.
- **Accords rouverts parce qu'ils contredisent un texte explicite du guide (O-9)** : 9 points, tous en
  `erreur_des_deux`.

  | unité | point | texte contredit |
  |---|---|---|
  | u092 | | 2.2, plus R-12 |
  | u094 | | 3.12 |
  | u098 | points 1 et 2 | 5.2 et 3.6 |
  | u101 | | 5.3 |
  | u110 | | 5.13 et 4.3 |
  | u112 | point 2 | 5.13 et 4.3 |
  | u120 | | 5.2 |
  | u122 | | 5.2 |

  Ces points ne viennent que d'unités tirées. Ils ne mesurent pas la justesse des accords en général.
- **Accords non rouverts (O-10)** : u083, u086 et u107. Ces points de sorte portent sur un référent que les deux fiches
  écrivent, là où la lecture première écrivait un événement ou une propriété. Je décide la sorte sous l'écriture
  convenue (R-25) et ne rouvre pas le choix entre référent et événement, qui est un point ouvert du journal (voir
  plus bas). Pour u083 (71K422), R-46 dit expressément que l'accord n'est pas rouvert.

## Points où la lecture première diffère de la décision (7 unités)

- **u083 point 2.** La première écrivait une propriété `lex:en_exil`. La décision garde le référent des fiches et lui
  donne la sorte individu (R-25 ; R-46 et O-10).
- **u086.** La première écrivait un événement `lex:non_co_operation` (5.6). La décision garde le référent des fiches,
  sorte individu (R-25), sous la dépendance ci-dessous.
- **u088.** La première faisait de « la requête » un second référent concept. La décision suit X : c'est un type sur le
  contenu qu'elle reprend.
- **u107.** La première écrivait « combustion » en événement (5.6). La décision garde le référent des fiches, sorte
  individu (R-25), sous la dépendance ci-dessous.
- **u111.** Différence de forme seulement : les mots de l'union. La décision retient les mots de X, qui couvrent
  l'étendue.
- **u117.** La première ne mettait que les trompettes en sujet et omettait l'argent. La décision applique le 4.3 à la
  lettre : tous les référents de X, sans les événements.
- **u118.** Différence de forme seulement : la première avait les mots « the Church (or Religion) ». La décision retient
  Y.

Ailleurs, la décision rejoint la lecture première. Pour u085, u090, u092, u094, u098, u099, u101,
u102, u103 (point 1), u110, u112, u119, u120 et u122, c'est même la première qui est retenue (16 points).

## Dépendance nommée (non tranchée)

- **La sorte d'un nom d'action ou d'état écrit comme référent** (R-25 contre 5.6), point ouvert du journal à la suite
  de 31A4629(ERGOTISM). Unités touchées : u083 (« exil »), u086 (« non co-operation ») et u107 (« combustion »).
  - **Option a.** Un nom d'action est toujours un événement (5.6). Les trois points deviendraient des `erreur_des_deux`
    en faveur de la lecture première.
  - **Option b.** L'écriture en référent est admise, et la sorte suit R-25. C'est la décision écrite.

  Les décisions sont prises sous l'option b pour ne pas rouvrir des accords contre O-10. Elles sont à revoir si la v2.2
  retient l'option a.

## Critères manquants (décidés sur le texte du guide)

1. **Liste des mots de rubrique du 4.9** (u103). Le guide ne dit pas si elle est fermée. J'ai traité « événements
   posthumes » / « post-mortem occurrences » comme la rubrique d'un gabarit « R ~ G » (R-28), donc en aspect concept,
   et non comme un nom d'action.
2. **Mots d'une union et étendue du D1** (u106, u111, u118). Le 5.13 ne fixe pas les mots à la lettre, et le contrôle
   R-F1 devient indéterminé quand les mots ne couvrent pas l'étendue. J'ai classé ces cas en désaccord de forme. Je
   retiens la fiche dont l'étendue suit le 2.2 et, à étendue égale, celle dont les mots couvrent l'étendue.
3. **Distincts hors de la liste du 5.8** (u093, u115).
   - u093 : pas de `distincts` entre Judith et Holopherne, qui n'est que le possesseur de la tête.
   - u115 : `distincts` entre David et le fils, qui sont participants d'un même D2. Le 3.5, « Dans Φ », le demande.
4. **`epithetes_coordonnees`** (u094). Le 3.12 ne dit rien des participes d'état d'une partie du corps. J'ai lu sa
   lettre : des noms de qualité d'une figure. La fonction `autre` est donc retenue.
5. **Nom ou type pour un groupe** (u101). Le critère du 5.3 (majuscule dans les deux langues, sans article indéfini)
   ne sépare pas un ethnonyme, qui prend la majuscule par convention en français comme en anglais. Appliqué à la
   lettre, il donne un nom (ISRAELITES).
6. **Type composé et prédicat** (u120). Le 5.2 parle de « type composé ». Je l'ai appliqué à un prédicat
   (`lex:enterrer_vivant`), puisque le mot-clé « enterrer vivant » donne le groupe entier.
7. **Locution adverbiale figée** (u114). « en plein air » a été décomposé faute de source (5.2). R-35 ne vise que les
   locutions prépositionnelles.
8. **D13 `tete_seule` et point de portée** (u109). L'exemple du 3.11 (« old men and women ») et son contre-indice
   (« segment complet par lui-même ») se recouvrent. R-26 tranche pour l'absence de D13.
9. **Le « concepts » d'un parent** (u086, « Reciprocal Action (opposing concepts) »). Ce n'est pas une marque de
   non-figuré au sens de R-25, qui ne retient que les marques du libellé. La sorte reste individu.

## Remarques de procédure

- **`fiche_adjugee`.** Le schéma exige ce chemin. Chaque décision cite `adjugees/<u>.json`, mais la consigne du second
  temps ne demande pas la fiche adjugée : `adjugees/` reste vide. À confirmer par le coordinateur.
- **`fiches`.** Les chemins cités sont `paquets/<u>/fiche_X.json` et `paquets/<u>/fiche_Y.json`, relatifs à
  `second_arbitre/`.
- **`valeur_premiere`.** Le schéma l'exige pour chaque point : elle est remplie partout, y compris quand la retenue
  n'est pas `premiere`.
- **Classement des rôles.** Les points de rôle sont classés en erreur selon R-7 et R-14, le patient étant un objet direct
  ou un adversaire. R-20 (forme) ne vise que le complément prépositionnel d'objet. Ils restent comptés à part (O-15).

Brouillon : `/tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/second_S3/dec/`
(`decisions_a.py`, `decisions_b.py`, `gen.py`, `verif.py`, contre-épreuves dans `neg/`).
