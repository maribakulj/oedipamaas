# La coordination des classes et des genres : règle et preuve (`coordination_de_classe`)

Décision D1, étape 0. Spécification : « Un « et » d'un libellé de classe exige ses termes », v0.2 (25/12). Ce document est
la preuve que demande le registre de renforcement (`docs/RENFORCEMENT_SUFFISANTE.md`, § 2, R2). La règle n'est inscrite au
registre qu'après la revue ciblée de cette preuve.

## 1. La règle

**Domaine.** Les libellés de type `classe` et `genre`, partie propre (pour une classe, ce qui suit le dernier « : »). Les
scènes, individus, récits, rubriques, gabarits, le contexte avant « : », les parenthèses, les marques de fréquence et le
facultatif déclaré ne changent pas.

**Segments et termes.** Le libellé est coupé en segments (virgules, points-virgules, coordinateurs), comme avant
(`definitions:segments_complets/3`). Une chaîne de coordination est un ensemble de mots reliés par la dépendance `conj`
(Universal Dependencies) ; ses coordinateurs sont les `cc` de ses membres.

- **R1.** Une chaîne dont un coordinateur a pour lemme `and`, `et` ou `&`, et dont les conjoints sont dans deux segments
  au moins, donne un terme exigé par segment qui porte un conjoint. Les virgules intérieures à la chaîne prennent son
  coordinateur. Un segment sans conjoint qui dépend d'un conjoint (en remontant ses têtes) appartient à son terme, comme
  alternative (« kings of Israel, Judah » à l'intérieur d'un terme). Un segment qui ne dépend d'aucun conjoint est
  **juxtaposé** à la coordination et reste une alternative de l'ensemble (R4).
- **R2.** `or`, `ou`, `and/or`, `et/ou` : inchangés (une alternative par terme).
- **R3.** Abstention : la suffisante ne change pas et la ligne est `partielle`, avec une raison nommée, quand
  (a) une même chaîne mêle coordinateurs conjonctif et disjonctif (« and/or » compte pour disjonctif) :
  `portee_coordination_ambigue` ;
  (b) la coordination dépend d'un marqueur d'exception ou de comparaison de la classe fermée `than, except, but, que,
  sauf, excepté, hormis` (`definitions:marqueurs_d_exception/1`) : le marqueur porte sur un conjoint, ou précède la
  coordination et porte sur un mot qui la domine ; le pronom « que » n'en est pas un : `coordination_sous_exception` ;
  (c) « X and Y », pour deux conjoints consécutifs (formes ou lemmes), est une entrée composée de la ressource lexicale
  chargée (WordNet en anglais, WOLF en français) : `coordination_figee`.
- **R4.** Juxtaposition sans coordinateur : inchangée (convention d'union).

**La condition suffisante.** Soit `X₁, …, Xₙ` (n ≥ 2) les lectures des termes, chacune la disjonction des lectures des
segments du terme, et `H` la disjonction des lectures des segments juxtaposés (vide pour une coordination seule). Avant :
`Q_u = H ∨ X₁ ∨ … ∨ Xₙ`. Après :

    Q_s = H ∨ (∃X₁ ∧ … ∧ ∃Xₙ)

Les variables de deux termes sont indépendantes : une variable qu'un contexte partagé mettrait dans les deux est renommée.
La personne héritée d'un récit (`v(personne)`) reste une seule variable. Les aspects de gabarit restent conjoints à
l'ensemble, comme avant. Pour un genre, chaque alternative d'un terme exige tous ses mots de genre, et les unités hors des
termes (parenthèses, aspects) restent des alternatives, comme avant.

**La condition nécessaire** ne change pas : c'est celle de l'union.

**Statut et note.** La ligne garde son statut et porte la note `renforcee(coordination_de_classe)` (F-28 ; au codage, au
plus `etablissable`). Les gardes existantes (C1, C5, etc.) et les étapes d'ensemble sont évaluées sur l'union, comme avant ;
C8 (collision de sœurs) et C9 (divergence des deux langues) repassent ensuite sur les suffisantes changées (R6 de F-28) et
leurs raisons nouvelles s'ajoutent. Aucune ligne ne gagne le statut `compilee` ; une ligne peut le perdre par cette seconde
passe (sur la base de développement du 25/12 : `11P31521` en et fr, `divergence_des_langues` : « monk, friar » reste une
union, « moines et frères » devient une conjonction).

## 2. La preuve

**Lectures admissibles.** Pour la coordination conjonctive : la conjonction `∃X₁ ∧ … ∧ ∃Xₙ` (lecture de la langue) et
l'union `X₁ ∨ … ∨ Xₙ` (convention d'Iconclass, hypothèse Q-A). Pour la juxtaposition : l'union (hypothèse Q-A, R4). Les
lectures admissibles du libellé sont donc

    Φ_c = H ∨ (∃X₁ ∧ … ∧ ∃Xₙ)        Φ_u = H ∨ X₁ ∨ … ∨ Xₙ

**(1) Q_s implique toute lecture admissible.** `Q_s = Φ_c`, donc `Q_s ⊑ Φ_c`. Si `Q_s` est vraie, soit `H` l'est (et
`Φ_u` aussi), soit tous les `Xᵢ` sont satisfaits, en particulier `X₁` (n ≥ 2), et `Φ_u` est vraie. Le renommage des
variables partagées donne exactement la formule `∃X₁ ∧ … ∧ ∃Xₙ` ; garder une seule variable aurait ajouté une identité que
le libellé ne dit pas.

**(2) La suffisante nouvelle implique l'ancienne** : `Q_u = Φ_u`, donc `Q_s ⊑ Q_u` par (1). La coordination seule
(`H` vide) est le cas de la spécification (§ 3) : la conjonction implique les deux lectures.

**(3) La nécessaire.** Elle n'est pas modifiée. Toute lecture admissible `Φ` implique `Φ_u`, et `Φ_u` implique la
nécessaire de l'union, comme avant : la règle n'exige rien de plus que `Φ` (INV-NEC).

**(4) Genre.** L'union d'un genre est la disjonction de tous ses mots de genre. Chaque terme est une disjonction
d'alternatives, chacune la conjonction non vide de ses mots : tout terme implique cette union, et la suffisante nouvelle
implique l'ancienne. La preuve (1) s'applique avec ces `Xᵢ`.

**Hypothèses de la preuve.** Ce sont celles sous lesquelles l'union était déjà certifiée, et la preuve ne les établit pas :

1. **La lecture d'un segment est celle de son terme.** Si la reprise d'un contexte partagé est incomplète (une tête commune
   à droite qui n'est pas reprise : « skin and venereal diseases » lu « skin » et « venereal disease »), `Xᵢ` est plus
   faible que le terme de la langue. `Q_s ⊑ Q_u` reste vrai (on n'est jamais plus faible qu'avant), mais `Q_s` peut ne pas
   impliquer la conjonction des termes tels que la langue les dit.
2. **La chaîne `conj` de l'analyse est celle de la phrase.** Un conjoint que l'analyse ne rattache pas reste une
   alternative (juxtaposé, ou à l'intérieur d'un terme) ; `Q_s ⊑ Q_u` reste vrai, l'implication de la conjonction complète
   non.

**Exclus du domaine.** L'identité d'apposition, l'expression figée, la portée sous exception et la portée mêlée le sont par
R3 ou R4.

## 3. Limites connues

- **R4, à transmettre au coordinateur.** Les libellés de classe et de genre dont les segments ne sont séparés que par des
  virgules ou des points-virgules restent lus en union : 1 800 lignes en anglais (116 `compilee`), 1 684 en français
  (91 `compilee`). Cette union est la convention d'Iconclass, une hypothèse au sens de Q-A, non une lecture établie.
- **R3 (c) dépend de la couverture de la ressource.** L'exemple de la spécification, « flint and steel », n'est pas une
  entrée de WordNet 3.0 : 41B111 reçoit la suffisante conjonctive. Elle reste `partielle` par C1 (le français « briquet »
  n'a qu'un segment). Une expression figée que la ressource ignore et que C1 ne signale pas serait lue comme une
  conjonction : la suffisante exige alors ses deux mots, plus que l'union d'avant.
- **R3 (b) prend « que » sans distinguer sa fonction** : « en tant que », « pour que » provoquent aussi l'abstention
  (retrait seulement).
- **Un « et » que l'analyse ne met dans aucune chaîne `conj`** (mot mal étiqueté, citation latine) reste lu comme avant.
  Sur la base de développement du 25/12, aucune de ces lignes n'est `compilee`.
- **Les définitions** (`definitions_index`, projection historique) n'ont pas de raison d'abstention : en cas de R3 elles
  gardent l'union, comme avant.

## 4. Où la règle s'applique

| Lieu | Rôle |
|---|---|
| `definitions:analyser_coordination/4` | chaînes, abstentions, termes et segments juxtaposés |
| `definitions:definition/3` | un groupe exigé par terme ; `coordination_de_classe(K, Union)` dans les contraintes |
| `definitions:exigences_en_union/2` | l'union, lue par le typage de K (`adaptateur_iconclass:definition_classe/3`) |
| `requetes_iconclass:compiler/3` | la suffisante, la note, les abstentions |
| `requetes_iconclass:version_union/3` | dans le lot (`compiler_tout.pl`), l'union des lignes que la règle change, pour les étapes d'ensemble |
| `requetes_iconclass:corriger_coordination/3` | la suffisante, la note et les abstentions après C8, C9, C14 et les lots 2 et 3 ; C8 et C9 repassent ensuite |

La note est émise par le code ; tant que le registre est vide, `compiler/3` lève `regle_hors_registre` sur toute ligne que
la règle renforce (R3 de F-28 : ni repli, ni ligne silencieuse).
