# Guide d'annotation : choisir les sens d'un mot en contexte (jeu SEL), version 0.1

Version d'essai, destinée au pilote et à un sous-ensemble à part ; elle n'est jamais essayée sur le jeu lui-même.

## 1. La tâche

Chaque **occurrence** est un mot marqué `⟦mot⟧` dans la description d'une œuvre ou d'un objet, accompagné d'une liste de sens proposés. Vous dites, **pour chaque sens**, si le texte l'admet pour ce mot, puis, pour l'occurrence entière, si un sens manque. Plusieurs sens peuvent convenir.

**Vous voyez** le texte, le mot marqué, sa forme, son lemme, sa catégorie grammaticale et la liste des sens. Chaque sens est décrit, selon les cas, par une glose anglaise (WordNet) et des mots anglais, des mots français, des définitions du Wiktionnaire, ou les seuls libellés d'un thésaurus (AAT). L'ordre des sens est tiré au hasard : `rang_affichage` ne signifie rien.

**Vous ne voyez pas**, et vous ne cherchez pas, le rang, l'origine ou le score d'un sens, le titre de l'œuvre, ni le travail de l'autre annotateur. Ne discutez pas des cas avec lui. Ne recherchez ni l'œuvre ni des informations sur elle : jugez à partir du texte affiché, des descriptions des sens et de vos connaissances générales. N'annotez pas si vous avez contribué à construire le jeu.

**Attention aux définitions françaises.** La colonne `definitions_wiktionnaire_entrees_liees` ne définit généralement **pas** le sens de la ligne. Quand le sens a une glose anglaise, elle rassemble toutes les acceptions des mots du Wiktionnaire rattachés à ce sens, et certaines n'ont aucun rapport avec lui. Un sens n'est donc pas acceptable parce qu'une de ces définitions convient : jugez-le sur sa glose anglaise et ses mots. Les définitions vous aident seulement à comprendre le mot français. Les mots français proposés peuvent aussi être approximatifs. L'exception est la mention « sens ouvert issu de DBnary » : la définition affichée est alors exactement celle du sens.

## 2. Les étiquettes par sens

| étiquette | définition |
|---|---|
| **A**, acceptable | Le texte admet ce sens du mot sans réserve. |
| **P**, possible | Le texte ne tranche pas entre ce sens et un autre, ou ce sens est compatible avec le texte sans être celui qu'il appelle. |
| **N**, non acceptable | Le texte exclut ce sens, ou le sens n'a aucun rapport. |
| **I**, indécidable | Le texte ou la description du sens est trop obscur pour juger. |

### 2.1 Ordre de travail

1. Lisez tout le texte et vérifiez la forme, le lemme et la catégorie. S'ils sont faux, appliquez **X** (§ 3) et arrêtez-vous.
2. Avant de lire les sens, formulez pour vous-même ce que le mot désigne dans cette phrase.
3. Pour chaque sens : si vous ne pouvez pas comprendre ce qu'il veut dire, mettez **I** ; s'il est contredit par le texte ou sans rapport, **N** ; si le texte l'appelle et que rien de ce qui le définit n'est à supposer, **A** ; sinon, s'il reste compatible, **P**.
4. Remplissez la ligne M.

### 2.2 Règles de décision

**Plusieurs A.** Demandez-vous si deux sens peuvent être vrais **en même temps** de ce que le mot désigne. Si oui (deux formulations voisines, ou un sens général et un sens précis), jugez chacun pour lui-même : les deux peuvent être **A**. Si non, et que le texte tranche, le sens retenu est **A** et l'autre **N**. Si non, et que le texte ne tranche pas, les deux sont **P**.

**A ou P.** Choisissez **A** quand vous pouvez affirmer « ici, le mot désigne cela » sans rien ajouter au texte que des connaissances ordinaires. Choisissez **P** quand il faudrait une supposition. Une scène seulement imaginable, qui rendrait le sens possible malgré ce que dit le texte, ne suffit pas : le sens est **N**.

**Sens trop général.** Un sens plus large qui englobe ce que le texte appelle, et reste vrai, est **A** : la généralité seule ne coûte rien. S'il ne décrit pas la même chose sous une forme plus large, mais un autre aspect (le lieu au lieu de la posture, par exemple), il est **P**.

**Sens trop spécifique.** Un sens qui ajoute un trait est **A** si le texte dit ou implique ce trait, **P** si le texte n'en dit rien, **N** si le texte le contredit. Seuls comptent les traits qui distinguent ce sens ; les exemples de la glose et les précisions « especially » ou « usually » ne comptent pas.

**Métaphores et emplois figurés.** Jugez le sens que le mot a **dans la phrase**. Si la liste contient le sens figuré, il est **A** et le sens propre est **N**. Si elle ne contient que le sens propre, celui-ci est **N**, M vaut « oui » et vous notez « figuré ». Ne confondez pas avec un objet représenté qui a une valeur symbolique : dans une allégorie, une balance tenue par un personnage reste une balance.

**Matières et objets.** Demandez-vous ce que le mot nomme ici. S'il dit de quoi une chose est faite (« en bronze »), le sens « matière » est **A** et le sens « objet fait de cette matière » est **N**. S'il nomme l'objet (« un bronze »), c'est l'inverse. Une mention isolée qui peut se lire des deux façons donne **P** aux deux.

**Expressions figées.** Si le mot fait partie d'une expression (« nature morte », « eau-forte », « pierre noire »), jugez le sens qu'il a dans l'expression. Si l'expression a un sens global qu'aucune ligne ne couvre, M vaut « oui ».

**Verbes de posture** (se tenir, être assis, s'agenouiller, *stand*, *sit*, *lie*). Si le texte décrit la position d'un être vivant, le sens d'**état** correspondant est **A**. Le sens d'action (se lever, s'asseoir) est **N** sauf si le texte montre le mouvement ; le fait que l'œuvre soit une image fixe n'y change rien. Le sens de simple localisation (« se trouver à tel endroit ») est **P** pour un être dont le texte dit la posture, et **A** pour une chose dont le verbe ne dit que l'emplacement. Dans « se tient debout », jugez le sens de l'expression entière, non celui de « tenir à la main ».

**Adjectifs de couleur.** Le sens chromatique est **A** quand le mot dit la couleur de la chose. Les sens moraux, sociaux ou expressifs du même adjectif (sinistre, sans espoir, etc.) sont **N**, sauf si le texte les appelle. Un emploi qui ne dit pas une couleur, comme « laisser une feuille blanche » au sens de vide, se juge comme un sens distinct.

## 3. La ligne M : M et X

Chaque occurrence se termine par une ligne dont l'identifiant finit par `-M`. Vous y écrivez **oui** (c'est le cas **M**), **non** ou **X**.

**M (« oui ») : aucun sens ne convient.** Le lemme et la catégorie sont justes, mais le sens que le texte appelle n'est dans aucune ligne. Relisez toute la liste avant de répondre. Avec M = oui, aucun sens n'est A. Vous écrivez **non** quand un sens est A, et aussi quand le texte hésite entre des sens P dont le bon fait partie. Si un sens voisin vous paraît suffire, mettez-lui A et répondez « non » ; s'il ne suffit pas, répondez « oui » ; dans les deux cas, notez « voisin ». Si des sens sont I et que vous ne pouvez pas savoir si le bon manque, répondez « non » et notez « M indécidable » : « oui » affirme une absence.

**X : le mot est mal analysé.** C'est le cas si le lemme est faux, si la catégorie est fausse, si le mot est ici un nom propre ou un mot d'une autre langue, ou si le découpage n'a isolé qu'un morceau de mot. Écrivez **X** sur la ligne M, **laissez vides les autres lignes** de l'occurrence et donnez la bonne analyse en commentaire. Un sens rare mais correctement analysé n'est pas un X : il relève de M.

## 4. Format de réponse

La feuille est un fichier à colonnes séparées par des tabulations, avec une ligne par sens et une ligne M par occurrence. Ses colonnes sont, dans l'ordre : `occurrence`, `texte`, `forme`, `lemme`, `categorie`, `rang_affichage`, `sens`, `lemmes_en`, `lemmes_fr`, `glose_wordnet_ou_libelle`, `definitions_wiktionnaire_entrees_liees`, `etiquette_A_P_N_I`, `commentaire`.

Vous ne remplissez que les deux dernières. Ne modifiez, n'ajoutez, ne supprimez et ne réordonnez aucune ligne ni colonne.

- `etiquette_A_P_N_I` : une seule valeur, en majuscule (`A`, `P`, `N`, `I`), sur chaque ligne de sens ; `oui`, `non` ou `X` sur la ligne M. La consigne imprimée sur cette ligne ne cite que « oui » et « non » : X s'y écrit aussi.
- `commentaire` : facultatif, une phrase courte, sans tabulation ni retour à la ligne. Les repères « voisin », « figuré » et « P/I » (hésitation entre ces deux étiquettes) sont utiles pour réviser le guide.

Chaque occurrence se juge séparément, même si le texte revient plusieurs fois.

## 5. Exemples

Les textes viennent des fiches de **développement** (numéro entre parenthèses), jamais du jeu ni du pilote. Les listes de sens sont **composées et abrégées pour le guide** : une feuille réelle peut en proposer d'autres. Les gloses, en anglais, sont celles de WordNet 3.0, parfois coupées (…). Chaque puce donne une étiquette, la ou les gloses et la raison.

**1. Matière et objet** (fiche 12). « …des statues et des bustes antiques en ⟦marbre⟧… »

- **A** : *a hard crystalline metamorphic rock that takes a high polish…* ; « en marbre » dit la matière.
- **N** : *a sculpture carved from marble* ; le mot ne nomme pas l'objet, même si les bustes sont sculptés.
- **N** : *a small ball of glass that is used in various games* ; sans rapport.
- Ligne M : non.

**2. Sens général et sens précis** (fiche 6). « Au centre d'une place de ⟦marché⟧ animée, entre les étals de légumes et les paniers de volailles… »

- **A** : *an area in a town where a public mercantile establishment is set up* ; c'est la place décrite.
- **A** : *a marketplace where groceries are sold* ; plus précis, et le texte montre des légumes et des volailles.
- **N** : *the world of commercial activity where goods and services are bought and sold* (il s'agit d'un lieu) ; *the customers for a particular product or service* (sans rapport).
- Ligne M : non.

**3. Un trait que le texte ne dit pas** (fiche 123). « A peasant woman walks to ⟦market⟧; only her head and shoulders show above a hedge. »

- **A** : *an area in a town where a public mercantile establishment is set up*.
- **P** : *a marketplace where groceries are sold* ; rien ne dit qu'on y vend de l'alimentation, contrairement à l'exemple 2.
- **N** : *the world of commercial activity…* ; on ne marche pas vers ce sens.
- Ligne M : non.

**4. Le texte ne tranche pas** (fiche 133). « A baker in his white apron stands at the door of his shop, a ⟦horn⟧ hanging at his belt. »

- **P** : *a brass musical instrument with a brilliant tone…* ; possible, mais le texte ne dit ni le métal ni l'instrument.
- **P** : *one of the bony outgrowths on the heads of certain ungulates* ; une corne d'animal peut pendre à la ceinture.
- **P** : *a noisemaker … that makes a loud noise when you blow through it* ; possible aussi.
- **N** : *a device on an automobile for making a warning noise* (ne pend pas à une ceinture) ; *the material … that covers the horns of ungulates…* (le mot nomme un objet, non une matière).
- Ligne M : non, car le bon sens est parmi les P.

**5. Couleur et vêtement** (fiche 73). « A Benedictine nun in a black habit kneels in her cell; nothing names her. » Deux occurrences, jugées séparément.

- ⟦black⟧. **A** : *being of the achromatic color of maximum darkness…*. **N** : *of or belonging to a racial group having dark skin…* ; *offering little or no hope*.
- ⟦habit⟧. **A** : *a distinctive attire worn by a member of a religious order*. **N** : *attire that is typically worn by a horseback rider…* ; *an established custom*.
- Lignes M : non.

**6. Posture** (fiche 115). « A huntsman ⟦stands⟧ in a yard with a young hound at his feet. »

- **A** : *be standing; be upright* ; c'est la posture.
- **P** : *occupy a place or location, also metaphorically* ; compatible, mais le texte dit plus qu'un emplacement.
- **N** : *be tall; have a height of* (aucune taille n'est donnée) ; *put up with something or somebody unpleasant* (sans rapport).
- Ligne M : non.

**7. Emplois figurés** (fiches 122 et 141). « …la ⟦ville⟧ est en liesse : feux de joie sur la place… » La ville en liesse, ce sont ses habitants. « Psyche stands alone by a river among the reeds, ⟦lost⟧ in thought. »

- ⟦ville⟧. **A** : *people living in a large densely populated municipality*. **N** : *a large and densely populated urban area…* ; *an incorporated administrative district established by state charter*.
- ⟦lost⟧. **A** : *deeply absorbed in thought*. **N** : *having lost your bearings; confused as to time or place…* ; *no longer in your possession or control…*.
- Lignes M : non.

**8. M, le sens manque** (fiche 78). « …le reliquaire contenant le ⟦chef⟧ de saint Jean Baptiste… » Ici, « chef » signifie la tête.

- **N** : *a person who is in charge* ; *a professional cook* ; *the head of a tribe or clan*.
- Ligne M : **oui**. Si les définitions françaises d'une de ces lignes mentionnent « tête », l'étiquette ne change pas (§ 1).

**9. X, mot mal analysé** (fiche 197). « A lady's maid helps her mistress ⟦dress⟧ behind a screen. » La feuille annonce un **nom**, alors que *dress* est ici un verbe (s'habiller). Les sens proposés sont des noms (*a one-piece garment for a woman…* ; *clothing in general…*).

- Lignes de sens : laissées vides.
- Ligne M : **X** ; commentaire : « verbe, lemme dress ».

**10. I, description insuffisante** (fiche 200). « …la coupole s'élève au-dessus de la croisée, percée d'une ⟦lanterne⟧… » Il s'agit d'un élément d'architecture.

- **N** : *light in a transparent protective case* ; la coupole n'est pas percée d'une lampe.
- **I** : un concept de thésaurus sans glose, avec le seul libellé « lanterns » (ligne supposée) ; on ne sait pas s'il s'agit de la lampe ou de l'élément d'architecture.
- Ligne M : non ; commentaire : « M indécidable ».

**11. I, ligne vide** (fiche 51). « …a fashion note printed below mentions a ⟦mantelet⟧. »

- **A** : *short cape worn by women* ; une note de mode parle d'un vêtement.
- **N** : *portable bulletproof shelter*.
- **I** : une ligne « sens ouvert hors WordNet et AAT : aucune glose disponible », sans mot ni définition ; il n'y a rien à juger.
- Ligne M : non.

## 6. Questions ouvertes à surveiller pendant le pilote

Ces cas ne sont **pas tranchés**. Annotez au mieux avec les règles ci-dessus et signalez-les en commentaire ; les règles sur les sens généraux, la posture et la ligne M sont elles aussi provisoires.

1. **Sens absent ou sens mal aligné** : quand un sens voisin « suffit-il » ? Le classement des erreurs entre ces deux cas n'est pas demandé à l'annotateur, et sa frontière n'est pas décidée.
2. **P ou I** : où passe la limite entre « le texte ne tranche pas » et « je ne peux pas juger » ? Que faire d'une glose compréhensible mais très vague ?
3. **Posture et localisation** : le sens « occuper un lieu » doit-il être P ou A quand il est vrai d'un personnage debout ?
4. **Sens très généraux** (entité, objet, personne) : sont-ils encore A quand le texte appelle un sens précis ?
5. **Participes** (« assis », « peinte », *lost*) : verbe ou adjectif ? Quand l'écart justifie-t-il X ?
6. **Titres dans les noms** (« saint Thomas ») : nom commun à juger, ou nom propre à marquer X ?
7. **X et sens pourtant justes** : si la catégorie annoncée est discutable mais qu'un sens convient, faut-il quand même écarter l'occurrence ?

---

Gloses WordNet 3.0 citées : Copyright 2006 by Princeton University. All rights reserved. Leur réutilisation suit la licence de WordNet 3.0.
