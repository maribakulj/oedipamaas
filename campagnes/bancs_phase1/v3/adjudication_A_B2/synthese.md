# Adjudication B2 : synthèse (rôle : semantic-auditor, mission 2)

Ce document porte sur 161 désaccords de niveau (a), jugés à l'aveugle d'après le guide, les fondements et les décisions du 29/11 (§ 3.13). Le détail de chaque élément est dans `adjudication.json` (même ordre que `entree.json`).

## 1. Les comptes

**Par verdict et par famille**

| verdict | reference_quantification (52) | espace_partie_temps (63) | modalite_negation_contextes (46) | total |
|---|---|---|---|---|
| `X` | 25 | 31 | 12 | 68 |
| `Y` | 16 | 28 | 21 | 65 |
| `aucune` | 0 | 0 | 1 | 1 |
| `depend_noms_propres` | 11 | 4 | 12 | 27 |
| `indecidable` | 0 | 0 | 0 | 0 |

**Par cause et par famille**

| cause | rq | ep | mn | total |
|---|---|---|---|---|
| `lacune_du_guide` | 18 | 11 | 18 | 47 |
| `ecart_mineur` | 5 | 23 | 7 | 35 |
| `noms_propres` | 11 | 4 | 12 | 27 |
| `regle_29_11` D1 | 9 | 13 | 3 | 25 |
| `regle_29_11` D3 | 7 | 9 | 2 | 18 |
| `regle_29_11` D4 | 0 | 1 | 0 | 1 |
| `erreur_X` | 0 | 2 | 3 | 5 |
| `erreur_Y` | 0 | 0 | 1 | 1 |
| `ambiguite_du_texte` | 2 | 0 | 0 | 2 |

- **Aucun désaccord ne relève de D2.**
- **Les écarts mineurs (35)** sont de trois sortes :
  - un point de portée là où il faut une hypothèse (décision 22) ;
  - le champ `contexte` (le rêve nommé par la définition, l'état d'origine) ;
  - la dimension d'un point ou la nature d'une hypothèse.
- **Dans 36 verdicts `X` ou `Y`, les deux annotations ont le même statut synthétique.**
- **Les 44 verdicts `regle_29_11`** ont tous la même forme : l'une des annotations suit une règle d'avant le 29/11.
  - **D1 :** une réfutation locale (une négation sur un référent, l'unicité du défini, une converse, un « portrait double ») est prise pour un F global.
  - **D3 :** un ancrage projeté ou préparatoire est rendu F par l'exclusivité des ancrages, ou V comme « phase préparatoire en cours ».

## 2. Confiance basse (21)

- **rq-008#4 :** « the three Graces » face à deux Grâces.
- **rq-011#1 :** le passif à sujet indéfini singulier et la lecture distributive.
- **rq-015#3 :** la présupposition « his two daughters ».
- **rq-019#3 :** « saint Jean » dans une scène de Salomé, point d'identité ou non.
- **ep-002#3 :** une hypothèse redondante.
- **ep-014, #0, #1, #2, #4 :** la dimension du point et la nature de l'hypothèse.
- **ep-018, #0, #1, #3, #4, #5 :** « before Cain slays Abel », l'ordre des registres et l'identité.
- **ep-019#2 :** la nature de l'hypothèse.
- **ep-019#3 :** une incompatibilité de lieu, contextualisée.
- **mn-007#1 :** une distinction documentaire face à un type (« apostle »).
- **mn-015#3 :** « already lies on the stone », une incompatibilité ou seulement un ancrage.
- **mn-019#4 :** l'inscription d'une base postérieure.

## 3. La question ouverte : les éléments qui en dépendent (27)

**Les éléments.**
- rq-004#6
- rq-018#4, rq-019#3
- rq-020, #0, #1, #2, #4, #5, #6
- rq-022#4
- ep-004#3, ep-006#4, ep-018#3, ep-019#3
- mn-005, #0, #3, #4
- mn-007#1
- mn-015#3, mn-016#1
- mn-017, #0, #3, #5
- mn-019#3

Chacun donne l'annotation correcte sous les deux options, `le_nom_ne_ferme_pas` et `le_nom_ferme`.

**Le critère retenu, sans trancher.** Un élément en dépend si la réfutation porte sur une figure désignée par un nom propre, et si elle couvre toutes les variables de la condition nécessaire, une fois ce nom tenu pour fermant. Si une variable non nommée reste ouverte, l'élément ne dépend pas de la question et vaut N sous les deux options. C'est le cas de la colombe (ep-005#2), du lion (ep-007#2), du bélier (mn-006#1), de la massue (rq-016#2) et de la femme (ep-024).

**Un effet à signaler.** Si le nom ferme, un point d'identité sur un nom partiel (« St John ») rend `divergent` des scènes évidentes du Baptiste (rq-020 et ses variantes, rq-018#4, rq-019#3). La classe « Évangéliste » y devient F par distinction documentaire. Cette conséquence peut peser dans la décision.

## 4. Les lacunes du guide, par question

1. **Les assertions modalisées** (16 éléments : rq-001#4, rq-005#3, rq-007#2, rq-011#5, rq-021#5, mn-001, #0, #2, #3, mn-002, #0, #3, #4, mn-013#1, mn-014#1, mn-015#1).
   - **La question.** « perhaps », « sans doute », « probably » et « on peut voir » donnent-ils V sous hypothèse ou N ? De quelle nature est l'hypothèse ?
   - **Ce que j'ai fait.** J'ai suivi la décision 22 des fondements : une prémisse graduée fait une hypothèse d'une sorte propre, non un choix de lecture. V sous hypothèse.
   - **Ce que le guide ne fait pas.** Il ne mentionne pas cette décision et n'a pas de nature pour cette hypothèse. Les annotateurs l'appellent `abduction` ou en font un point de portée, d'où six écarts mineurs de plus.
2. **« seem », « appear »** (rq-010#4, rq-013#4, et la série mn-002). La décision 22 en fait un point, de modalité ou d'apparence, mais le guide n'en dit rien.
3. **L'appartenance d'un individu nommé au groupe d'un pluriel défini** (rq-009 et 6 variantes). Pierre parmi « the apostles » est-il un postulat de K* ou une hypothèse ? Liée : « St Peter » est-il un apôtre par K* (ep-010#3) ?
4. **Les présuppositions et les nombres des libellés.**
   - « the three Graces » et « the twelve apostles » exigent-ils autant de figures (rq-008#4, rq-014#4) ?
   - « his two daughters » est-il une condition à établir (rq-015#3) ?
   - Un numéral nu (« with ten apostles ») vaut-il « exactement n » au sens de D1 (b) (rq-014#4) ?
5. **« the Lamb »** demande-t-il l'Agneau de Dieu, qu'un « lamb » figuré n'atteigne que sous identification (rq-020#3) ?
6. **« before Y » dans un libellé** demande-t-il seulement que Y suive, ou que Y soit figuré (ep-017#3, ep-017#4, ep-018) ?
7. **La partie et le tout.** Un grand mât fait-il un voilier ? Frapper le mât, est-ce frapper le navire (ep-002 et 3 variantes) ? La décision 37 n'est pas reprise dans le guide.
8. **Les sources citées qui racontent** (ep-021 et 4 variantes). La décision 16 fait du chemin un point. Le guide se contente d'écarter « une source qui raconte ».
9. **La tradition d'identification face aux attributs dits** (mn-003 et 4 variantes). Valeur citée seule, ou en plus une identification d'auteur sous hypothèse ?
10. **Les titres et les inscriptions.** Un titre seul, ou une inscription postérieure, peut-il fonder une identification sous hypothèse par le lien typique de la décision 20 (rq-013#3, mn-019#4) ?
11. **Les connaissances typiques non suggérées par le texte.** Faut-il les porter au profil quand les indices sont dits (mn-001#4) ?
12. **Ce qui fait un point d'ambiguïté.** Une préférence grammaticale forte en fait-elle un, ou en exclut-elle la valeur (rq-003#1, rq-011#1 ; décision 39 contre guide § 2) ? Un nom partiel est-il un point même quand la scène désigne un seul porteur (rq-019#3) ?

## 5. Ce que les règles du 29/11 ne couvrent pas, ou couvrent mal

- **D1 (b) et les formes de quantification.** D1 (b) énumère « seul », « exactement n » et « aucun autre ». Il ne dit pas si « au nombre de deux » (rq-008#4, que j'ai admis), un numéral nu (rq-014#4) ou un genre comme « portrait double » (rq-006#3) en sont.
- **La fermeture par un nom propre.** C'est la question ouverte (§ 3). Une variante n'est pas couverte non plus : un nom dans une alternative de l'auteur (« soit Judith, soit Tomyris », mn-019#3 ; « soit Martin, soit Nicolas », mn-007#1).
- **D3 ne parle que des ancrages d'événements.** Il ne dit pas si un état résultant visé (« se dévêtent » face à « nude », rq-008#5) ou un état incompatible au même moment (« already lies on the stone », mn-015#3 ; « passes along the road », ep-019#3) fonde un F par D4. La frontière entre « ancrage » et « incompatibilité attestée » reste à fixer.
- **Une tension entre D3 et le guide.** Le guide v1.1 (§ 7, règle 2) renvoie encore à l'ontologie, qui « range la phase préparatoire dans l'en cours ». D3 le contredit. Plusieurs annotations ont suivi le guide : rq-002#4, rq-015#4, ep-015#4, ep-019#5 et mn-009#3. Le texte du guide devrait être aligné.
- **D4 et les types.** La « distinction documentaire réellement pertinente » est définie pour un individu que la requête demande. Elle ne dit pas ce qu'il en est quand la requête demande un type dont les membres sont documentés (« apostle », mn-007#1).
- **Les pertes matérielles.** Les décisions ne disent pas si une perte (un avant-bras manquant, une coque perdue) est une figuration contraire ou un silence (ep-010#6, ep-002). J'ai jugé que c'est un silence.

**Aucune escalade bloquante.** Les points ci-dessus sont des dépendances ou des lacunes nommées, à trancher par la propriétaire.
