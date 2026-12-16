# Règles proposées par l'arbitre A8 (lot 08, vague 4)

Le journal `journal_regles_dev.md` (R-1 à R-36) est figé pendant la vague (O-12). Les règles ci-dessous sont proposées
au format du § 5 de `GUIDE_ADJUDICATION.md`. Les décisions les citent dans leur motif (« règle A8-k »), et leur champ
`regles` ne porte que des R-n (O-13). Chaque règle ne vise qu'un critère réellement appliqué à une décision du lot 08.
Elles reprennent, pour la plupart, des critères généraux de ma lecture première (`difficultes_premiere.md`, § 3), écrits
ici comme règles plutôt que laissés en pratique implicite.

## A8-1

- **Énoncé.**
  - Le cas visé : un groupe nommé par la notation (« 98C(SPARTAN WOMEN) »), que le libellé désigne par un nom commun
    suivi d'une origine (« the women of Sparta »).
  - La clé de la notation reste la première clé, telle quelle (5.3, point 1), même si elle contient l'origine.
  - La désignation du libellé ne donne pas de clé : le nom commun est un `type` sur le référent du groupe, et l'origine
    une `relation` (`lex:of`, `lex:de`) du groupe vers un référent de lieu.
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.3 (clés, point 2 ; « une origine n'est pas une clé ») et § 3.7.
- **Motif.**
  - Le point 2 du 5.3 demande « le nom tel que le libellé l'écrit » ; la même section dit qu'une origine n'est pas une
    clé.
  - Quand la désignation du libellé est un nom commun suivi d'une origine, les deux phrases se contredisent.
  - Les fiches divergeaient : une clé « WOMEN OF SPARTA », ou un type et une relation d'origine.
- **Date et unité d'origine.** 15/12/2026 ; f86b15b3 (98C(SPARTAN WOMEN)4, en).
- **Unités où elle est appliquée.** f86b15b3 (point `l1.phi`, `erreur_annotation` de X). Cohérente avec b7b082f8
  (11H(ANTONY OF PADUA)81, fr), décidée par le texte du 5.3 seul.
- **État.** `proposee`.

## A8-2

- **Énoncé.** Un mot composé à trait d'union (« rain-storm ») est un seul mot, non un groupe de mots : il donne un seul
  type composé (`lex:rain_storm`). Le test « un mot ou plusieurs ? » du 5.2, qui demande une source, ne vaut que pour
  un groupe de mots séparés par des espaces.
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.2 (normalisation : « les traits d'union deviennent un souligné » ;
  « un mot ou plusieurs ? »).
- **Motif.**
  - La normalisation du 5.2 suppose des lemmes à trait d'union (`lex:pear_tree`), mais le test « un mot ou plusieurs ? »
    ne dit pas s'il s'applique à eux.
  - Une fiche décomposait « rain-storm » en type `lex:storm` et propriété `lex:rain`, sur la foi de mots-clés séparés.
    Or « rain » n'est pas un adjectif.
- **Date et unité d'origine.** 15/12/2026 ; d1762503 (96B431, en).
- **Unités où elle est appliquée.** d1762503 (point `l1.phi`, `erreur_annotation` de Y).
- **État.** `proposee`.

## A8-3

- **Énoncé.**
  - Le cas visé : un nom d'état ou de sentiment (« la pitié de l'empereur », « suffering of X »), dont le complément
    en « de », « of » est celui qui éprouve l'état.
  - Il se range avec les noms d'action du 2.1 et du 5.6 : « de » suivi d'une figure n'y fait pas de D4 ; dans Φ, le
    complément prend le rôle du 5.6.
  - Un nom de qualité ou d'attribut possédé (« la gloire du Seigneur ») n'est pas visé : il garde le D4.
- **Paragraphe complété.** GUIDE_ANNOTATION § 2.1 (D4 : « quand la tête n'est pas un nom d'action ») et § 5.6 (noms
  d'action, dont « suffering of X »).
- **Motif.**
  - Le 2.1 n'exclut du D4 que le nom d'action ; le 5.6 range pourtant parmi eux des noms d'état, quand le complément
    « subit l'état » (« death of X », « suffering of X »).
  - Les fiches divergeaient sur « la pitié de l'empereur » : un D4, ou un nom d'état sans D4.
- **Date et unité d'origine.** 15/12/2026 ; 21d3c13e (98B(SABINUS, J.)61, fr).
- **Unités où elle est appliquée.** 21d3c13e (point `constructions`, `erreur_annotation` de Y).
- **État.** `proposee`.

## A8-4

- **Énoncé.**
  - Le cas visé : une clé de notation que le motif `cle_nom` refuse à cause d'une virgule (« SABINUS, J. »,
    « AQUILIUS, M'. »), ce que décrit l'erratum E-3.
  - La fiche de référence écrit cette clé sans la virgule, le reste gardé tel quel (« SABINUS J. », « AQUILIUS M'. »).
    Elle reste la première clé (5.3, point 1) ; les formes du libellé suivent.
  - Un désaccord sur cette seule clé se compare modulo la clé (E-3). C'est un désaccord de forme, non une erreur.
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.3 (ordre des clés) ; erratum E-3 ; R-2 (le cas de « & »).
- **Motif.**
  - E-3 constate le défaut du schéma et ne dit pas comment écrire la clé.
  - Les fiches l'omettaient, l'écrivaient sans virgule, ou ne gardaient que son premier mot.
  - Retirer la seule virgule est l'écriture qui perd le moins de la clé de notation.
- **Date et unité d'origine.** 15/12/2026 ; 21d3c13e (98B(SABINUS, J.)61, fr).
- **Unités où elle est appliquée.** 21d3c13e et 8d339fd6 (98B(AQUILIUS, M'.)8, fr), un point `l1.phi`
  `desaccord_de_forme` chacune.
- **État.** `proposee`.

## A8-5

- **Énoncé.** Le complément infinitif d'un verbe de tentative (« essayer de », « tenter de », « try to ») est un
  contenu non figuré : un référent `concept`, rôle `theme`, de type le contenu (`lex:exciter_la_pitié`). Ni son
  événement ni ses participants ne sont écrits. C'est l'extension de R-13 (verbes d'incitation et d'ordre) aux verbes
  de tentative. Elle vaut a fortiori quand le libellé dit l'échec (« en vain »).
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.6 (discours rapporté) ; R-13, R-25.
- **Motif.**
  - L'action tentée n'est pas dite accomplie : l'écrire comme un événement l'affirme figurée, et « essaie en vain »
    la nie.
  - Faire une locution des deux verbes (`lex:essayer_d_exciter`) sort du 5.2, qui ne garde ensemble que les mots
    d'une locution verbale.
  - Les deux fiches divergeaient entre ces deux écritures.
- **Date et unité d'origine.** 15/12/2026 ; 21d3c13e (98B(SABINUS, J.)61, fr).
- **Unités où elle est appliquée.** 21d3c13e (point `l1.phi`, `erreur_des_deux`).
- **État.** `proposee`.

## A8-6

- **Énoncé.**
  - Le cas visé : un complément prépositionnel d'un verbe qui n'a pas de rôle dans la liste fermée et qui n'est pas un
    lieu ; par exemple, la source d'une information (« Cérès apprend de la nymphe Aréthuse »).
  - Il s'écrit par une `relation` `lex:<préposition>` de l'événement vers le complément (5.7 : de la tête vers le
    complément).
  - Il ne s'écrit ni par une relation de la figure sujet, ni en empruntant les rôles d'un autre verbe (« tell » de
    l'autre langue).
  - Le sujet du verbe actif reste l'agent (5.6).
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.6 (rôles), § 5.7 (sens des relations) ; R-3 (qui ne vise que les
  lieux).
- **Motif.**
  - R-3 fait partir de la figure la relation d'un complément de lieu. Il ne dit rien d'un complément qui n'est pas un
    lieu.
  - Les fiches écrivaient soit les rôles du verbe de l'autre langue, soit une relation de la figure. Une relation de
    la figure fait de la nymphe un complément de Cérès (« Cérès d'Aréthuse »).
- **Date et unité d'origine.** 15/12/2026 ; e692b636 (92M136, fr).
- **Unités où elle est appliquée.** e692b636 (point `l1.phi`, `erreur_des_deux`).
- **État.** `proposee`.

## A8-7

- **Énoncé.** Un verbe pronominal garde son pronom au lemme : « se remplit » donne `lex:se_remplir`, « s'élève »
  `lex:s_élever`. Un désaccord sur ce seul lemme est un désaccord de forme.
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.2 (verbes à l'infinitif ; « une locution verbale garde ses mots »).
- **Motif.**
  - Le 5.2 met les verbes à l'infinitif, sans dire si le pronom réfléchi en fait partie. Le pronom change pourtant le
    sens (« élever » / « s'élever »).
  - Les fiches écrivaient `lex:remplir` ou `lex:se_remplir`.
- **Date et unité d'origine.** 15/12/2026 ; 22847b7f (71E13852, fr).
- **Unités où elle est appliquée.** 22847b7f (point `l1.phi`, `desaccord_de_forme`). Dans 3a2fcbb7
  (11H(BENEDICT)531, fr), X et Y s'accordent sur `lex:briser` pour « se brise ». L'accord est antérieur à la règle :
  il n'est pas rouvert (O-10).
- **État.** `proposee`.
