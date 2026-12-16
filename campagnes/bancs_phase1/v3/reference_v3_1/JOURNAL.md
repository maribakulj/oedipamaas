# Journal de la référence v3.1 (06/12) : synthèse

**Rôle :** semantic-auditor, adjudicateur de référence. Aucune sortie du moteur n'a été lue.

Le détail de chaque élément (ancienne valeur, nouvelle valeur, cause, verdict, confiance) est dans `JOURNAL.json` :
`modifications` (99 éléments) et `sans_changement` (62 éléments), soit les 161 désaccords.

## 1. Les modifications, par cause et par famille

Chaque case donne : modifications / verdicts. La différence est le nombre d'éléments dont la référence v3 avait déjà la
valeur adjugée.

| cause | rq | ep | mn | total |
|---|---|---|---|---|
| `regle_29_11:D1` | 8 / 9 | 12 / 13 | 3 / 3 | 23 / 25 |
| `regle_29_11:D3` | 7 / 7 | 8 / 9 | 2 / 2 | 17 / 18 |
| `regle_29_11:D4` | 0 / 0 | 0 / 1 | 0 / 0 | 0 / 1 |
| `noms_propres_06_12` | 11 / 11 | 3 / 4 | 10 / 12 | 24 / 27 |
| `erreur_A` | 0 / 0 | 1 / 1 | 0 / 4 | 1 / 5 |
| `erreur_B2` | 0 / 0 | 0 / 1 | 0 / 0 | 0 / 1 |
| `lacune_du_guide` | 2 / 18 | 11 / 11 | 0 / 18 | 13 / 47 |
| `ecart_mineur` | 4 / 5 | 16 / 23 | 0 / 7 | 20 / 35 |
| `ambiguite_du_texte` | 1 / 2 | 0 / 0 | 0 / 0 | 1 / 2 |
| total | 33 / 52 | 51 / 63 | 15 / 46 | 99 / 161 |

- **64 modifications changent le statut de référence ;** les 35 autres ne changent que le profil (points,
  natures d'hypothèses, classes), le statut restant le même.
- **Par gagnant :** B2 90, A 1, adjudicateur 8 modifications ; sans changement : A 52, B2 10.

## 2. Le rapprochement avec `synthese.md` et le rapport du 06/12

Les comptes de verdicts par cause et par famille sont exactement ceux de `synthese.md` (§ 1, tableau « par cause »),
la cause `noms_propres` étant remplacée par les 27 verdicts du rapport du 06/12, et les erreurs étant nommées par
l'annotateur fautif une fois l'anonymat levé (`erreur_X`/`erreur_Y` → `erreur_A`/`erreur_B2`). Le script vérifie
l'égalité « modifications + sans changement = verdicts » dans chaque case.

**Pourquoi un verdict ne modifie pas toujours la référence.** La référence v3 a été faite sur A et B (non B2). Un verdict
ne la modifie que si elle diffère de la valeur adjugée. Les verdicts sans changement :
- **A gagne, et la v3 suit A (accord de A et B) (52) :** rq-001#4, rq-003#1, rq-005#3, rq-007#2, rq-009, rq-009#0, rq-009#1, rq-009#3, rq-009#4, rq-009#5, rq-009#6, rq-010#4, rq-011#5, rq-013#3, rq-013#4, rq-020#3, rq-021#5, ep-001#4, ep-003#3, ep-005#4, ep-007#4, ep-010#3, ep-011#5, ep-013#3, ep-015#3, ep-019#3, ep-023#2, mn-001, mn-001#0, mn-001#2, mn-001#3, mn-001#4, mn-002, mn-002#0, mn-002#3, mn-002#4, mn-003, mn-003#0, mn-003#2, mn-003#3, mn-003#4, mn-011, mn-011#0, mn-011#2, mn-011#3, mn-011#4, mn-013#1, mn-014#1, mn-015#1, mn-019#4, mn-022#3, mn-023#2.
- **B2 gagne, et la v3 avait déjà sa valeur (source v3 : adjudication ou dépendance prudente) (9) :** rq-002#2, ep-015#2, ep-023#5, mn-007#1, mn-007#2, mn-019, mn-019#0, mn-019#2, mn-019#3.
- **exception examinée (voir § 4) (1) :** rq-011#7.

**Les autres écarts avec les tableaux, expliqués :**
- `ambiguite_du_texte` (2) n'est pas dans la liste de causes de la consigne. C'est une cause de `synthese.md` ; elle est
  gardée telle quelle (rq-003#1 sans changement, rq-011#1 modifié).
- `LISEZMOI.md` de l'adjudication compte « 42 en faveur de B2 au titre d'une règle » : ce sont les 44 verdicts
  `regle_29_11` moins ep-015#3 (A, D4) et mn-021#2 (aucune, D3). 39 d'entre eux modifient la référence, plus mn-021#2 :
  40 = 23 (D1) + 17 (D3).
- `LISEZMOI.md` compte « 35 en faveur de A par une lacune du guide » : 34 sont sans changement, rq-008#4 est modifié (la
  v3 y avait retenu la partie commune prudente d'une dépendance). Les 12 lacunes en faveur de B2 modifient toutes la référence.
- Rapport du 06/12 : 27 verdicts (12 X, 8 Y, 7 aucune) ; 24 modifications, 3 sans changement (ep-019#3, mn-007#1,
  mn-019#3, déjà `inconnue` en v3).

## 3. Les statuts synthétiques, avant (v3) et après (v3.1)

| statut | rq | ep | mn |
|---|---|---|---|
| `etablie` | 68 → 68 | 63 → 60 | 57 → 57 |
| `etablie_sous_hypotheses` | 52 → 53 | 26 → 35 | 20 → 21 |
| `ecartee` | 23 → 11 | 24 → 16 | 17 → 4 |
| `ecartee_sous_hypotheses` | 4 → 1 | 6 → 0 | 1 → 1 |
| `divergent` | 3 → 1 | 13 → 10 | 2 → 0 |
| `contradictoire` | 1 → 1 | 1 → 1 | 0 → 0 |
| `non_certifiee` | 4 → 4 | 13 → 9 | 4 → 4 |
| `inconnue` | 28 → 44 | 24 → 40 | 48 → 62 |
| `par_contexte` | 0 → 0 | 1 → 0 | 0 → 0 |
| total | 183 → 183 | 171 → 171 | 149 → 149 |

Le mouvement principal va de `ecartee` (et des F de `divergent` ou `ecartee_sous_hypotheses`) vers `inconnue` : ce sont
les réfutations locales (D1, 06/12) et les ancrages projetés ou accomplis (D3).

**Les transitions de statut :**
- `ecartee` → `inconnue` : 33
- `ecartee_sous_hypotheses` → `inconnue` : 8
- `divergent` → `inconnue` : 6
- `non_certifiee` → `etablie_sous_hypotheses` : 5
- `etablie` → `etablie_sous_hypotheses` : 4
- `inconnue` → `etablie_sous_hypotheses` : 2
- `divergent` → `etablie_sous_hypotheses` : 2
- `ecartee_sous_hypotheses` → `divergent` : 1
- `par_contexte` → `non_certifiee` : 1
- `etablie_sous_hypotheses` → `etablie` : 1
- `etablie_sous_hypotheses` → `inconnue` : 1

## 4. Les exceptions à la reprise littérale de l'élément gagnant

La règle est de reprendre l'élément gagnant tel quel. Le contrôle de sûreté (« aucune modification sans fondement dans
le verdict ») a imposé quatre exceptions, dites dans `JOURNAL.json` (`exception` ou `composition`) :
- **rq-008#4 :** Profil principal et points de A (le gagnant) ; la satisfaction contextuelle N de la v3 (« principal > état d'origine », inconnue, sans effet sur le statut) est gardée : le verdict ne la discute pas.
- **ep-010#6 :** Valeurs de B2 (aucun F : la perte de l'avant-bras est un silence ; V seulement cité), chemin de la v3 (« principal > état d'origine »), comme le dit la justification : « Ce contexte est plutôt l'état d'origine (principal > état d'origine) que le principal. » La reprise littérale de B2 aurait déplacé la valeur citée dans le principal, sans fondement dans le verdict. Statut : non_certifiee, comme B2.
- **ep-018, ep-018#0, ep-018#1, ep-018#4, ep-018#5 :** Forme du profil de B2 (une seule classe, V sous hypothèse, sans le point « meurtre figuré exigé ») ; hypothèse d'identité de la v3, comme le dit la justification : « Le profil d'une seule classe sous hypothèse est donc le plus juste, l'hypothèse d'identité étant la meilleure formulation. » B2 écrit une connaissance typique. Statut : etablie_sous_hypotheses, inchangé.
- **rq-011#7 :** Sans changement après examen. Le verdict retient X (B2) parce que Y (A) « ajoute une classe vide {} qui chevauche les deux autres ». La v3 n'a pas cette classe : comme B2, elle met la valeur citée dans la classe collective, et ses classes forment la même partition {distributive, collective}. Elle diffère de B2 par la seule ligne N d'auteur de la classe collective, gardée à dessein par l'adjudication v3 (« je garde les deux lignes ») et que le verdict ne discute pas. Le statut est le même.

## 5. Les éléments provisoires

Marqués `provisoire: "lacune_du_guide:<n>"` dans les fichiers de famille et dans le journal ; `<n>` est le groupe de
`synthese.md`, § 4. Ils seront revus quand la règle du guide sera écrite.
- **Total : 55**, dont 21 modifiés.
- `lacune_du_guide:1` (16) : rq-001#4, rq-005#3, rq-007#2, rq-011#5, rq-021#5, mn-001, mn-001#0, mn-001#2, mn-001#3, mn-002, mn-002#0, mn-002#3, mn-002#4, mn-013#1, mn-014#1, mn-015#1.
- `lacune_du_guide:1,5` (1) : rq-020#6 (modifié).
- `lacune_du_guide:2` (2) : rq-010#4, rq-013#4.
- `lacune_du_guide:3` (7) : rq-009, rq-009#0, rq-009#1, rq-009#3, rq-009#4, rq-009#5, rq-009#6.
- `lacune_du_guide:4` (2) : rq-008#4 (modifié), rq-015#3 (modifié).
- `lacune_du_guide:5` (6) : rq-020 (modifié), rq-020#0 (modifié), rq-020#1 (modifié), rq-020#4 (modifié), rq-020#5 (modifié), rq-020#3.
- `lacune_du_guide:6` (3) : ep-017#3 (modifié), ep-017#4 (modifié), ep-018#3 (modifié).
- `lacune_du_guide:7` (4) : ep-002 (modifié), ep-002#0 (modifié), ep-002#1 (modifié), ep-002#4 (modifié).
- `lacune_du_guide:8` (5) : ep-021 (modifié), ep-021#0 (modifié), ep-021#1 (modifié), ep-021#3 (modifié), ep-021#4 (modifié).
- `lacune_du_guide:9` (5) : mn-003, mn-003#0, mn-003#2, mn-003#3, mn-003#4.
- `lacune_du_guide:10` (2) : rq-013#3, mn-019#4.
- `lacune_du_guide:11` (1) : mn-001#4.
- `lacune_du_guide:12` (1) : rq-019#3 (modifié).

Les 47 verdicts de cause `lacune_du_guide` sont tous marqués, qu'ils modifient la référence ou non. S'y ajoutent 8
verdicts du 06/12 dont le rapport (§ 4) dit qu'ils tiennent sous une lacune encore ouverte : rq-019#3 (12), rq-020 et
ses variantes #0, #1, #4, #5 (5), rq-020#6 (1 et 5), ep-018#3 (6).

**Non marqués, mais rattachés à une lacune par la synthèse** (champ `question_liee` du journal) : rq-011#1 (lacune_du_guide:12), rq-014#4 (lacune_du_guide:4), ep-017 (lacune_du_guide:6), ep-017#0 (lacune_du_guide:6), ep-017#1 (lacune_du_guide:6), ep-017#5 (lacune_du_guide:6), ep-018 (lacune_du_guide:6), ep-018#0 (lacune_du_guide:6), ep-018#1 (lacune_du_guide:6), ep-018#4 (lacune_du_guide:6), ep-018#5 (lacune_du_guide:6), rq-003#1 (lacune_du_guide:12), ep-010#3 (lacune_du_guide:3).
Leur verdict a une autre cause (règle, écart mineur, ambiguïté) ; il s'applique sans réserve de provisoire.

## 6. Les réserves de forme de l'adjudicateur

Dans ces verdicts, l'adjudicateur retient une annotation mais dit qu'une partie de sa forme serait mieux écrite autrement.
Elles sont citées dans `reserve_de_l_adjudicateur` ; deux ont été suivies (ep-010#6, ep-018 et variantes, § 4), les
autres restent à reprendre quand le guide le permettra :
- **ep-021#3** (modifié) : « Le point de portée de X serait mieux écrit comme une hypothèse, mais le statut est le même. » (X = B2, retenu)
- **ep-024#2** (modifié) : « Le « perhaps » serait mieux écrit comme une hypothèse (décision 22) que comme un point de portée. » (X = B2, retenu)
- **rq-001#4** (sans changement) : « Le guide ne nomme pas cette sorte d'hypothèse ; Y l'appelle abduction, faute de mieux. »
- **rq-010#4** (sans changement) : « Y omet le point « semble », et son point de pluriel est sans effet. » (Y = A, retenu)

## 7. Les autres traitements

- **Les champs d'un élément modifié.** `statut_reference`, `profil`, `points`, `satisfactions_contextuelles` prennent la
  valeur adjugée. Le profil est écrit comme dans la v3 : les lignes du contexte principal dans `profil`, les autres dans
  `satisfactions_contextuelles`. `resultats_par_contexte`, `contexte_du_statut` et le statut sont lus par la précision
  1.1.1 (guide § 7, règle 1), règle vérifiée sur les 503 éléments de la v3 sans écart. `dependances` est vidé : la
  question de la v3 est tranchée par le verdict, et l'ancienne dépendance est dans `ancienne_valeur`. `source` vaut
  `adjudication_A_B2_29_11` ou `readjudication_noms_propres_06_12` ; `raison` donne le verdict et la justification de
  l'adjudicateur, avec les réfutations locales du 06/12 ; `historique` garde `statut_reference_v3` et `source_v3`.
- **rq-011#1 :** le verdict garde la lecture distributive (V). `paraphrase_infidele` passe de `true` à `false`, et
  `raison_infidelite` à `null` : la raison v3 (« efface la lecture distributive ») contredit le verdict.
- **Les éléments sans changement dont la dépendance v3 est désormais tranchée :** rq-002#2, ep-015#2, mn-007#1, mn-019#3. Leur valeur est la valeur adjugée ; le champ `dependances` est gardé tel quel.
- **Les éléments hors des 161 désaccords** ne changent pas. Ceux qui contredisent démontrablement D1, D3 ou la décision du
  06/12 sont listés dans `a_revoir.md`.

## 8. Les contrôles faits

- les 503 éléments des trois familles sont présents, dans le même ordre et avec les mêmes identifiants ;
- tout élément non modifié est identique à la v3, au champ `provisoire` près ;
- pour tout élément, le statut, `resultats_par_contexte` et `contexte_du_statut` suivent la règle par contexte ;
- le statut lu sur le profil adjugé est celui qu'annonce le gagnant, pour les 161 ;
- pour les verdicts X/Y du 06/12, l'annotation gagnante a le statut, les valeurs et les natures du profil de la réadjudication ;
- les fichiers de `reference/` sont inchangés (empreintes avant et après identiques, `MANIFESTE.json`).
- contrôles en échec : aucun.
