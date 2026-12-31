# La coordination des classes et des genres : règle et preuve (`coordination_de_classe`)

**État (27/12) : option désactivée par défaut (`--coordination-classes`), aucune activation.** La mesure sur le banc n'a
tenu ni le critère 1 ni le critère 2 bis (`docs/mesures/COORDINATION_DE_CLASSE_2612.md`). Tout ce qui suit décrit la règle
telle qu'elle s'applique sous l'option ; sans elle, ni la règle ni son entrée au registre n'existent.

Décision D1, étape 0. Spécification : « Un « et » d'un libellé de classe exige ses termes », v0.2, amendée en v0.3
(amendements A1 à A9, après la revue ciblée du 25/12), puis complétée (A11 à A13, après la seconde revue ciblée du
26/12 ; A15 ; A16, après la mesure sur le banc du 26/12 ; A19, après la mesure de la v0.6 ; A20 et A21, qui restreignent A19
et retirent A18 ; A22, après la revue ciblée de la v0.8, qui restreint A21, nomme les partages bloqués par A20 b) et précise
la lecture distribuée ; A23, précisions d'A22 ; A24, qui retire A23 (1), `partage_non_distribue` restant une raison
bloquante, et complète les limites). Ce document est la preuve que demande le registre de
renforcement (`docs/RENFORCEMENT_SUFFISANTE.md`, § 2, R2). La règle n'est inscrite au registre qu'après la revue ciblée
de cette preuve.

## 1. La règle

**Segments et termes.** La partie propre d'un libellé de `classe` (ce qui suit le dernier « : ») ou de `genre` est
coupée en segments aux virgules, points-virgules et coordinateurs (`definitions:segments_complets/3`). La lecture
conjonctive est celle du libellé : **tous les termes de la liste**. L'analyse syntaxique (Universal Dependencies) ne la
définit pas ; elle sert à reconnaître qu'une liste est coordonnée par « et », et la ligne n'est pas `compilee` quand
l'analyse n'en rend pas compte en entier.

- **R1.** Une chaîne `conj` dont un coordinateur (`cc`) a pour lemme `and`, `et` ou `&`, et dont les conjoints sont dans
  deux segments au moins, donne un terme exigé par segment qui porte un conjoint. Dans une liste à un seul coordinateur,
  placé avant son dernier terme, les virgules prennent ce coordinateur (A16 borne ainsi R1).
- **A16, juxtaposition de coordinations.** « father and child, man and child » : chaque coordinateur conjonctif ferme un
  groupe, et la virgule (ou le point-virgule) qui suit un groupe fermé sépare deux alternatives, sauf si un coordinateur
  la suit immédiatement (« A, B, and C » reste une liste). Après une telle virgule, un reste qui n'a pas de coordinateur
  (« A and B, C, D ») est une juxtaposition : un terme par alternative. La suffisante est la disjonction des conjonctions,
  `(father ∧ child) ∨ (man ∧ child)`, et la ligne est `partielle` (`coordination_incomplete`). Les groupes sont lus dans
  le texte (`definitions:grouper_les_termes/4`) : qu'UD fasse une chaîne ou plusieurs ne change rien. La même lecture
  vaut pour un seul coordinateur qui n'est pas devant le dernier terme : « A and B, C » donne `(A ∧ B) ∨ C`.
- **A21 et A22 (D1), comitatif et coordination (A21 remplace A18).** Quand les mots lus d'un libellé (la partie définie,
  après le dernier « : ») portent un comitatif (lemme `with` ou `avec`, classe grammaticale fermée,
  `definitions:comitatifs/1` ; le marqueur d'option « with or without » n'en est pas un), qu'une chaîne conjonctive relie
  deux segments, et qu'après le comitatif une virgule ou un point-virgule **qu'aucun coordinateur ne suit** ouvre un autre
  segment (un mot vient après elle), le groupement est tenu pour ambigu : abstention, comme R3. La suffisante est
  l'union, la ligne est `partielle`, raison `coordination_portee_comitative`. C'est le mécanisme d'A16 : le comitatif peut
  fermer un groupe, et seul un tel séparateur ferait d'un groupe fermé une alternative. La condition se lit sur le texte
  et ne regarde aucun rattachement (`definitions:separateur_apres_un_comitatif/2`). Sans ce séparateur (« father with son
  and daughter »), tous les groupements exigent tous les termes : R1, puis A19, s'appliquent.
- **A19, lecture distribuée.** Un dépendant (`amod`, `nmod`, `acl`, ou `obl` et `advcl` à `case`) d'un conjoint, dont
  tous les mots sont avant le premier conjoint ou après le dernier (ponctuation non comptée) d'une même chaîne dans un
  même groupe, est ambigu entre portée locale et portée partagée : chaque terme de la coordination le requiert, sauf
  (A20 b) un conjoint qui a déjà un dépendant direct de même étiquette UD entière (`nmod:poss` n'est pas `nmod`), lu comme
  un parallélisme (« les vierges sages et les vierges folles ») ; le porteur du dépendant le garde toujours
  (`definitions:porte_deja/4`). **A22 (D2)** : chaque fois qu'A20 b) refuse ainsi un partage, la ligne est `partielle`,
  raison `partage_non_distribue`, même si le terme reçoit le dépendant par un autre de ses conjoints (`94H2453` en) ; aucun
  mot de métalangage n'est traité à part. Ne se distribuent pas : un dépendant placé entre deux conjoints, un dépendant qui
  porte une disjonction, un dépendant d'une région de fréquence ou de facultatif ou d'un segment marqué (A3) ; une liste
  disjonctive ne distribue rien. Classes seulement : un mot de genre est un prédicat sur l'œuvre, et les unités d'une
  définition ne sont liées à aucun référent, la conjonction les requiert déjà toutes.
- **Ce que le dépendant apporte (A22, C1).** Pour le terme de conjoint `C`, `Δ` est la différence entre deux lectures du
  segment de `C` par le lecteur des textes (`requetes_iconclass:apport/12`) : celle de l'analyse où `D` est rattaché à
  `C` (ce seul rattachement est modifié), restreinte aux conditions liées à `C`, moins la lecture sans ce changement,
  privée de ce qui décrit les mots de `D`. Le terme est repris **tel qu'il est compilé** : ni les conditions ni les noms
  du conjoint ne sont relus. Une condition déjà dite (la même, ou un nom de la même variable dont la liste recoupe la
  sienne) n'est pas ajoutée ; un nom que `D` apporte prend la liste que la compilation donne à la même variable (les noms
  d'un même individu, héritage compris).
- **Terme à plusieurs alternatives (A22, C2).** Un terme dont plusieurs segments sont lus est la disjonction `B₁ ∨ … ∨ Bₖ`
  de leurs formules. La condition distribuée est posée sur le terme de chaque alternative
  (`requetes_iconclass:branche_distribuee/7`) : tel quel dans celle qui parle de `C` ; dans une alternative qui n'en parle
  pas (un segment rattaché sous lui), sur le référent de ce segment, `C` étant remplacé par la variable de son mot de tête.
  Cela vaut pour un dépendant reçu d'un autre terme (son `Δ`) et pour ce que la compilation lit, sur le segment de `C`,
  d'un dépendant que le terme porte lui-même (`requetes_iconclass:lu_du_porteur/12` : les conditions liées à `C` que la
  lecture du segment n'a plus quand `D` est détaché et ses mots retirés). Les dépendants sont posés un à un. Quand le
  segment contient des mots de `D` qui sont les siens (l'alternative est le dépendant, le contient ou en fait partie) ou
  n'a pas un référent unique : un dépendant reçu est posé tel quel, `C` restant libre dans l'alternative ; l'alternative
  ne reçoit rien d'un dépendant du porteur. Un mot de `D` que la reprise du contexte partagé a seulement recopié dans le
  segment n'est pas le sien : ce sont les segments avant la reprise (`definitions:segments_de_base/2`) qui en jugent. Ce
  que la compilation ne lit pas du dépendant du porteur (son `Δ`, moins ce qu'elle en lit) reste conjoint **à côté de la
  disjonction** (A23, 6).
- **R2.** `or`, `ou`, `and/or`, `et/ou` : inchangés (une alternative par terme).
- **R3.** Abstention : la suffisante ne change pas et la ligne est `partielle`, avec une raison nommée, quand
  (a) une même chaîne mêle coordinateurs conjonctif et disjonctif (« and/or » compte pour disjonctif) :
  `portee_coordination_ambigue` ;
  (b) la coordination dépend d'un marqueur d'exception ou de comparaison de la classe fermée `than, except, but, que,
  sauf, excepté, hormis, à part` (`definitions:marqueurs_d_exception/1`) : le marqueur porte sur un conjoint, ou précède
  la coordination et porte sur un mot qui la domine ; le pronom « que » n'en est pas un :
  `coordination_sous_exception` ;
  (c) « X and Y », pour deux conjoints consécutifs (formes ou lemmes), est une entrée composée de la ressource lexicale
  chargée (WordNet en anglais, WOLF en français) : `coordination_figee`.
- **R4.** Juxtaposition sans coordinateur : inchangée (convention d'union).

**La condition suffisante.** Soit `X₁, …, Xₙ` (n ≥ 2) les lectures des termes et `H` la disjonction des lectures des
segments juxtaposés. Avant : `Q_u = H ∨ X₁ ∨ … ∨ Xₙ`. Après : `Q_s = H ∨ (∃X₁ ∧ … ∧ ∃Xₙ)` ; sous A16, les termes sont
répartis en groupes `G₁ … Gₘ` (m ≥ 2) et `Q_s = H ∨ ⋁ⱼ ⋀ᵢ∈Gⱼ ∃Xᵢ` (un groupe d'un seul terme lu y est ce terme ; si
aucun groupe n'a deux termes lus, la suffisante reste l'union).
Sous A19, `Xᵢ` devient `Xᵢ ∧ Δᵢ` pour les termes qui reçoivent le dépendant (A20 b), où `Δᵢ` est ce qu'il apporte au
terme `i` ; quand `Xᵢ` est une disjonction, `Δᵢ` est posé dans chaque alternative (§ 1, A22 C2). Les variables de deux
termes sont indépendantes : une variable qu'un contexte partagé mettrait dans les deux est renommée. La personne héritée
d'un récit (`v(personne)`) reste une seule variable. Pour un genre, chaque alternative d'un terme exige tous ses mots de
genre.

**La condition nécessaire** ne change pas : c'est celle de l'union.

**Statut et note.** Une suffisante changée porte la note `renforcee(coordination_de_classe)` (F-28 ; au codage, au plus
`etablissable`). La note ne change pas le statut ; les raisons de la coordination (R3, § 2) le font. Les gardes
existantes (C1, C5, etc.) et les étapes d'ensemble sont évaluées sur l'union, comme avant ; C8 (collision de sœurs) et C9
(divergence des deux langues) repassent ensuite sur les suffisantes changées (R6 de F-28) et leurs raisons nouvelles
s'ajoutent. Aucune ligne ne gagne le statut `compilee`. Une ligne `non_prise_en_charge` ou `invalide` ne change pas : ni
suffisante, ni note, ni raison (A6).

## 2. Le domaine de la preuve

La preuve du § 3 (1) vaut pour les lignes qui restent `compilee` avec la note. Chaque exclusion est nommée ici.

| Exclusion | Ce que fait la règle | Raison |
|---|---|---|
| **A1** segment juxtaposé à la coordination (`H ≠ ∅`), segment rattaché sous un conjoint, ou terme dont aucun segment n'est lu | suffisante renforcée gardée quand deux termes au moins se lisent, ligne `partielle` | `coordination_incomplete` |
| **A2** un « and », « et », « & » qu'aucune chaîne à coordinateur conjonctif ne couvre (un conjoint avant, un conjoint après) | ce « et » ne change pas la suffisante ; ligne `partielle`. Un « et » écrit devant ou après un segment marqué relève d'A13, non d'A2 | `coordination_non_analysee` |
| **A3, A12** segment marqué : un conjoint, ou tous ses mots pleins de tête (ceux dont la tête est hors du segment), dans une région de fréquence ou de facultatif (`necessaire_separee:regions_facultatives/3`, F-5 a), et aucun conjoint hors de la région | n'est jamais un terme ; juxtaposé à la coordination, de même qu'un segment qui ne dépend d'un terme qu'à travers lui : `91E73` fr donne `sanctuaire ∨ (Deucalion ∧ Pyrrha)`. Le rattachement que l'analyse donne au segment marqué n'y change rien : un « cc » d'une région, ou rattaché à un mot d'un segment marqué, est ignoré, et la liste lit dans le texte le coordinateur écrit devant le segment marqué, hors région (le « ou » de « with or without » et de « or not » est un marqueur, pas un coordinateur). S'il reste deux termes, ils sont exigés ; une liste dont le seul « et » est dans la région reste lue en union | `coordination_incomplete` (A1) quand des termes restent exigés ; voir A13 |
| **A13** un « et » a un conjoint sous une marque (« X and sometimes Y ») : une chaîne conjonctive entre deux segments en a un dans la région ; ou un « et » est écrit devant ou après un segment marqué ; ou un segment marqué est mis à part d'une coordination lue | retrait seulement : la suffisante est celle que donnent les autres règles | `coordination_sous_frequence` |
| **A4, A11** genre dont la définition a des unités hors de la partie propre (aspects de gabarit, parenthèses, héritage) | ligne **entièrement hors domaine** : suffisante et définition inchangées, ni conjonction, ni note, ni raison de la coordination | aucune |
| **A16** juxtaposition de coordinations | disjonction des conjonctions de chaque groupe, ligne `partielle` | `coordination_incomplete` |
| **A19** dépendant hors de l'étendue d'une coordination | distribué à chaque terme qui n'a pas déjà un dépendant de même étiquette ; le statut ne change pas, la note reste | aucune |
| **A20 b, A22 D2** partage refusé à un conjoint qui a déjà un dépendant de même étiquette | ce conjoint ne reçoit rien ; ligne `partielle` | `partage_non_distribue` |
| **R3 a, b, c** | abstention : suffisante inchangée, ligne `partielle` | `portee_coordination_ambigue`, `coordination_sous_exception`, `coordination_figee` |
| **A21, A22 D1** coordination, comitatif, puis virgule ou point-virgule sans coordinateur ouvrant un segment | abstention : suffisante inchangée (union), ligne `partielle` | `coordination_portee_comitative` |
| **R4** juxtaposition sans coordinateur | inchangée | aucune |
| scènes, individus, récits, rubriques, gabarits, contexte avant « : », parenthèses | inchangés | aucune |

**Ce que A1, A2, A11 et A13 garantissent.** Sur une ligne `compilee` qui porte la note, `H` est vide, chaque terme est un
seul segment porteur d'un conjoint, chaque terme a une lecture, chaque « et » du texte (hors région de A3) est couvert par
une chaîne conjonctive, aucune chaîne conjonctive n'a de conjoint dans une région de A3, aucun segment marqué n'est mis à
part, aucun « et » n'est écrit à côté d'un segment marqué, la liste n'est pas une juxtaposition de coordinations (A16), et
un genre n'a aucune unité hors de la partie propre. Un segment que l'analyse laisse hors de la chaîne est signalé (A1), de même qu'un « et » qu'aucune
chaîne ne couvre (A2) et qu'une chaîne sous fréquence ou possibilité (A13).

**A11 retire tout, y compris les raisons.** Un genre hors domaine reste tel qu'avant la règle : s'il était `compilee` en
union, il le reste, même avec un « et » (limite, § 5).

**Ce qui n'est pas garanti pour une ligne `partielle`.** Sous A1, `Q_s = H ∨ (∃X₁ ∧ … ∧ ∃Xₙ)`, ou une conjonction dont
un terme est une disjonction : elle implique `Q_u` (la règle ne fait que retirer), mais **pas** la conjonction de tous
les termes. La note y marque un changement de suffisante, non une preuve. Au codage, la suffisante établie d'une ligne
`partielle` donne au plus `candidat`, jamais un code, comme avec l'union.

## 3. La preuve

**Lectures admissibles**, sur le domaine, les termes du libellé étant ses segments `T₁ … Tₙ` :

    Φ_c = ∃T₁ ∧ … ∧ ∃Tₙ          (lecture de la langue : tous les termes de la liste)
    Φ_u = T₁ ∨ … ∨ Tₙ            (convention d'Iconclass, hypothèse Q-A)

**(1) Q_s implique toute lecture admissible.** Sur le domaine, chaque segment porte un conjoint et donne un terme : la
lecture `Xᵢ` du terme est celle du segment `Tᵢ`, et `Q_s = ∃X₁ ∧ … ∧ ∃Xₙ = Φ_c`. Donc `Q_s ⊑ Φ_c`. Si `Q_s` est vraie,
`X₁` est satisfait (n ≥ 2), donc `Φ_u` l'est : `Q_s ⊑ Φ_u`. Le renommage des variables partagées donne exactement cette
formule ; garder une seule variable ajouterait une identité que le libellé ne dit pas. Pour une classe à aspects de
gabarit, `Q_s = Φ_c ∧ G`, où `G` désigne les aspects, conjoints avant la règle comme après : `Q_s` implique toujours `Φ_c`
et `Φ_u`.

**(2) La suffisante nouvelle implique l'ancienne**, sur le domaine et hors du domaine : `H ∨ (∃X₁ ∧ … ∧ ∃Xₙ)`, même
quand un terme illisible manque à la conjonction, implique `H ∨ X₁ ∨ … ∨ Xₙ`. De même sous A16 : chaque disjonct
`⋀ᵢ∈Gⱼ ∃Xᵢ` a au moins un terme, donc implique `X₁ ∨ … ∨ Xₙ`. A16 ne garantit rien de plus : `Q_s` n'y implique pas la
conjonction de tous les termes, et la ligne n'est jamais `compilee` avec la note.

**(3) La nécessaire** n'est pas modifiée. Toute lecture admissible implique `Φ_u`, et `Φ_u` implique la nécessaire de
l'union, comme avant : la règle n'y exige rien de plus (INV-NEC).

**(4) Genre.** L'union d'un genre est la disjonction de tous ses mots de genre. Chaque terme est une disjonction
d'alternatives, chacune la conjonction non vide de ses mots : tout terme implique cette union. (1) et (2) s'appliquent
avec ces `Xᵢ`. Sur le domaine, la définition n'a aucune unité hors de la partie propre : un genre qui en a (aspects,
parenthèses, héritage) garde la disjonction de ses `genre(…)`, et la règle ne la change pas (A11). Sans cette
exclusion, une alternative hors des termes établirait seule la suffisante, qui n'impliquerait pas `Φ_c` (contre-exemple
de la seconde revue : « landscapes and seascapes » avec un aspect « portraits »).

**(5) La lecture distribuée** (A19, A20 b, A22). Soit une coordination de termes `T₁ … Tₙ` et un dépendant `D`, hors de
son étendue, que l'analyse rattache au seul terme `T_h`. Soit `R` les termes qui reçoivent `D` : `h`, et les autres termes
dont le conjoint n'a pas de dépendant direct de même étiquette UD. `T avec D` désigne : pour le porteur `h` à un seul
segment, son terme tel que la compilation le lit (`D` sur le segment de son conjoint) et ce qu'elle n'en lit pas ; pour
un autre terme à un seul segment, le terme compilé et ce que `D` apporte à son conjoint ; pour un terme à plusieurs
alternatives, porteur ou non, la disjonction des `(Bₖ avec D)`, `D` portant sur le référent de chaque alternative (pour
le porteur, ce que la compilation ne lit pas de `D` est conjoint à côté de la disjonction). Deux lectures :

    Φ_loc = ∃T_h^loc ∧ ⋀_{i ≠ h} ∃Tᵢ                (portée locale, celle de l'analyse)
    Φ_par = ⋀ᵢ ∃(Tᵢ avec D)                          (portée partagée)

`T_h^loc` est le terme porteur tel que l'analyse le lit. Quand `h` a un seul segment, c'est `T_h avec D`. Quand il a
plusieurs alternatives, c'est `(B_J avec D) ∨ ⋁_{k ∉ J} Bₖ`, où `J` désigne les alternatives qui parlent du conjoint `C`
auquel l'analyse rattache `D` : la portée locale ne demande rien de `D` aux autres (ce que la compilation ne lit pas de `D`
est, là aussi, conjoint à côté de la disjonction). `Φ_par`, elle, porte `D` sur le référent de chaque alternative.

La suffisante distribuée est `Q_d = ⋀_{i ∈ R} ∃(Tᵢ avec D, lu par le moteur) ∧ ⋀_{i ∉ R} ∃Xᵢ`.

- `Q_d ⊑ Φ_loc` : `h ∈ R`, sous l'hypothèse 6. Dans les autres alternatives du porteur, `Q_d` peut exiger `D` là où la
  portée locale ne l'exige pas (elle ne le fait pas au (iii) ci-dessous) : elle n'en est que plus forte. L'énoncé vaut pour
  `T_h^loc` ; porter `D` sur chaque alternative du porteur, comme dans `Φ_par`, le rendrait faux sur les lignes du (iii)
  (`73A622` en).
- `Q_d` implique la suffisante sans A19, `⋀ᵢ ∃Xᵢ` : chaque formule, ou chaque alternative, est la formule compilée à
  laquelle des conditions sont conjointes, jamais retirées ni remplacées. (1) à (4) valent donc encore, et l'inclusion
  dans la suffisante d'avant la règle aussi.
- Quand `R` contient tous les termes, `Q_d = Φ_par` (hypothèse 6), **sauf** dans les trois cas suivants, où `Q_d` exige
  de `D`, dans une alternative, moins qu'une condition posée dans celle-ci, jamais plus. Dans (i) et (ii), `C` y est libre
  et seule l'existence d'une entité qui porte `D` est exigée ; dans (iii), rien n'y est exigé de `D` :
  (i) `D` reçu est posé tel quel, parce que le segment contient des mots de `D` qui sont les siens ou n'a pas de référent
  unique (`92L714` fr, « … des centaures » : l'alternative « hostiles des centaures » du terme « relations » est le dépendant
  lui-même) ; (ii) le porteur a plusieurs alternatives et la compilation ne lit pas tout `D` : ce reste est posé à côté
  de la disjonction (sur la base : `11P31`, `43A425`, `71F61`, `71U431`, `73F` et `94L3112` en anglais, `94L3112` en
  français, soit 7 lignes, toutes `partielle`) ; (iii) l'alternative du porteur est le dépendant, le contient ou en fait
  partie, ou n'a pas de référent unique (« … agressives, hostiles de Jupiter » : l'alternative « hostiles de Jupiter »
  du terme « activités » ; sur la base : 19 lignes, toutes `partielle`, chacune avec une alternative qui est le
  dépendant, le contient ou en fait partie (en fait partie : « embracing », membre du dépendant coordonné, dans `73A622`
  en ; « culte », mot du dépendant « associé à son culte », dans `92L251` fr) : `73A622` en ; `73C7454`, `91B1114`,
  `92B14`, `92B24`, `92B34`, `92B44`, `92B54`, `92C44`, `92D14`, `92D414`, `92G44`, `92H14`, `92L14`, `92L251`, `92L54`,
  `94M4`, `94P4`, `94R4` en français). Un terme à plusieurs alternatives n'existe que sur une ligne `partielle` (A1).
- Sinon (`R` ne contient pas tous les termes) `Q_d` **n'implique pas** `Φ_par` : que la portée partagée ne soit pas une
  lecture pour un terme qui a déjà son propre dépendant de même relation est l'hypothèse 7, non une preuve. La ligne est
  alors `partielle` (`partage_non_distribue`).

`Φ_par` n'exige pas que les termes partagent le même référent du dépendant (« des roses et des lys dans un vase » ne
demande pas le même vase) : chaque terme a ses variables.

**(6) A21 ne garantit que l'union.** Sous l'abstention, restreinte par A22 (D1), `Q_s = Q_u`, la suffisante d'avant la
règle, et la ligne est `partielle` : comme sous R3, rien de plus n'est garanti. Hors de l'abstention, un libellé à
comitatif est traité comme tout autre : (1) à (5) s'appliquent, avec l'hypothèse 8.

## 4. Les hypothèses

**Partagée avec l'union** (elle conditionnait déjà la suffisante d'avant) :

1. Les concepts que la lecture donne à un mot (lemmes, types, propriétés) sont ceux du libellé.

**Propres à la règle.** L'union n'en dépend pas : toute analyse et toute coupe des mêmes mots donnent une disjonction.

2. Ce que l'analyse relie par `conj` sont des termes distincts de la liste, et non une apposition ou une reprise d'un même
   référent. La lecture « un même x est X et Y » (« king and priest », adjectifs coordonnés sur une même tête) n'est pas
   rangée parmi les lectures admissibles par la spécification ; la question n'est pas tranchée.
3. La lecture d'un segment est **tout** son terme. Si la reprise d'un contexte partagé est incomplète (« skin and venereal
   diseases » lu « skin » et « venereal disease »), la conjonction exige la lecture incomplète : `Q_s` peut ne pas
   impliquer les termes tels que la langue les dit, alors que l'union n'en demandait qu'un.
4. La coupe en segments sépare les termes. Deux termes restés dans un même segment sont exigés ensemble (leurs mots sont
   tous requis) ; un terme coupé en deux donne un segment sans conjoint (A1) ou un « et » non couvert (A2).
5. Les tables fermées (marqueurs de R3 b, régions de A3, comitatifs de A21) et la ressource lexicale (R3 c) couvrent
   les cas qu'elles visent.
6. La différence entre les deux lectures du segment du conjoint, avec et sans le rattachement de `D`, est ce que la
   langue attribue à `D` sur ce conjoint. La relecture n'ajoute aucune condition qui ne vienne que des mots du conjoint
   : ses conditions et ses noms sont ceux de la compilation ; les noms que `D` apporte prennent les listes compilées.
   Une condition ajoutée peut en revanche porter un nom composé du lexique que `D` forme avec les mots d'un conjoint :
   `25G49` en (reçu : « artificial plants and flowers », « flowers » reçoit le type « artificial flower ») et `31E113`
   en (porté : « last » forme « last word » avec « words », et ce type est posé sur « nuncupate »). Un mot de `D` que le
   lecteur ne lie pas au conjoint (ou un autre membre d'un dépendant lui-même coordonné, qui reste un terme à part)
   n'est pas requis du terme. Pour le porteur, ce que la compilation lit de `D` est la différence entre la lecture du
   segment avec `D` et sans lui (`D` détaché). Dans une alternative sans le conjoint, le référent sur lequel `D` porte
   est le mot de tête du segment.
7. (A20 b) Un terme qui a déjà un dépendant direct de même étiquette UD que `D` est en parallèle avec le porteur de `D`,
   qui ne porte pas sur lui. Quand c'est faux (un complément réellement partagé à côté d'un complément propre de même
   étiquette), la suffisante est plus permissive que le libellé. **L'hypothèse est réfutée sur des lignes réelles**
   (revue de la v0.8) : « activités et relations agressives, hostiles de X » (16 lignes fr : `91B1114`, `92B14`, `92B24`,
   `92B34`, `92B44`, `92B54`, `92C44`, `92D14`, `92D414`, `92G44`, `92H14`, `92L14`, `92L54`, `94M4`, `94P4`, `94R4`), où
   l'analyse place « hostiles » au-delà de l'autre conjoint et où ni « hostile » n'est exigé des relations, ni
   « agressif » des activités ; « military clothing and other equipment » (`45C2` en) et « autres phénomènes et événements
   mystérieux » (`13A37` fr), où la portée partagée est une lecture possible. Ces lignes sont `partielle`
   (`partage_non_distribue`) : aucune n'est certifiée.
8. (A22, D1) Sans virgule ni point-virgule libre après le comitatif, tous les groupements des termes exigent tous les
   termes.

## 5. Limites connues

- **A16 ne voit que le texte.** Une coordination emboîtée dans un complément, une suite d'adjectifs ou une phrase ont la
  même forme qu'une juxtaposition de coordinations et sont lues comme elle. Cas réels de la base : `43C8` « grounds,
  fields and accomodations for sports, games and physical performances » (jeux et performances sont compléments
  d'« accomodations ») ; `43A425` fr « décoration et illumination des rues, places, etc. » (`places` devient une
  alternative) ; `94L4` fr « activités et relations agressives, hostiles d'Hercule » (le nom seul devient une
  alternative) ; `94A61` fr « Médée et ses douze compagnes, déguisées et portant …, entrent dans Iolcos » (la suffisante
  redevient l'union) ; `95A(…)4` fr (définitions seules, la requête est un gabarit). La suffisante implique toujours
  l'union et la ligne est `partielle` ; elle exige moins que la version précédente de la règle.
- **A16 et les libellés à un seul coordinateur.** `11B22` et `11B23` (« hand, cross and dove »), qu'A16 cite parmi les
  cas réels, n'ont qu'un coordinateur, placé avant le dernier terme : R1 s'applique, tous les termes sont exigés.
  `42B741` fr porte « avec » et une virgule libre après lui : il reçoit l'abstention de A21 et reste lu en union.
- **Segment après la virgule rattaché sous un conjoint** (« Mercury and Herse, daughter of Cecrops » analysé en
  apposition) : ce n'est pas un terme de la chaîne, il reste une alternative du conjoint qui le porte (A1), et le résultat
  dépend là du rattachement.

- **A21 lu sur le texte.** Toute virgule ou tout point-virgule libre après le comitatif compte, que le segment qu'il
  ouvre soit ou non un terme de la liste : « … together with the judging Christ, 'Deesis' » (`11U4` en) et « … with others,
  Elisabeth present » (`73B83211` en) restent en union. Les genres qui portent les deux (`11S11`) sont hors domaine (A11).
  Les lignes touchées sont listées dans la mesure.
- **A19 suit la position, pas le sens.** Un dépendant placé après le dernier conjoint est distribué même quand le sens le
  dit local, si le terme qui le reçoit n'a pas de dépendant de même étiquette (hypothèse 7). La suffisante est alors plus
  forte (un code manqué, jamais un code de plus). Inversement, A20 b) retient un dépendant réellement partagé devant un
  complément propre de même étiquette : la suffisante est alors plus permissive que le libellé.
- **Troisième exception de (5)** (inscrite, non changée ; A24) : sur les 19 lignes du § 3 (5) (iii) (1 en, 18 fr, toutes
  `partielle`), l'alternative du terme porteur est le dépendant, le contient ou en fait partie, et n'en reçoit rien.
  Elle complète la limite des 7 lignes du (ii) (A23, 6).
- **`31E113` en** (inscrite, non changée ; A24). « last words and last favours, nuncupate » : « last » est lu dans le nom
  composé « last word » ; l'alternative « nuncupate » du porteur exige donc le type « last word », condition plus forte que
  le mot « last ». C'est la différence des deux lectures du segment (hypothèse 6), la même que pour un dépendant reçu.
- **`42B113` en** (A23, 5 ; défaut antérieur de `main`, hors de la règle). La définition de « father with son and
  daughter » (`definitions_index`) ne nomme pas « son » : elle exige « father » et « daughter ». La suffisante et la
  nécessaire de la requête le nomment.
- **A19 et dépendant coordonné.** « positions et gestes des bras et des mains » : « des bras » est distribué aux
  positions, « des mains » reste un terme à part (comme avant), sans lien avec les positions.
- **A19 et l'étendue.** Les conjoints sont ceux de la chaîne : le dépendant d'un gouverneur de la coordination (« head of
  a man and a woman ») n'est pas distribué.
- **Genre hors domaine (A11).** Un genre à aspects, à parenthèses exigées ou à personne héritée garde l'union, sans
  raison : un « et » de sa partie propre y reste une alternative, y compris sur une ligne `compilee`.
- **R4, à transmettre au coordinateur.** Les libellés de classe et de genre dont les segments ne sont séparés que par des
  virgules ou des points-virgules restent lus en union : 1 800 lignes en anglais (116 `compilee`), 1 684 en français
  (91 `compilee`), mesure de la v0.2. Cette union est la convention d'Iconclass, une hypothèse au sens de Q-A.
- **Expression figée absente des ressources.** R3 (c) dépend de la ressource chargée. Une expression que WordNet et WOLF
  ignorent est lue comme une conjonction : la suffisante exige alors ses deux mots, plus que l'union d'avant. La garde C1
  en couvre une part, sans garantie.
- **Marqueurs hors de la classe fermée** (« apart from », « besides », « outre »…) : la coordination qu'ils gouvernent
  est lue comme une conjonction. La suffisante implique toujours l'union.
- **R3 (b) prend « que » sans distinguer sa fonction** : « en tant que », « pour que » provoquent aussi l'abstention
  (retrait seulement).
- **A3 ne voit que les marques de la table de F-5 (a)** (fréquence, « with or without », « or not », « not necessarily »,
  « at will »). Une autre marque de possibilité ne soustrait rien.
- **Type absent des ressources.** Une conjonction dont un terme a un type que la ressource ignore est pratiquement
  insatisfaisable : le code est perdu (retrait). Ces suffisantes sont listées dans la mesure (A8) comme défauts de
  lecture antérieurs.
- **Les définitions** (`definitions_index`, projection historique) n'ont pas de raison : sous R3 et A2 elles gardent
  l'union, sous A1 et A13 elles gardent les groupes renforcés quand il en reste deux.

## 6. Où la règle s'applique

| Lieu | Rôle |
|---|---|
| `definitions:analyser_coordination/5` | chaînes, abstentions, régions facultatives, termes, segments juxtaposés, « et » non couverts, « et » sous fréquence |
| `definitions:grouper_les_termes/4` | A16 : les groupes d'une juxtaposition, lus sur les virgules du texte |
| `definitions:separateur_apres_un_comitatif/2` | A21, A22 D1 : l'abstention, sur les mots lus |
| `definitions:dependants_partages/5`, `porte_deja/4` | A19, A20 b) : les dépendants à distribuer, et les partages refusés (A22 D2) |
| `requetes_iconclass:conditions_distribuees/10`, `apport/12`, `lu_du_porteur/12`, `branche_distribuee/7` | A19, A22 C1 et C2 : ce que le dépendant apporte à chaque terme et à chaque alternative |
| `definitions:segments_marques/4`, `chaines_hors_des_marques/7` | A12, A13 : les segments marqués ; les chaînes lues sans dépendre de leur rattachement |
| `definitions:genre_hors_domaine/2` | A11 : les genres qui ont des unités hors de la partie propre |
| `necessaire_separee:regions_facultatives/3` | les régions de fréquence et de facultatif (lecture seule de la table de F-5 (a)) |
| `definitions:definition/3` | un groupe exigé par terme ; sous A16, la forme conjonctive (un groupe par choix d'un terme dans chaque coordination) |
| `definitions:exigences_en_union/4` | l'union, recalculée, lue par le typage de K (`adaptateur_iconclass:definition_classe/3`) |
| `requetes_iconclass:compiler/3` | la suffisante, la note, les raisons |
| `requetes_iconclass:version_union/3` | dans le lot (`compiler_tout.pl`), l'union des lignes que la règle change, pour les étapes d'ensemble |
| `requetes_iconclass:corriger_coordination/3` | la suffisante, la note et les raisons après C8, C9, C14 et les lots 2 et 3 ; C8 et C9 repassent ensuite. Viennent ensuite FCR (`fidelite:corriger_complements/2`), qui lit la suffisante finale, puis R3 : coordination, puis FCR, puis R3 |

La note est émise par le code ; tant que le registre est vide, `compiler/3` lève `regle_hors_registre` sur toute ligne que
la règle renforce (R3 de F-28 : ni repli, ni ligne silencieuse).
