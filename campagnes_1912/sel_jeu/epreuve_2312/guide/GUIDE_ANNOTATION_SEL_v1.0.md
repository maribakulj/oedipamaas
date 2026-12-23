# Guide d'annotation : choisir les sens d'un mot en contexte (jeu SEL), version 1.0

**Version 1.0, figée le 23/12/2026. Toute modification ultérieure donne une version 1.1 justifiée ; les annotations faites sous 1.0 restent rapportées.**

**Limite déclarée.** Les règles (a) à (f) ont été tirées de l'épreuve du 23/12 et n'ont pas été éprouvées sur un sous-ensemble neuf. Leur lettre les repère dans le texte.

## 1. La tâche

Chaque **occurrence** est un mot marqué `⟦mot⟧` dans la description d'une œuvre ou d'un objet, accompagné d'une liste de sens proposés. Vous dites, **pour chaque sens**, si le texte l'admet pour ce mot, puis, pour l'occurrence entière, si un sens manque. Plusieurs sens peuvent convenir. Aucune occurrence tirée n'a plus de 60 sens candidats : au-delà, elle n'est pas tirée, mais comptée et rapportée par strate.

**Vous voyez** le texte, le mot marqué, sa forme, son lemme, sa catégorie grammaticale et la liste des sens. Chaque sens est décrit, selon les cas, par une glose anglaise (WordNet) et des mots anglais, des mots français, des définitions du Wiktionnaire, ou les seuls libellés d'un thésaurus (AAT). L'ordre des sens est tiré au hasard : `rang_affichage` ne signifie rien.

**Vous ne voyez pas**, et vous ne cherchez pas, le rang, l'origine ou le score d'un sens, le titre de l'œuvre, ni le travail de l'autre annotateur. Ne discutez pas des cas avec lui. Ne recherchez ni l'œuvre ni des informations sur elle : jugez à partir du texte affiché, des descriptions des sens et de vos connaissances générales. N'annotez pas si vous avez contribué à construire le jeu.

**Attention aux définitions françaises.** La colonne `definitions_wiktionnaire_entrees_liees` ne définit généralement **pas** le sens de la ligne. Quand le sens a une glose anglaise, elle rassemble toutes les acceptions des mots du Wiktionnaire rattachés à ce sens, et certaines n'ont aucun rapport avec lui. Un sens n'est donc pas acceptable parce qu'une de ces définitions convient : jugez-le sur sa glose anglaise et ses mots. Les définitions vous aident seulement à comprendre le mot français. Les mots français proposés peuvent aussi être approximatifs. L'exception est la mention « sens ouvert issu de DBnary » : la définition affichée est alors exactement celle du sens.

## 2. Les étiquettes par sens

| étiquette | définition |
|---|---|
| **A**, acceptable | Le texte admet ce sens du mot sans réserve. |
| **P**, possible | Le texte ne tranche pas entre ce sens et un autre, le sens demande une supposition, ou il dit un autre aspect de la chose même que le mot désigne. |
| **N**, non acceptable | Le texte exclut ce sens, le sens désigne autre chose (même liée), il suppose un domaine que le texte n'évoque pas, ou il n'a aucun rapport. |
| **I**, indécidable | Le texte ou la description du sens est trop obscur pour juger. |

### 2.1 Ordre de travail

1. Lisez tout le texte et vérifiez la forme, le lemme et la catégorie. S'ils sont faux, appliquez **X** (§ 3) et arrêtez-vous.
2. Avant de lire les sens, formulez pour vous-même ce que le mot désigne dans cette phrase.
3. Pour chaque sens, dans cet ordre, et arrêtez-vous à la première réponse :
   - vous ne pouvez pas comprendre ce qu'il veut dire : **I** ;
   - le texte le contredit, ou il désigne autre chose que la chose que le mot désigne (quand le texte ne dit pas laquelle : autre chose que toutes celles qu'il laisse possibles) : **N** ;
   - il suppose un domaine ou une situation d'emploi que le texte n'évoque pas : **N** ;
   - il demande un trait ou une supposition que le texte ne donne pas, ou le texte ne tranche pas entre lui et un sens qui l'exclut : **P** ;
   - il dit ce qu'est la chose que le texte appelle, ou l'englobe (§ 2.2) : **A** ; il en dit un autre aspect : **P**.
4. Remplissez la ligne M.

**Chaque ligne se juge.** Ne mettez aucune étiquette, pas même **N**, à un sens que vous n'avez pas lu et examiné. Aucun remplissage par défaut, à la main ou par script, des sens restants. Si une ligne n'a pas pu être examinée, laissez-la vide et dites-le dans le commentaire de la ligne M.

### 2.2 Règles de décision

**Plusieurs A.** Demandez-vous si deux sens peuvent être vrais **en même temps** de ce que le mot désigne. Si oui (deux formulations voisines, ou un sens général et un sens précis), jugez chacun pour lui-même : les deux peuvent être **A**. Si non, et que le texte tranche, le sens retenu est **A** et l'autre **N**.

**Sens exclusifs, texte muet (c).** Deux sens s'excluent s'ils ne peuvent pas être ensemble ce que le mot désigne ici, par exemple la partie avant d'une pièce et l'espace devant elle. Si le texte ne tranche pas, tous sont P, même le plus probable, et M vaut non. Un sens englobant, un autre aspect, ou une représentation et la chose représentée (e) n'entrent pas dans cette hésitation. Un sens déjà **N** au titre du domaine (ci-dessous) n'y entre pas non plus.

**A ou P.** Choisissez **A** quand vous pouvez affirmer « ici, le mot désigne cela » sans rien ajouter au texte que des connaissances ordinaires. Choisissez **P** quand il faudrait une supposition. Une inférence que le texte rend probable, mais qu'il faut formuler pour qu'elle tienne, reste une supposition : **P**. Une scène seulement imaginable, qui rendrait le sens possible malgré ce que dit le texte, ne suffit pas : le sens est **N**.

**Autre aspect ou autre chose.** Pour un sens qui n'est ni celui que le texte appelle ni un sens qui l'englobe, posez la question des *Plusieurs A* : sa glose est-elle vraie **de la chose même** que le mot désigne dans le texte ? Sinon, le sens est **N** : une autre entité, même étroitement liée à la première (sa forme, sa matière, sa manière, sa cause ou son effet), ne suffit pas. Il n'est **P** que si la glose est vraie de cette chose elle-même et la prend sous un autre angle (où se trouve un personnage, quand le texte dit comment il se tient).

**Sens plus général : « englober ».** Un sens englobe ce que le texte appelle si les trois réponses sont oui : (1) ce que le texte appelle est-il **une sorte de** ce que dit la glose ? (2) les conditions posées par la glose (usage, matière, porteur, lieu) sont-elles **toutes vraies** de ce cas ? (3) les deux sont-ils de **même catégorie** (objet, personne, lieu, forme, action, posture, qualité, son…) ? Si oui, le sens est **A** : la généralité seule ne coûte rien. Si une condition est seulement tue par le texte, le sens n'est pas plus général mais plus spécifique (ci-dessous). Si une condition est fausse ou la catégorie différente, il n'englobe pas : voyez *Autre aspect*. Une glose plus vague n'est pas pour autant plus générale.

**Gloses abstraites, figurées ou restreintes (b).** Une glose de catégorie abstraite (structure, forme, perception, état) n'englobe pas un objet, un décor ou un événement, même si on peut dire qu'il a cette structure : traitez-la comme un autre aspect. Une glose figurée n'englobe pas un emploi propre, ni l'inverse. Une parenthèse qui restreint le porteur (« of handwriting, print, etc. ») est une condition de la question 2, et non une étiquette de domaine ; « etc. » ajoute seulement des porteurs de même sorte. Pour traiter une glose comme un autre aspect, appliquez *Autre aspect ou autre chose*, qui donne **P** ou **N**.

**Sens plus spécifique : un trait ou un domaine.**

- **Un trait** est une propriété de la chose, qu'on pourrait ajouter au texte sans changer de sujet (ce qu'on vend dans un marché). Le sens est **A** si le texte le dit ou l'implique, **P** si le texte n'en dit rien, **N** si le texte le contredit.
- **Un domaine ou une situation d'emploi** change ce dont on parle : il faudrait qu'il soit question d'un écran, d'une partie, d'un procès, d'une opération militaire. Si le texte ne l'évoque pas, le sens est **N**, même si rien ne le contredit.
- **Une simple étiquette de domaine** (« (architecture) … ») posée sur la définition du même concept que celui du texte ne suffit pas pour mettre **N** : jugez la définition comme si l'étiquette n'y était pas.

Seuls comptent les traits qui distinguent ce sens ; les exemples de la glose et les précisions « especially » ou « usually » ne comptent pas.

**Métaphores et emplois figurés.** Jugez le sens que le mot a **dans la phrase**. Si la liste contient le sens figuré, il est **A** et le sens propre est **N**. Si elle ne contient que le sens propre, celui-ci est **N**, M vaut « oui » et vous notez « figuré ». Ne confondez pas avec un objet représenté qui a une valeur symbolique : dans une allégorie, une balance tenue par un personnage reste une balance.

**Représentation et motif (e).** Quand le mot nomme une chose figurée dans une œuvre ou un décor, jugez le sens de la chose figurée comme si elle était réelle. Les traits que la figuration rend sans objet (couleur naturelle, matière, fonction vitale) ne comptent pas ; les traits de forme comptent. Le sens de motif ou de représentation, s'il est dans la liste, se juge aussi : les deux ne s'excluent pas.

**Matières et objets** (cas d'*Autre aspect ou autre chose*). Demandez-vous ce que le mot nomme ici. S'il dit de quoi une chose est faite (« en bronze »), le sens « matière » est **A** et le sens « objet fait de cette matière » est **N**. S'il nomme l'objet (« un bronze »), c'est l'inverse. Une mention isolée qui peut se lire des deux façons donne **P** aux deux.

**Expressions figées.** Si le mot fait partie d'une expression (« nature morte », « pierre noire »), jugez le sens qu'il a dans l'expression. Si l'expression a un sens global qu'aucune ligne ne couvre, M vaut « oui ». Un composé à trait d'union relève de (d), § 3.

**Verbes de posture** (se tenir, être assis, s'agenouiller, *stand*, *sit*, *lie*). Si le texte décrit la position d'un être vivant, le sens d'**état** correspondant est **A**. Le sens d'action (se lever, s'asseoir) est **N** sauf si le texte montre le mouvement ; le fait que l'œuvre soit une image fixe n'y change rien. Le sens de simple localisation (« se trouver à tel endroit ») est **P** pour un être dont le texte dit la posture (vrai de lui, mais autre aspect), et **A** pour une chose dont le verbe ne dit que l'emplacement. Dans « se tient debout », jugez le sens de l'expression entière, non celui de « tenir à la main ».

**Adjectifs de couleur.** Le sens chromatique est **A** quand le mot dit la couleur de la chose. Les sens moraux, sociaux ou expressifs du même adjectif (sinistre, sans espoir, etc.) sont **N**, sauf si le texte les appelle. Un emploi qui ne dit pas une couleur, comme « laisser une feuille blanche » au sens de vide, se juge comme un sens distinct.

**Libellés avec qualificatif.** Le qualificatif entre parenthèses d'un libellé de thésaurus fait partie de la description. Mettez **I** seulement si une lecture plausible du libellé conviendrait au texte et une autre non (exemple 10). Si toutes les lectures sont exclues, mettez **N** ; si toutes conviennent, jugez comme d'habitude.

## 3. La ligne M : M et X

Chaque occurrence se termine par une ligne dont l'identifiant finit par `-M`. Vous y écrivez **oui** (c'est le cas **M**), **non** ou **X**.

**M (« oui ») : aucun sens ne convient.** Le lemme et la catégorie sont justes, mais le sens que le texte appelle n'est dans aucune ligne. Relisez toute la liste avant de répondre. Avec M = oui, aucun sens n'est A. Vous écrivez **non** quand un sens est A, et aussi quand le texte hésite entre des sens P dont le bon fait partie. Si un sens voisin vous paraît suffire, mettez-lui A et répondez « non » (« suffire » ne dispense d'aucune règle du § 2.2) ; s'il ne suffit pas, répondez « oui » ; dans les deux cas, notez « voisin ». Si des sens sont I et que vous ne pouvez pas savoir si le bon manque, répondez « non » et notez « M indécidable » : « oui » affirme une absence.

**Quand il ne reste que des P (a).** Sans aucun A, répondez **non** seulement si le texte ne tranche pas entre des sens P dont l'un est celui qu'il appelle. Si tous les P sont un autre aspect de la chose, ou un sens plus spécifique dont le texte tait le trait, le sens appelé manque : répondez **oui** et notez « voisin ».

**X : le mot est mal analysé.** C'est le cas si le lemme est faux, si la catégorie est fausse, si le mot est ici un nom propre ou un mot d'une autre langue, ou si le découpage n'a isolé qu'un morceau de mot. Écrivez **X** sur la ligne M, **laissez vides les autres lignes** de l'occurrence et donnez la bonne analyse en commentaire. Un sens rare mais correctement analysé n'est pas un X : il relève de M.

**Participes, adjectifs verbaux, composés (d).** Un participe ou un adjectif verbal n'est pas un X si le lemme verbal est juste et que l'emploi garde le sens du verbe (passif, résultat) : jugez les sens du verbe. C'est un X si l'adjectif est lexicalisé dans un sens que le verbe n'a pas, ou si la catégorie annoncée est fausse. Un morceau de mot graphique, ou d'un composé à trait d'union, est un X. Un nom qui modifie un autre nom dans un composé ouvert ne l'est pas : jugez-le dans ce composé.

## 4. Format de réponse

La feuille est un fichier à colonnes séparées par des tabulations, avec une ligne par sens et une ligne M par occurrence. Ses colonnes sont, dans l'ordre : `occurrence`, `texte`, `forme`, `lemme`, `categorie`, `rang_affichage`, `sens`, `lemmes_en`, `lemmes_fr`, `glose_wordnet_ou_libelle`, `definitions_wiktionnaire_entrees_liees`, `etiquette_A_P_N_I`, `commentaire`.

Vous ne remplissez que les deux dernières. Ne modifiez, n'ajoutez, ne supprimez et ne réordonnez aucune ligne ni colonne. Un outil peut servir à reporter dans la feuille des étiquettes que vous avez décidées ligne par ligne ; il n'en choisit et n'en complète aucune (§ 2.1).

- `etiquette_A_P_N_I` : une seule valeur, en majuscule (`A`, `P`, `N`, `I`), sur chaque ligne de sens ; `oui`, `non` ou `X` sur la ligne M, comme le rappelle la consigne imprimée sur cette ligne. **(f)**
- `commentaire` : facultatif, une phrase courte, sans tabulation ni retour à la ligne. Les repères « voisin », « figuré » et « P/I » (hésitation entre ces deux étiquettes) sont utiles pour réviser le guide.

Chaque occurrence se juge séparément, même si le texte revient plusieurs fois.

## 5. Exemples

Les textes viennent des fiches de **développement** (numéro entre parenthèses), jamais du jeu ni du pilote. Les listes de sens sont **composées et abrégées pour le guide** : une feuille réelle peut en proposer d'autres. Les gloses, en anglais, sont celles de WordNet 3.0, parfois coupées (…). Chaque puce donne une étiquette, la ou les gloses et la raison.

**1. Matière et objet** (fiche 12). « …des statues et des bustes antiques en ⟦marbre⟧… »

- **A** : *a hard crystalline metamorphic rock that takes a high polish…* ; « en marbre » dit la matière.
- **N** : *a sculpture carved from marble* ; une autre entité, l'objet : le mot ne le nomme pas, même si les bustes sont sculptés.
- **N** : *a small ball of glass that is used in various games* ; sans rapport.
- Ligne M : non.

**2. Sens général et sens précis** (fiche 6). « Au centre d'une place de ⟦marché⟧ animée, entre les étals de légumes et les paniers de volailles… »

- **A** : *an area in a town where a public mercantile establishment is set up* ; c'est la place décrite, ou une glose qui l'englobe.
- **A** : *a marketplace where groceries are sold* ; plus précis, et le texte montre des légumes et des volailles.
- **N** : *the world of commercial activity where goods and services are bought and sold* (il s'agit d'un lieu) ; *the customers for a particular product or service* (sans rapport).
- Ligne M : non.

**3. Un trait que le texte ne dit pas** (fiche 123). « A peasant woman walks to ⟦market⟧; only her head and shoulders show above a hedge. »

- **A** : *an area in a town where a public mercantile establishment is set up*.
- **P** : *a marketplace where groceries are sold* ; rien ne dit qu'on y vend de l'alimentation, contrairement à l'exemple 2.
- **N** : *the world of commercial activity…* ; on ne marche pas vers ce sens.
- Ligne M : non.

**4. Le texte ne tranche pas** (fiche 133). « A baker in his white apron stands at the door of his shop, a ⟦horn⟧ hanging at his belt. » Les trois premiers sens s'excluent et le texte ne tranche pas : tous **P**.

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
- **P** : *occupy a place or location, also metaphorically* ; vrai de lui, mais autre aspect (où il est, non comment il se tient).
- **N** : *be tall; have a height of* (aucune taille n'est donnée) ; *put up with something or somebody unpleasant* (sans rapport).
- Ligne M : non.

**7. Emplois figurés** (fiches 122 et 141). « …la ⟦ville⟧ est en liesse : feux de joie sur la place… » La ville en liesse, ce sont ses habitants. « Psyche stands alone by a river among the reeds, ⟦lost⟧ in thought. »

- ⟦ville⟧. **A** : *people living in a large densely populated municipality*. **N** : *a large and densely populated urban area…* ; *an incorporated administrative district established by state charter* ; le lieu et la circonscription sont d'autres entités que les habitants.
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

**12. Une glose vague n'englobe pas** (fiche 49). « A close-up of a hand holding a gold ⟦ring⟧… »

- **A** : *jewelry consisting of a circlet of precious metal … worn on the finger*.
- **N** : *a rigid circular band of metal or wood or other material used for holding or fastening or hanging or pulling* ; la glose paraît plus large, mais sa condition d'usage est fausse d'une bague.
- **N** : *a toroidal shape* ; une forme, autre catégorie que l'objet qui a cette forme.
- Ligne M : non.

**13. Un domaine que le texte n'évoque pas** (fiche 1). « A man sings alone, one hand on his chest; the ⟦background⟧ is left blank… »

- **A** : *the part of a scene (or picture) that lies behind objects in the foreground*.
- **N** : *(computer science) the area of the screen in graphical user interfaces against which icons and windows appear* ; le texte ne parle d'aucun écran. Il ne s'agit pas d'un trait tu, qui donnerait P (exemple 3).
- Ligne M : non.

## 6. Questions ouvertes à surveiller

Ces cas ne sont **pas tranchés**. Annotez au mieux avec les règles ci-dessus et signalez-les en commentaire.

1. **Sens absent ou sens mal aligné** : quand un sens voisin « suffit-il » ? Le classement des erreurs entre ces deux cas n'est pas demandé à l'annotateur, et sa frontière n'est pas décidée.
2. **Même chose ou entité liée** (un livre tenu : l'exemplaire ou l'œuvre) ; **trait ou domaine** : signalez les cas où vous hésitez.
3. **P ou I** : que faire d'une glose compréhensible mais très vague ?
4. **Sens très généraux** (entité, objet, personne) : sont-ils encore A quand le texte appelle un sens précis ?
5. **Titres dans les noms** (« saint Thomas ») : nom commun à juger, ou nom propre à marquer X ?
6. **X et sens pourtant justes** : si la catégorie annoncée est discutable mais qu'un sens convient, faut-il quand même écarter l'occurrence ?

---

Gloses WordNet 3.0 citées : Copyright 2006 by Princeton University. All rights reserved. Leur réutilisation suit la licence de WordNet 3.0.
