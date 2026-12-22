# Utilité de N : règle d'appariement (figée avant la mesure)

Rôle : ingénieur Python (outil de mesure expérimental, hors moteur). Protocole : `PROTOCOLE.md`
(sha256 f0410c4ec6bbb2f7bfdf2d0dd28274b919c0a51f65bc1082e0c2cc80281d434a), §§ 2 et 3. Cette règle est écrite et son
empreinte calculée (`EMPREINTE_REGLE.txt`) avant toute lecture de la sortie du lecteur sur la population et avant tout
appariement. Elle n'est plus modifiée. Un défaut découvert ensuite est documenté dans `DEFAUTS.md`, non corrigé.

**Exposition déclarée.** En cherchant la population, l'auteur de la règle a lu, avant de l'écrire, le titre, le sujet
et la description des trois cas positifs du banc R (FR et EN) et leurs codes d'étalon. La règle ne contient aucun mot
tiré de ces textes ; les tables manuelles (§ 6) viennent de la typologie X-ic bis seule.

## 1. Justification du langage

Python (protocole § 3 : expérimentation sans effet sur le moteur ; un composant retenu serait réécrit en Prolog).
La lecture des textes reste en Prolog : `scripts/lecteur.pl` appelle le lecteur du moteur sans le modifier.

## 2. Entrées

- `faits.tsv`, versions `lsg1910`, `kjv1769`, `ovide_fr_nisard1850` seulement. **Les versions Perseus d'Ovide
  (`ovide_lat_magnus1892`, `ovide_en_more1922`) sont exclues** (licence non tranchée).
- Le lecteur du moteur (`lire_entree/3`, `udpipe:analyser_lot/3`, `lire_la_figure/4`, genre `description`), appliqué :
  aux documents ; aux citations de `faits.tsv` retenues (en français pour `lsg1910` et `ovide_fr_nisard1850`, en
  anglais pour `kjv1769`) ; à la phrase `The <atome>.` pour chaque atome de participant ou d'objet.
- Pour U2 (b) et U3 seulement, en plus : `etudes_s9/XIC2/TYPOLOGIE_FINALE.tsv`, `etudes_s9/E3/FAITS_ICONO.tsv`,
  `etudes_s9/XIC2/CORRESPONDANCES_N.tsv`, et la table du § 6.
- Aucun autre lexique, aucune traduction, aucun WordNet.

## 3. Représentations

**Lemme normalisé** : minuscules, NFC. Lemmes toujours ignorés : be, have, do, être, avoir, faire, et les noms de
genre `nom_propre` (remplacé par le nom lui-même, assertion `nom/4`).

**Document.** Assertions du lecteur de portée `represente`.
- Événements : `evenement(V, L, _)` et `relation(R, E1, L, E2, _)` (lemme L). Participants d'un événement : lemmes des
  entités de `role(V, _, E)` ; pour une relation, E1 et E2. Agent : entités de `role(V, agent, E)`.
- Entités : lemmes de `entite/3` et noms de `nom/4`. Propriétés : lemme de `propriete/4`.
- `polarite neg` : l'assertion est mise à part (elle ne compte pas pour U1 ; elle sert à U2).

**Événement de N** = (épisode, version, identifiant `eK`).
- Lemmes d'événement EV : le premier mot de l'atome de type (`divide_garments` → `divide`), plus les lemmes des
  événements et relations lus dans la citation du fait `evenement`.
- Lemmes de participant P : pour chaque fait `role` de cet événement, les lemmes de l'atome (entités lues dans
  `The <atome>.` ; à défaut, les mots de l'atome sans `of, the, and, in, from, to, a`) plus les lemmes d'entités lus
  dans la citation du fait `role`. Agents : la même chose limitée au rôle `agent`.
- Accomplissement : les valeurs des faits `accomplissement`.

**Langue.** Les atomes de N sont anglais, les citations sont dans la langue de la version.
- Document anglais : atomes des trois versions retenues et citations `kjv1769`.
- Document français : atomes des trois versions (ils ne coïncident en pratique qu'avec des noms propres identiques) et
  citations `lsg1910` et `ovide_fr_nisard1850`.
- Asymétrie déclarée : un document anglais n'atteint les épisodes d'Ovide que par les atomes.

**Signature d'épisode** (par langue de document) : union des EV et P de ses événements, plus les lemmes des faits
`participant`, `objet` et `lieu` (atome et citation). PARTS(E) = les lemmes de participants, d'objets et de lieux.

**Spécificité.** df(l) = nombre d'épisodes (sur 20) dont la signature contient l. l est *spécifique* si df(l) ≤ 4.
idf(l) = ln(21 / df(l)).

## 4. U1 : épisodes candidats

Un épisode E est candidat pour un document si C1 ou C2.

- **C1 (événement et rôle).** Il existe un événement d du document (lemme ld) et un événement n de E tels que
  ld ∈ EV(n), un participant de d a un lemme lp ∈ P(n), lp ≠ ld, et ld ou lp est spécifique.
- **C2 (recouvrement).** Au moins 2 lemmes d'événement distincts du document sont dans les EV de E, au moins 2 lemmes
  d'entité distincts du document sont dans PARTS(E), et au moins 2 des lemmes ainsi appariés sont spécifiques.

**Score** : somme des idf des lemmes distincts appariés (événements dans EV de E, entités dans PARTS(E)).
**Faits invoqués** : les faits `evenement` et `role` des paires C1 ; en C2, les faits dont les lemmes ont été appariés.

**Ajouté par N** : aucun code de la sortie du moteur de statut ≥ conditionnel (`etabli`, `etablissable`, `candidat`,
`conditionnel`, `conditionnel_par_derivation`) n'est E ni une sous-notation de E. Sinon « déjà rendu ».

**Sous-notation** (partout, population comprise) : on retire du code les suffixes entre parenthèses (`(+…)` clé,
`(…)` nom) ; le code restant t est une sous-notation de E si t = E ou si E est un ancêtre de t par les liens `C` de
`notations.txt` (copie locale d'Iconclass). Le seul préfixe de chaîne ne suffit pas.

## 5. U2 (a) : écarts avec N

Pour chaque épisode candidat, sur les paires (d, n) où ld ∈ EV(n) et un participant de d est dans P(n) (sans exigence
de spécificité ; les n de toutes les versions de la langue sont réunis pour un même d).
- **Agent** : d a un agent de lemme a ∈ PARTS(E) ; les n réunis ont au moins un agent ; a n'est agent d'aucun.
- **Issue** : d affirmé, aucun des n n'est `accompli` et au moins un est `non_accompli`, `tente` ou `annonce` ;
  ou d nié et tous les n `accompli`.
- **Ordre** : non couvert (le lecteur ne produit pas d'assertion d'ordre).

## 6. U2 (b) : conventions et absences de composition

Pour chaque épisode candidat E, chaque fait F de E de classe `attribut_geste_figure_conventionnels` ou
`absence_de_composition` (23 faits). Il est mentionné si **tous** les groupes de lemmes de sa ligne sont présents
dans le document (un groupe = une disjonction ; lemmes d'entité, de nom, d'événement, de relation ou de propriété).
`NEG(g)` demande que g soit dans une assertion de polarité négative, ou que le document ait une relation `sans` ou
`without` dont une extrémité est dans g.

| fait | groupes |
|---|---|
| F018 | {christ, jesus, jésus} ; {alone, seul} |
| F028 | {mary, marie, virgin, vierge} ; {read, lire} |
| F029 | {mary, marie, virgin, vierge} ; {pray, prier} |
| F030 | {mary, marie, virgin, vierge} ; {alone, seul} |
| F033 | {mary, marie, virgin, vierge} ; {read, lire} |
| F034 | {woman, femme} ; {overhear, listen, écouter, entendre} |
| F042 | NEG {angel, ange} |
| F048 | NEG {joseph} |
| F049 | NEG {mary, marie, virgin, vierge} |
| F061 | {nicodemus, nicodème} ; {ladder, échelle} |
| F062 | {joseph} ; {ladder, échelle} |
| F099 | {christ, jesus, jésus} ; {alone, seul} |
| F104 | {eve, ève} ; {alone, seul} |
| F116 | {john, jean, baptist, baptiste} ; {lament, mourn, weep, pleurer, lamenter} |
| F122 | {christ, jesus, jésus} ; {banner, flag, bannière, étendard} |
| F128 | {christ, jesus, jésus} ; NEG {crown, thorn, couronne, épine} |
| F129 | {christ, jesus, jésus} ; {cross, croix} |
| F161 | {cupid, amor, putto, amour, cupidon} ; {disrobe, undress, déshabiller, dévêtir} |
| F162 | {grace, grâce} ; {disrobe, undress, déshabiller, dévêtir} |
| F164 | {apollo, sol, apollon, soleil} ; {appear, apparaître} |
| F186 | {andromeda, andromède} ; {cupid, amor, amour, cupidon} |
| F187 | {andromeda, andromède} ; {naiad, nymph, naïade, nymphe} |
| F189 | {medusa, gorgon, méduse, gorgone} ; {mirror, reflect, reflection, refléter, miroir, reflet} |

## 7. U3 : sous-notation que N favoriserait

Pour chaque épisode candidat E. Les sous-notations s (strictes) de E sont les `notation_source` de `FAITS_ICONO.tsv`.
Un fait F de s est *soutenu* par le document si l'un des événements `épisode:eK` de sa `reference_N`
(`CORRESPONDANCES_N.tsv`) forme une paire C1 (sans exigence de spécificité) avec un événement du document.
score(s) = nombre de faits soutenus. La sous-notation favorisée est le maximum s'il est > 0 et unique ; sinon
« aucune » (avec le motif : zéro ou égalité). Comparaison avec les codes d'étalon (figure et sujet) qui sont des
sous-notations de E : `identique`, `plus_generale` (s ancêtre d'un code d'étalon), `plus_specifique` (un code d'étalon
ancêtre de s), `differente`, ou `etalon_muet` (aucun code d'étalon sous E).

## 8. Coût

Par document : temps de lecture (analyse UDPipe et `lire_la_figure`), temps d'appariement, mémoire de crête du
processus ; à part, le coût unique de préparation de N.
