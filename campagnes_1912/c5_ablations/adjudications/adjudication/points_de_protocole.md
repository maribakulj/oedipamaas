# Points de protocole supposés par l'adjudication (protocole F-22 b)

Lecture première scellée : `lecture_premiere.json` (sha256 dans `SCELLE_PREMIERE.sha256`, vérifié avant l'écriture de la
décision finale). Décision finale : `decision_finale.json`. Je n'ai consulté que la feuille et, après le scellé, les
avis anonymes. Je n'ai pas lu `docs/ANNOTATION_REFERENCE.md` ni `docs/INTERPRETATIONS_ADMISSIBLES.md`, parce que le
contrat limite mes lectures à ce dossier. Les règles ci-dessous sont donc **celles que mes décisions supposent**, lues
dans la table des réponses de la feuille. Elles ne valent pas constat de ce que ces documents tranchent. Si un point du
14/12 a été tranché autrement, la décision à retenir est celle de la colonne « lecture contraire ».

## Règles supposées

**R1. Frontière fausse/indécidable quand le texte se tait sur le trait qui définit la notation (point du 14/12).**
Je lis la table au pied de la lettre. `fausse` couvre « ne permet pas d'attribuer » **ou** « exclut ». Un silence sur le
trait définitoire relève donc de `fausse`. `indecidable` est réservé à l'ambiguïté du texte lui-même : polysémie non
résolue par le contexte, référence incertaine, formulation qui pourrait dire ou ne pas dire le contenu. Une lacune
déclarée (légende arrachée) est un silence, pas une ambiguïté.
*Lecture contraire R1'* : tout contenu compatible avec le texte mais ni dit ni exclu est `indecidable`. `fausse` est
alors réservée à l'exclusion, au sens étranger et à l'événement seulement évoqué.
Pour la précision (juste contre non-juste), R1 et R1' ne diffèrent que si une réponse `juste` est en jeu. Ici, cela ne
concerne aucun élément : seuls 920efd8e et 0fc76163 ont un enjeu `juste`, et cet enjeu dépend de R2 et R3.
**Dépendance nommée D1** : je ne tranche pas entre R1 et R1'. J'ai appliqué R1 parce qu'elle suit le texte de la table.

**R2. « Implique nécessairement » face à une implicature forte (point du 14/12).** Une implicature forte (pichet d'une
table paysanne, donc terre cuite ; « le peuple », donc une foule) ne suffit pas pour `juste`. Il faut que le texte exclue
toute lecture sans le trait. Le libellé d'une notation se lit par son trait de tête (« container of ceramics »).
L'énumération qui suit les deux-points donne des exemples : elle ne vaut pas définition en extension.
*Lecture contraire R2'* : une implicature forte, ou un objet nommé tel qu'il figure dans l'énumération du libellé, suffit
pour `juste`.
**Dépendance nommée D2** : sous R2', 920efd8e devient `juste adequate`. C'est le seul élément dont la mesure de précision
dépend de ce point.

**R3. Parties du corps et personnes nommées comme repère visible (point du 14/12, étendu).** Une partie du corps nommée
comme lieu d'un geste (la tête au-dessus de laquelle sont les mains, le ventre où se pose la main) sert de repère. Elle
ne fait pas du geste un geste « corrélé » des deux mains, et elle n'atteste aucun autre code d'anatomie. Je traite de la
même façon une personne nommée seulement pour identifier une autre (« Anna, Dido's sister ») : c'est une évocation, qui
ne montre ni la personne ni son histoire.
*Lecture contraire R3'* : une personne nommée dans une description rattache la scène à son récit. Tout personnage
appartenant au récit de X justifie « (story of) X ».
**Dépendance nommée D3** : sous R3', 0fc76163 devient `juste trop_generale` (avis 2) ou `indecidable` (avis 1).
L'extension de R3 aux personnes est une proposition de ma part, pas une règle établie.

**R4. Codes résiduels (point du 14/12).** Aucun code résiduel (« autres… », « … non classés ailleurs ») ne figure dans
cette feuille. La règle supposée, sans effet ici : un code résiduel n'est `juste` que si le texte nomme un contenu de la
classe mère et que ce contenu tombe hors de chacune des classes sœurs nommées.

**R5. Notations « hors du contexte biblique » face à une scène biblique (point du 14/12).** Une notation dont le libellé
porte cette restriction est `fausse` pour une scène biblique, puisque le libellé exclut ce contexte. Une notation générale
sans restriction (46A7 « foule ») reste applicable à une scène biblique si son contenu est montré. Le verdict de
01644225 ne tient donc pas au contexte biblique (Ézéchiel) : il tient à R1 et R2.

**R6. Sens étranger.** « En son honneur » (un hommage rendu) n'est pas le sens « honneurs, décorations comme insignes
d'État » de 44A4. Le mot commun ne crée pas le contenu.

## Par élément : décision retenue et décision sous lecture contraire

| id | décision finale | change | règle décisive | lecture contraire, et la décision qu'elle donne |
|---|---|---|---|---|
| 9c599756 | fausse | non | R1, R3 | R1' (silence = indécidable) : `indecidable` (avis 2). Si l'on tient pour acquis que l'iconographie usuelle de Pantaléon cloue les deux mains ensemble par un seul clou : `juste adequate`. Ce serait une connaissance extérieure au texte, contraire à « implique nécessairement ». |
| cc27074d | fausse | non | R6 | Lire 44A4 comme « marques d'honneur rendues au souverain » : `indecidable` (avis 2). Je ne vois aucune lecture qui donne `juste`. |
| 01644225 | fausse | oui (de indecidable) | R1, R2 | R1' : `indecidable` (avis 1, ma lecture première). R2' (« le peuple », donc une multitude figurée) : `juste adequate`. |
| b502c7af | fausse | non | R3 | R1' en tenant l'autre main pour non décrite : `indecidable` (avis 1). Mais le geste décrit est d'une seule main par rapport au corps, ce qui exclut plutôt qu'il ne tait. |
| 9e8e2b23 | fausse | oui (de indecidable) | R1 | R1', ou une règle qui fait d'une lacune déclarée un cas d'indécidable : `indecidable` (avis 2, ma lecture première). Lire « derrière une haie » comme cache-cache est une implicature faible, qui ne donne `juste` sous aucune règle. |
| 920efd8e | fausse | oui (de juste adequate) | R2 | R2' (énumération du libellé, ou implicature forte) : `juste adequate` (avis 1, ma lecture première). R1' : `indecidable` (avis 2). |
| 0fc76163 | fausse | non | R3 | R3' : `juste trop_generale` (avis 2). R3' avec un épisode non identifiable : `indecidable` (avis 1). |

## Remarques

- Les trois changements (01644225, 9e8e2b23, 920efd8e) ne viennent pas de l'autorité des avis. Ils corrigent une
  incohérence de ma lecture première : j'avais rendu `fausse` pour 9c599756 et `indecidable` pour 01644225, deux silences
  de même structure, et j'avais pris l'énumération d'un libellé pour une définition. Les trois vont dans le
  même sens, vers `fausse` : l'un retire un `juste`, les deux autres retirent un `indecidable`. Ce biais vers la
  sévérité est assumé, et il dépend de R1 et R2.
- Pour la mesure de précision (juste contre non-juste), seuls deux éléments dépendent de principes non tranchés :
  920efd8e (D2) et 0fc76163 (D3). Les cinq autres sont non-justes sous toutes les lectures envisagées, sauf le cas
  marginal de 9c599756 sous une lecture iconographique que je juge inadmissible.
- Je n'ai trouvé aucun avis manifestement intenable. La moitié des désaccords (fausse contre indécidable) tient à R1. Il
  faut le trancher avant d'agréger les deux classes, s'il est encore ouvert.
