# Bilan de l'arbitre A3 : lot 03, second temps (guide v2.1, développement)

Rôle : arbitre A3 (adjudication). Sorties : `decisions/` (49 décisions, schéma decision-arbitre/2), `adjugees/`
(49 fiches, `annotateur` : `adjudication`), `regles_proposees.md` (A3-1 à A3-4). Les lectures premières sont intactes :
`sha256sum -c SCELLE_PREMIERE.sha256` passe pour les 50 fichiers, et l'empreinte du sceau vaut 0657178c…131c. Le journal
est inchangé (12b8b2da…a595). Décisions de l'orchestrateur appliquées : O-1 à O-14, dont O-13 et O-14, reçues en cours
de travail.

## 1. Validation (scripts du brouillon de A3)

- Fiches adjugées : 49/49 valides au schéma de la fiche, aux contrôles du § 10 et à R-F1 (`valider.py`).
- `q_ref` : il est recalculé à partir de Φ par un générateur pour toute lecture représentable dont Φ a changé
  (8 fiches). Ce générateur reproduit à l'identique le `q_ref` de toutes les lectures `representable_equivalente` des
  fiches X et Y, sauf 85464687 X, dont la requête est illisible.
- Décisions : 49/49 valides au schéma. Les contrôles portent aussi sur l'empreinte de la lecture première, l'existence
  des fiches, l'unité de la fiche adjugée, le nom du fichier, les éléments des points de marquage, l'absence de A3-n
  dans `regles`, et la notation des sources parent, sœurs et enfants.

## 2. Comptes par classement (88 points, 49 unités)

| classement | points | fiche fautive |
|---|---|---|
| erreur_annotation | 51 | X : 27 ; Y : 24 |
| erreur_des_deux | 24 | X et Y |
| desaccord_de_forme | 13 | — |
| intrinseque | 0 | — |
| lecture_ajoutee | 0 | — |

- **Par langue.** en (27 unités) : 23 erreurs d'annotation, 14 erreurs des deux, 10 désaccords de forme. fr (22 unités) :
  28 erreurs d'annotation, 10 erreurs des deux, 3 désaccords de forme.
- **Par nature de point.** Les 88 points comprennent 11 points de sorte (O-8, écrits `lN.phi`) et 11 points de marquage.
- **Marquage non relevé.** Deux points de marquage ne figurent pas au relevé, qui ne compare les marques que pour un Φ
  identique : 73D431 e3 et e4, et 73F29221 e9. Ils sont ajoutés à la main.
- **Aucune ambiguïté intrinsèque.** Les deux ambiguïtés que X ou Y avaient marquées seuls, 31AA2363 et 95A(ANCHISES)4,
  sont exclues par une source. L'unité 92L71 (en), où X et Y s'accordent sur deux lectures, reste à deux lectures.
- **L'unité 47F (44c59746), venue par O-4, n'a pas de désaccord.** Ses deux points sont classés `erreur_des_deux` après
  réouverture (O-14). Aucun point n'est classé « accord maintenu ».

## 3. Ventilation O-11 (règles du journal ou règles proposées A3-n : O-13)

| classement | texte du guide seul | avec une règle |
|---|---|---|
| erreur_annotation | 40 | 11 |
| erreur_des_deux | 13 | 11 |
| desaccord_de_forme | 13 | 0 |

- **Règles du journal citées.** R-9 (4 points), R-7 (2), R-14 (2), R-4 (1), R-13 (1), R-16 (1).
- **Règles proposées, citées dans le motif.** A3-2 (6 points), A3-4 (4), A3-1 (1), A3-3 (1).

## 4. Accords rouverts (O-9, O-14), comptés à part : 10 points dans 9 unités

**Venus par O-4.** Ces unités sont rouvertes sur le point non conforme, avec le journal en vigueur (O-14).
- 11H(SIMON) (en), point `constructions` : pas de D1. La variante de nom est une clé (règle A3-1).
- 47F (en), points `c1.fonctions` et `l1.representabilite` : R-9 exclut l'énumération. La fonction devient `autre`,
  avec une disjonction d'éléments autre ; la lecture est non représentable.

**Contre un texte explicite du guide (5.2, 3.1, 3.11, 5.3).**
- **Générique en un type composé** (le 4.9, plus le 5.2 quand l'autre langue dit le générique d'un mot) :
  - 11HH(PETRONILLA)82 (en) ;
  - 11H(ZENO)32 (en) ;
  - 11H(PETER CANISIUS)13 (en).
- 92C5911 (fr) : « enterrer vivant » en un seul prédicat, puisque les mots-clés le donnent entier.
- 11P32 (fr) : D1 sur tout le groupe et deux D13 tête élidée, comme l'exemple du 3.11.
- 11H(IGNATIUS) (en) : « of Loyola » est une origine, non une clé (5.3) ; les mots-clés donnent « Ignatius (St.) ».
- 11H(PETER)131 (fr) : l'énumération en union de types composés (3.1, 5.2).

**Biais à signaler.** Les 10 points rouverts retiennent tous la lecture première.

**Réouverture écartée.** 11H(BERNARD) (en) : l'accord sur la clé BERNARD OF CLAIRVAUX n'est pas rouvert, car les
mots-clés « Bernard of Clairvaux (St.) » appuient X et Y.

## 5. Accords contraires à une règle née après eux, non rouverts (O-10), pour la réannotation v2.2

- 11HH(PETRONILLA)82 (en) : lex:handling (R-16 donnerait lex:handle).
- 47C5 (en) : lex:smoothing, lex:polishing (R-16 donnerait lex:smooth, lex:polish).
- 73F29221 (fr) : D1 « de l'or et de l'argent » en énumération. R-9 l'exclut : chaque terme porte son article. X est
  « indéterminé » à R-F1 sur ce D1, mais Y est conforme et l'unité vient par ses désaccords, non par O-4 : O-14 ne
  s'applique donc pas. Le point est à confirmer par l'orchestrateur.
- 71H1531 (fr) : la harpe en rôle instrument (R-7 donnerait patient ; son exemple est « jouant un instrument »).

## 6. Ancrage (§ 6 du guide d'adjudication ; pointage à la main des 88 points, dans l'ordre alphabétique des identifiants, table `ancrage.tsv` du brouillon de A3)

- **Décision et lecture première.** La décision égale la lecture première sur 72 points sur 88 (82 %). La décision
  finale diffère de la lecture première sur au moins un point, ou sur un accord non rouvert, dans 22 unités.
- **Lecture première et fiches.** La lecture première s'accorde avec X sur 27 points (31 %), avec Y sur 31 (35 %), et
  avec aucune des deux sur 30 (34 %).
- **Écarts de la décision à la lecture première (16 points).** Sources principales :
  - les enfants contre le D7 (29) ;
  - le texte du 4.3 sur l'orientation et le nombre des themes (gabarits « ~ ») ;
  - le 5.13 et la règle A3-4 sur la sorte (« fer », « caution ») ;
  - le 5.3 sur l'Ordre des Jésuites ;
  - le 5.2 sur « fornication ».

Comme au pilote, la décision suit surtout la lecture première. Un second arbitre sur un échantillon reste à prévoir.

## 7. Unités non tranchées, doutes signalés

**Aucune unité n'est laissée sans décision. Trois points restent fragiles et sont signalés à l'orchestrateur.**

1. **Gabarits « … ~ générique » et « rubrique ~ X ».** Unités concernées :
   - 11H(LEO THE GREAT)1 ;
   - 11H(BLAISE)1 ;
   - 98C(CAMMA)7 ;
   - 98B(PYTHAGORAS)8 ;
   - 11H(PETER CANISIUS)13 ;
   - 11H(PETER)131.

   Les décisions appliquent la lettre du 4.3 : un theme par « ~ », de sujets ce qui précède et d'aspect ce qui suit.
   Elles appliquent aussi celle du 4.9 : le générique est un type de X, jamais un second référent. Il en résulte deux
   conséquences peu naturelles :
   - le générique figure dans l'aspect d'un theme ;
   - dans « specific aspects ~ St. Peter … », le saint n'est que dans l'aspect, donc non exigé figuré.

   Ma lecture première avait écrit autrement : un seul theme, de sujet X. C'est un point à régler en v2.2 (combinaison
   du 4.3 et du 4.9). Si l'orchestrateur juge que ce principe n'est pas tranché par le texte, ces 7 points (6 unités)
   deviennent une dépendance nommée.
2. **La sorte concept (règle A3-4).** C'est un critère général, que je propose et non le guide. Il décide 4 points :
   - 48C8543 ;
   - 92C5911 ;
   - 44G3191, « caution » : individu ;
   - 73D431.

   L'option contraire, juger « figuré ou non » d'après le sens du mot, donnerait concept pour « caution ».
3. **94B161, enfants (critère de l'orchestrateur).** Aucune lecture admissible ne couvre 94B1611, 94B1612 ni 94B1613 :
   ces enfants n'excluent rien. La lecture retenue est la scène, avec un contenu interdit non figuré (R-13) :
   `erreur_des_deux`.

   46E61 (télex) applique le même critère : l'enfant 46E611 exclut les lectures restrictives (morse exigé), parce que
   l'union du 2.1 le couvre. L'enfant 46E612 (poteaux) n'est couvert par aucune lecture et n'exclut rien.

## 8. Écarts entre mon validateur et les fiches des paquets

Mon validateur, sans contrôle d'annotateur, rejette 2 fiches X et 2 fiches Y.
- **11H(SIMON) X et Y.** R-F1 : variante_alternative sans union ni disjonction. Concorde avec le relevé (non conformes).
- **48C8543 X.** `q_ref` illisible : l'apostrophe de DELL'ARTE n'est pas échappée. Le relevé le signale aussi, par
  « traduction impossible ».
- **73D431 Y.** La source `enfants` de la lecture écartée n'a pas de notation (8.2 l'exige). Le relevé ne le signale
  pas ; la fiche adjugée ajoute la notation 73D431(...).
- **Écart inverse.** Mon contrôle R-F1 accepte 47F X et Y, et 73F29221 X, que le relevé dit « indéterminés ». Il
  vérifie l'existence d'une union portant sur les termes, non que ses `mots` couvrent l'étendue.

## 9. Conflit de schéma (réglé par O-13)

Le motif `^R-[1-9][0-9]*$` refuse A3-n dans `regles` et `regles_creees`. Les règles A3-n sont donc citées dans le
motif, sous la forme « [règles : A3-n] ». `regles_creees` est vide dans les 49 décisions, et les points concernés sont
comptés « avec règle » (§ 3).
