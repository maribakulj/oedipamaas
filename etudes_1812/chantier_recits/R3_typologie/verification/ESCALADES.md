# R3 : vérification des escalades de l'architecte (TYPOLOGIE.md § 0 et § 7)

Rôle : semantic-auditor. Tout est en lecture seule : le worktree `/home/user/oedipamaas-r3-wt` (16e54e6), la base
`/home/user/donnees/base_mesure_r3` et les sorties `R3_mesures/`. Je n'ai lancé aucune exécution du moteur.

## (a) 41D2651 « embroidery », C4, mort-harold-F7.fr : **confirmé, avec deux nuances**

Trace (`R3_mesures/complet/brut/M0/C4.jsonl`, document `mort-harold-F7.fr::C4`, et `graphes/M0/C4.jsonl`) :
- Le graphe est `doc(fr, notice)`. Il ne contient que `scène`, `bataille` et `broderie` (avec `narratif` et `médiéval`),
  tous `affirme` / `represente`, plus `relation(r_1_6, e_1_1, sur, e_1_6)`. Le texte ne décrit pas l'image : « broderie »
  désigne le support (« sur une broderie »).
- Le code a le statut `candidat`. Sa preuve unique : `belnap V`, `certification.positive = true`, `hypotheses []`,
  `verificateur accepte`, avec la justification `j([], type(v(e_1_1),broderie), appui(e_1_6, …,
  couverture(broderie, mot(fr,broderie), …)))`. Même résultat en M1.
- C'est le seul `candidat` de C3 et C4, en M0 comme en M1. Tous les autres codes sont `conditionnel` ou `non_certifie`.

**Ce qui rend la conclusion possible.** Il faut trois conditions, réunies ici :
1. **La portée par défaut.** `interpretation.pl:448` :
   `qualificatif(…, portee(A, Por)) :- ( porte(…) -> Por = P ; Por = represente ).` Ce défaut vaut pour tous les genres,
   `notice` et `titre` compris. Or « broderie » n'est ni dans `support/1`, ni dans `technique/1`, ni dans `materiau/1`
   (`interpretation.pl:80-84, 688-693`). L'option `portees` (`portee_du_discours`, règle « H2 : la notice, `non_ancre` »)
   n'était pas active (`surete: []`). La modalité vaut `affirme` par le même mécanisme (ligne 447).
2. **L'absence du mot dans K.** Ce point manque à E-a. « broderie » est absent de WOLF : `grep -c broderie
   /home/user/donnees/base/ressources.pl` donne 0. Le compilateur garde donc le mot (`mot(fr,broderie)`) et l'appui est
   une égalité de mot, **sans aucune hypothèse de sens**. Sur la même ligne, « bataille » (45H3, compilé `compilee`) est
   dans WOLF : sa preuve porte 7 hypothèses `connaissance_non_attestee` et `inventaire_non_exhaustif`, d'où le statut
   `conditionnel`. Il y a donc une **asymétrie** : un mot que K connaît donne une conclusion conditionnelle, un mot qu'il
   ignore donne une conclusion inconditionnelle.
3. **Un plafond qui ne vise pas ce cas.** Seule la compilation `partielle` (parenthèse « ornement vestimentaire » non
   lue) arrête le code à `candidat` (`codage.pl:403-407`). Avec une compilation `compilee`, le même appui donnerait
   `etablissable`. Il ne donnerait pas `etabli`, parce qu'aucune famille n'est justifiée (`codage.pl:405, 423`).

**Nuance 1.** « Conclusion inconditionnelle » est exact pour la satisfaction (suffisante `etablie`, sans hypothèse).
Ce n'est **pas** un code établi : `exploitable: false`, `usage.classe: exploratoire`. L'invariant « la couche
conditionnelle n'est jamais promue » tient. La qualification « certification indue au sens sémantique, sans violation du
noyau » est juste.

**Nuance 2.** La protection des 2032 autres codes C4 est **accidentelle**. Ils sont `conditionnel` à cause des hypothèses
de sens ou de WOLF, pas d'une hypothèse liée au fait que le texte est une notice. Aucune hypothèse de la preuve ne dit
« le texte ne décrit pas l'image ». Pour un mot absent de K et un libellé compilé en entier, rien n'empêcherait
`etablissable`, puis `etabli` dès qu'une famille serait justifiée.

La cause est donc en amont du noyau (portée par défaut). E-a la décrit correctement. Il faut y ajouter la condition 2
(égalité de mot sans hypothèse) et la nuance 2.

## (b) M1 ne produit jamais `non_ancre` : **confirmé, avec une nuance**

- Code : `mondes.pl:261-268`. `requalifier/5` ne transforme `represente` qu'en une valeur que donnent
  `monde_nominal/3` ou `monde_proposition/3`, c'est-à-dire `oeuvre`, `histoire` ou `represente` (lignes 115-154). Aucune
  clause ne produit `non_ancre`. La ligne 120 donne `H =:= 0 -> M = represente  % sans verbe : une notice décrit`. Seule
  la version 1 (`interpretation.pl:905-913`, `requalifier_portee` → `non_ancre`, avec `OEDIPAMAAS_ANCRAGE=v1`) en produit.
- Mesure (graphes complets) : M1 C1 donne `represente` 1634 et `oeuvre` 6 ; M1 C3 donne `represente` 245 et `oeuvre` 4 ;
  M1 C4 donne `represente` 436, `autre_oeuvre` 16, `histoire` 12 et `oeuvre` 10. Il n'y a **aucun `non_ancre`**, ni en
  M0. En M1, le graphe C4 de mort-harold FR garde `broderie` en `represente`.
- Documentation : `docs/ASSERTIONS.md:31` dit que `non_ancre` est le « défaut hors des descriptions visuelles, REFONTE
  F1 ». `interpretation.pl:891-896` dit : « Le reste a la portée non_ancre ». Les deux décrivent la version 1, pas la
  version 2, qui est le défaut de `ancrer/6` (lignes 901-904).

**Nuance.** « Jamais » vaut pour la configuration mesurée (`surete: []`). Avec l'option `portees`, `qualifier/4` peut
écrire `non_ancre` (`portee_du_discours`, `portee_nominale`, lignes 730-747). `mondes:requalifier` le laisserait passer,
puisque la clause `requalifier(_, _, _, F, F)` (ligne 268) le conserve. M1 v2 ne le **produit** donc pas, mais il peut le
**transmettre**.

J'ajoute un écart que E-b ne cite pas. Juste après la table, `ASSERTIONS.md` dit : « il n'y a pas de valeur par défaut
(une valeur implicite serait une décision cachée) ». Or `interpretation.pl:447-448` impose bien les défauts `affirme` et
`represente`. C'est cette décision cachée qui rend (a) possible.

À décider (propriétaire), avec trois options :
1. documenter la version 2 telle qu'elle est ;
2. rétablir `non_ancre` comme défaut des genres non descriptifs (version 1, ou version 2 complétée) ;
3. au minimum, faire porter à toute assertion tirée d'un texte `titre` ou `notice` une hypothèse explicite de figuration,
   qui rendrait (a) conditionnel.

## (c) Les `incomplet` sans preuve comptés par le filtre (ii) : **confirmé, et plus étendu que ce qu'annonce E-c**

Recompte (`R3_mesures/contraint/brut/M0/C1.jsonl` contre `complet/brut/M0/C1.jsonl`) :
- M0 C1 contraint : 2543 codes `incomplet`. 471 ont une preuve (tous `conditionnel` au passage complet). 2072 n'en ont
  aucune (raison `budget_interrompu`, parfois avec `compilation_partielle`). Parmi ces 2072 : **1770 sont absents du
  passage complet** (le chiffre de l'architecte), 133 y étaient `conditionnel`, 168 y étaient `incomplet` avec une
  preuve, et 1 y était `non_certifie`. 471 + 133 = 604, ce qui rejoint le § 6. Les codes sans preuve viennent de deux
  documents seulement : fils-prodigue FR (851) et mort-harold FR (1221).
- Les 5 interdits de M0 C1 sont confirmés, tous avec 0 preuve : 73C8643, 73C8644, 73C86462, 31E23461, 31E23462.
  31E23462 est de certitude `basse`.
- **E-c en omet d'autres** : M0 C2 en compte 6 (avec 73C86451), M1 C1 en compte 1 (73C8644) et M1 C2 en compte 2. Tous
  sont sans preuve (`comparaison/codes_par_ligne.jsonl`).
- **L'effet atteint aussi le rappel, pas seulement les interdits.** Au passage contraint M0 C1, les `incomplet` sans
  preuve comprennent 6 `exact` de certitude haute, 8 généralisations et 21 surspécifications. La surspécification est
  créditée au rappel selon l'option A. Résultat : le rappel micro (ii) du passage **contraint** (0,5097) dépasse celui du
  passage complet (0,5065), et les thèmes trouvés passent de 19 à 20. Un passage avec moins de temps paraît donc
  meilleur.
- Contre-exemple minimal : `mort-harold-F7.fr`, `49L12`, classe `exact`, certitude haute. Le code est **absent** du
  passage complet. Au passage contraint, il est `incomplet` avec 0 preuve, et le filtre (ii) le crédite au rappel.

Le moteur ne fait rien d'indu : `incomplet` dit honnêtement « non décidé, budget épuisé ». L'artefact vient de la
mesure, car le filtre (ii) (`comparer_etalon.py:445-447`, `filtre == "tous" → set(codes)`) traite un code non décidé
sans preuve comme un code attribué. À décider (protocole § 4), avec trois options :
1. exclure de (ii) les `incomplet` sans preuve ;
2. les compter à part ;
3. garder (ii) tel quel, en déclarant qu'il mesure l'émission, pas l'attribution.

Les mesures n'ont pas été modifiées.

## (d) Point nouveau : une définition affaiblie sans être déclarée (individu + attribut)

Je le signale à l'orchestrateur ; c'est à vérifier, puis à décider. `11I62(DAVID)41` « David penitent » donne
`requete_compilee(…, individu, …, nom(v(p),['DAVID']), …, compilee, [], individu/1/[[nom]])`
(`base_mesure_r3/requetes_index.pl:17895`). La même forme touche **61** codes anglais de la forme `X(NOM)n`, compilés en
`nom(...)` seul avec le statut `compilee` et `[]` : « St. Barnabas preaching », « St. Vincent de Paul preaching », « most
important deeds of Thoth », « saint Kilian with saint Kolonat and saint Totnan »…

Cela semble contredire `definitions.pl:57-60` (« Une erreur de lecture rend une définition trop forte […], jamais trop
faible ») et la règle « pas de repli silencieux ». Le statut `compilee` ôte de plus le plafond `candidat` qui a contenu
(a). Aujourd'hui, une preuve sans hypothèse donnerait au plus `etablissable`, puisqu'aucune famille n'est justifiée.

Le contre-exemple exécutable est la ligne citée. Il n'est pas jugé sur une sortie : je n'ai pas cherché de cas
`etablissable` produit.
