# Le guide de l'adjudication du banc indépendant des définitions Iconclass (version 2.1, 15/12)

**Journal des versions.**
- **Version 2.1 (15/12).** Accompagne la version 2.1 du guide d'annotation (des clarifications). Le fond ne change pas.
  Le schéma des décisions passe à `decision-arbitre/2` pour une seule raison : `version_guide` accepte un numéro à deux
  niveaux (`2.1`).
- **Version 2 (15/12).** Accompagne la version 2 du guide d'annotation, écrite après le pilote. Le fond de
  l'adjudication ne change pas (option (b) de F-22, sept sources, classements). Trois ajouts : la liste fermée des
  déclencheurs (§ 2.1 du guide d'annotation) se juge comme une règle (§ 4.2 bis ci-dessous) ; le `choix` d'une lecture
  porte une fonction et, s'il y a lieu, une précision ; les règles d'écriture du § 5.13 du guide (un référent par
  figure, l'élément `type`) départagent les désaccords de forme. Le schéma des décisions ne change pas
  (`decision-arbitre/1`) ; `version_guide` vaut `2`.
- **Version 1 (15/12).** Première version, écrite avant toute annotation, avec la version 1 du guide d'annotation. Elle
  applique le § 5 du protocole du banc, et l'option (b) de F-22 (`docs/BILAN_NOYAU_0_4.md`, branche `claude/n04-docs`) :
  l'arbitre juge d'abord seul, puis décide, et les deux jugements sont conservés. Le format des décisions est fixé par
  `decision_arbitre.schema.json` (`DECISIONS_V1.md`, point 10).

**Le rôle.** L'arbitre relève du rôle d'adjudication de `docs/ORGANISATION_AGENTS.md`. Pour une unité donnée, il n'est
ni l'un des deux annotateurs, ni le juge de comparaison. Il applique `GUIDE_ANNOTATION.md`, dans la version que citent
les fiches ; il ne le révise pas.

---

## 1. Ce que l'arbitre voit, ce qu'il ne voit pas

**Il voit, dans cet ordre :**
1. la **feuille** de l'unité, la même que celle des annotateurs (`GUIDE_ANNOTATION.md` § 1) ;
2. après avoir scellé sa lecture première (§ 3), les **deux fiches**, anonymes, et le **relevé des désaccords** (§ 2).

**Les fiches sont anonymes.** Elles sont renommées `X` et `Y`, au hasard, unité par unité. Le champ `annotateur` est
remplacé par `X` ou `Y`. La correspondance entre X, Y et les annotateurs est tirée avec une graine publiée au manifeste,
et rangée dans un fichier que l'arbitre ne lit pas. Elle ne sert qu'aux comptes du § 6.

**Il ne voit jamais :**
- la requête que le moteur produit pour la notation, ni ce que le moteur en dit, ni aucune autre sortie du moteur ;
- la strate de l'unité, ni son classement dans le tirage ;
- l'identité des annotateurs ;
- les adjudications d'un autre arbitre ;
- les références de la partition scellée, s'il adjuge le développement, ni le détail du développement, s'il adjuge le
  scellé.

**Il ne consulte**, comme les annotateurs, ni le code, ni les index, ni une ressource lexicale, ni rien d'autre que la
feuille, les deux fiches, le relevé, les guides et son journal des règles (§ 5).

---

## 2. Les unités à adjuger

Seules les unités en **désaccord** vont à l'arbitre. Le relevé des désaccords est calculé avant lui, par un script, sur
les deux fiches validées par le schéma. Une fiche qui ne passe pas le schéma ou les contrôles croisés
(`GUIDE_ANNOTATION.md` § 10) retourne à son auteur pour une correction de forme, journalisée, avant tout relevé.

**Il y a désaccord** sur une unité si l'un des points suivants diffère entre X et Y :
1. **les constructions** : une construction de l'une n'a pas de correspondante dans l'autre (les étendues ne se
   recouvrent pas), ou deux constructions correspondantes n'ont pas le même ensemble de `fonctions` ;
2. **l'ambiguïté** : `aucune` contre `intrinseque` ;
3. **les lectures** : il existe une lecture de l'une qui n'a pas de lecture mutuellement incluse dans l'autre. Le
   comparateur d'inclusion en décide quand les deux lectures sont dans le fragment des requêtes. Sinon, le relevé marque
   la paire **à juger**, et l'arbitre décide à la main si les deux lectures disent la même chose ;
4. **la représentabilité** de deux lectures correspondantes (les trois classes) ;
5. **le marquage** d'un élément correspondant (`difference`, `non_distinctif`). C'est un désaccord mineur : il est
   adjugé, et compté à part.

La confiance et le commentaire ne font pas de désaccord.

**Une unité sans désaccord** a pour référence la fiche commune : la fiche X, dont la fiche Y est une écriture
équivalente. Elle ne passe pas par l'arbitre.

---

## 3. Le premier temps : la lecture première

1. L'arbitre reçoit la **feuille seule**. Il sait que l'unité est en désaccord, mais pas sur quoi.
2. Il écrit une **fiche complète**, selon le guide d'annotation et le schéma (`annotateur` : son pseudonyme, suivi de
   `-premiere`).
3. Il la **scelle** avant de recevoir quoi que ce soit d'autre : la fiche est rangée dans `premiere/`, et son empreinte
   SHA-256 est inscrite au manifeste de l'adjudication.
4. Une lecture première scellée ne se modifie plus. Si l'arbitre change d'avis, cela s'écrit dans la décision (§ 4),
   avec le motif.

La lecture première n'a pas d'autorité sur la décision. Elle sert à deux choses : protéger le jugement de l'ancrage sur
les fiches, et mesurer cet ancrage (§ 6).

---

## 4. Le second temps : la décision

L'arbitre reçoit les fiches X et Y et le relevé. Pour **chaque** point en désaccord, il décide, avec un motif et les
sources citées. Les sources admises sont les sept du guide d'annotation (§ 8.2), au même standard : une source **exclut**
une lecture quand le fait cité la rend fausse ou incompatible avec la feuille ; une préférence, une fréquence ou un
savoir hors de la feuille n'excluent rien.

### 4.1 Deux lectures différentes (fonction, rattachement, portée, ellipse, forme du libellé)

- **Une source exclut l'une des deux** : la lecture retenue est l'autre, avec la source citée. Le désaccord est une
  **erreur d'annotation** de la fiche dont la lecture est exclue (`erreur_annotation`). Ce n'est pas une ambiguïté.
- **Aucune source n'exclut ni l'une ni l'autre** : l'unité est **intrinsèquement ambiguë**. Les deux lectures sont
  gardées dans la fiche adjugée, chacune avec son Φ, son marquage et sa représentabilité, et `"ambiguite":
  "intrinseque"` (`intrinseque`). Cela vaut même si aucune des deux fiches n'avait marqué l'unité ambiguë.
- **Une source exclut les deux** : l'arbitre retient la lecture que les sources laissent, avec ses sources ; c'est une
  erreur des deux fiches (`erreur_des_deux`).
- **Une lecture admissible manque aux deux fiches** (la lecture première l'a trouvée, et aucune source ne l'exclut) :
  l'arbitre l'ajoute (`lecture_ajoutee`). Si elle s'ajoute à une lecture admissible, l'unité est intrinsèque.

**Le désaccord ne prouve pas l'ambiguïté.** Deux annotateurs peuvent diverger sur une unité claire : c'est l'absence de
source qui exclut, et elle seule, qui fait l'ambiguïté intrinsèque.

### 4.2 Deux écritures d'une même lecture

Si l'arbitre juge que Φ_X et Φ_Y disent la même chose (paire **à juger** du relevé), le désaccord est de forme
(`desaccord_de_forme`) : ni erreur, ni ambiguïté. Il retient l'écriture que fixent les règles du § 5 du guide
(la forme `schema_controle`, la normalisation des lemmes du § 5.2, les clés de nom du § 5.3, un référent par figure et
l'élément `type` du § 5.13) ; à défaut, l'écriture la plus simple, de préférence celle qui est dans le fragment des
requêtes.

### 4.2 bis L'inventaire des constructions

La liste des déclencheurs du guide d'annotation (§ 2.1) est **fermée** : une construction se relève si et seulement si
un déclencheur est dans le libellé, hors des parties exclues, avec l'étendue du § 2.2.
- Une construction relevée **sans déclencheur** (une glose entre parenthèses, un tiret de gabarit, « (story of) ») est
  une `erreur_annotation` de la fiche qui la relève ; ce qu'elle disait reste à juger dans Φ.
- Un déclencheur **oublié** est une `erreur_annotation` de la fiche qui l'oublie.
- Deux étendues différentes pour un même déclencheur : l'étendue du § 2.2 est retenue ; c'est une `erreur_annotation`
  sur l'étendue seule, qui ne touche pas la fonction.
- Une fonction ou une précision qui n'est pas parmi celles du déclencheur (par exemple `relation_personnages` pour un
  D1) est une `erreur_annotation`.

Un désaccord sur une précision se juge comme un désaccord de lecture (§ 4.1) s'il change Φ (4.6 du guide :
`cardinalite_figuree` ou `epithete_d_un_ensemble`), et comme un désaccord de forme (§ 4.2) s'il ne le change pas.

### 4.3 La représentabilité, le marquage, les sens marqués

L'arbitre applique les règles du guide à la lecture retenue :
- la représentabilité, par le § 7 (les trois classes, la règle fixe des éléments hors du langage, les limites) ;
- le marquage, par le § 6 ;
- un sens que le libellé marque, par le § 5.4 (un concept `oc:`) ; un sens que rien ne marque reste `lex:`.

La fiche qui contredit la règle est en `erreur_annotation` sur ce point.

### 4.4 Ce qui est écrit

Pour chaque unité, dans `decisions/<notation>_<langue>.json`, au schéma `decision_arbitre.schema.json` (un exemple
valide : `exemples_decisions/11Q73213_en.json`) :
- `version_schema` (`decision-arbitre/2`), `unite`, `arbitre`, `version_guide` (celle des fiches, `2.1` pour la version 2.1) ;
- `premiere` : le `chemin` de la lecture première (sous `premiere/`), et son `empreinte` SHA-256 ;
- `fiches` : les chemins des fiches X et Y ;
- `points` : pour chaque point en désaccord :
  - `point` : ce sur quoi il porte (`c1.fonctions`, `l1.phi`, `l1.representabilite`, `ambiguite`, `marquage:e2`…) ;
  - `valeur_X`, `valeur_Y`, `valeur_premiere` : ce que disent X, Y et la lecture première ;
  - `decision` et `retenue` (`X`, `Y`, `premiere`, `nouvelle`, `les_deux`) ;
  - `classement` : `erreur_annotation`, `intrinseque`, `erreur_des_deux`, `lecture_ajoutee` ou `desaccord_de_forme` ;
  - `erreur_de` : `[]`, `["X"]`, `["Y"]` ou `["X", "Y"]` ;
  - `sources` : les sources citées, au format de la fiche (`source`, `citation`, `notation`) ;
  - `motif` : une ou deux phrases ;
  - `regles` : les règles du journal appliquées (§ 5) ;
- `premiere_differe` : `valeur` (si la décision finale diffère de la lecture première sur un point) et, si oui,
  `pourquoi` ;
- `fiche_adjugee` : le chemin de la fiche de référence (sous `adjugees/`), au schéma de la fiche, avec `annotateur` :
  `adjudication` ;
- `regles_creees` : les règles que la décision a fait naître au journal.

**Les cohérences que le schéma impose.** Une `erreur_annotation` retient X ou Y, désigne l'autre fiche dans
`erreur_de`, et cite au moins une source. Une `erreur_des_deux` retient la lecture première ou une lecture nouvelle,
désigne les deux fiches, et cite au moins une source. `intrinseque` retient `les_deux` ; `intrinseque`,
`lecture_ajoutee` et `desaccord_de_forme` ne désignent aucune erreur.

Les fiches X et Y, la lecture première et la décision sont **toutes conservées**. Aucune n'est modifiée après coup.

---

## 5. Le journal des règles

**Quand écrire une règle.** Chaque fois qu'une décision repose sur un critère général que le guide ne donne pas, ou
qu'il donne de façon ambiguë. Un critère propre à une seule unité n'est pas une règle : il va dans le motif.

**La forme d'une règle**, une entrée par règle, numérotée `R-1`, `R-2`… :
- l'énoncé, applicable sans connaître l'unité qui l'a fait naître ;
- le paragraphe du guide qu'elle complète ;
- le motif ;
- la date, et l'unité où elle est née (pour le développement seulement) ;
- son état : `proposee`, puis `reprise_au_guide` (version n) ou `abandonnee`.

**L'application.** Une règle s'applique à toutes les unités adjugées ensuite, et chaque décision cite les règles
qu'elle applique. Une règle ne se réécrit pas en silence : une correction est une règle nouvelle qui remplace
l'ancienne, et les deux restent au journal.

**Deux journaux, jamais mêlés.**
- `journal_regles_dev.md`, pour la partition de **développement**. Ses règles peuvent être proposées pour la version
  suivante du guide. C'est l'orchestrateur qui décide de la révision, non l'arbitre. Une révision change la version du
  guide, et les strates concernées sont réannotées sur le développement.
- `journal_regles_scelle.md`, pour la partition **scellée**. Il est rangé avec les références scellées, hors de portée
  des développeurs. Il ne sert **jamais** à réviser le guide. On n'en rapporte que des agrégats (le nombre de règles,
  le nombre d'unités touchées).

Une règle ne mentionne jamais une sortie du moteur : l'arbitre n'en voit aucune.

---

## 6. Ce qui se compte

- **L'accord** entre les annotateurs (le κ sur la fonction, la représentabilité, l'ambiguïté, la part des lectures
  mutuellement incluses) se calcule sur les fiches X et Y, **avant** l'adjudication, par strate et par langue. La
  décision de l'arbitre ne le change pas.
- **Les classements** de l'arbitre, par strate et par langue : erreurs d'annotation (par annotateur, après la levée de
  l'anonymat par le script), ambiguïtés intrinsèques, erreurs des deux, lectures ajoutées, désaccords de forme.
- **L'ancrage** : la part des points où la décision finale diffère de la lecture première, et l'accord de la lecture
  première avec chacune des deux fiches.

Les mesures défavorables sont gardées. Pour la partition scellée, seuls des agrégats sortent.

---

## 7. Les interdits

- Ne pas voir, chercher ni déduire la requête produite par le moteur, ni son classement de l'unité.
- Ne pas modifier les fiches X et Y, ni la lecture première une fois scellée.
- Ne pas réviser le guide d'annotation ; proposer une règle au journal de développement.
- Ne rien rapporter du scellé unité par unité.
- Ne pas trancher par une source hors de la feuille.
- Pas de repli silencieux : une unité que l'arbitre ne peut pas trancher (une feuille incomplète, une fiche illisible)
  est signalée à l'orchestrateur, et ni la lecture d'une fiche ni l'ambiguïté ne sont retenues par défaut.
