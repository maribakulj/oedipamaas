# Transmettre le contexte du texte aux politiques de préférence (interface 2)

**Statut : spécification proposée, non implémentée, révisée après revue ciblée.** Rédaction : rôle `formal-architect`,
25/12/2026, branche `claude/spec-contexte-preference`, créée depuis `main` (`4624beac`). Première version : `b70b7a28`.
Révision : d'après la revue `semantic-auditor` du 25/12 (B1, M1 à M4, m1 à m10) et les décisions de l'orchestrateur qui
l'ont suivie (`4dfe00ab`, `31d49222`) ; seconde révision : d'après la contre-revue du même rôle (NM1, NM2, n1 à n4) et les
décisions de l'orchestrateur qui l'ont suivie. La table du § 11 relie chaque point des deux revues à la section corrigée. Aucun fichier du noyau, du
vérificateur, de l'oracle ni de l'interpréteur de référence n'est modifié par ce document. Il complète
`docs/POLITIQUE_PREFERENCE.md` (désigné ci-dessous par « PP »), dont il garde toutes les décisions (G1, F-19, F-26, Q1 à
Q10 du § 12), et il prépare le branchement de l'hypothèse H1 : la composition (B2, Lesk), où Lesk ne fait que
départager les ex æquo du rang de traduction.

**Prérequis.** Les modules `oedipamaas/socle/contexte_lesk.pl` et `contexte_classement.pl` viennent de la PR 122
(`claude/sel-x7-coherence-selection`), désormais fusionnée sur `main` (`bcdd7e4a`), et `main` est fusionnée dans cette
branche. Les mesures citées viennent de `docs/mesures/SEL_TIRAGE2.md`, `SEL_X7_3_X7_4.md` et `SEL_X7_6_X7_7.md`. Les mesures faites pour ce document, ses scripts et ses sorties sont dans le brouillon
`/home/user/brouillons/formal-architect_contexte/` (§ 10).

---

## 0. Résumé

**L'interface, en cinq lignes.**
1. Ce qui est transmis : une **vue lexicale du texte**, terme clos `vue_texte(1, Phrases, Texte, Passages)` ; les lemmes
   pleins de chaque phrase, ceux du texte entier, et, pour chaque passage du graphe, sa phrase et les lemmes de ses
   jetons. Ni l'arbre UD, ni le graphe.
2. Elle est construite **une fois par document**, par une fonction pure, dans la commande, après le lecteur et avant
   `coder/5`, à partir des phrases que l'analyseur a rendues et des passages du graphe.
3. Elle descend par l'option `contexte(Vue)` de `coder/5`, `satisfaire_lot/5`, `satisfaire/5` et
   `solutions_classees/5`, est posée dans le module du document (`M:contexte/1`) et arrive à la politique dans
   `ctx(LT, LQ, [texte(Vue)])`. La portée de la clé est la phrase, puis le texte.
4. La signature `cle_candidat(+Nom, +Ctx, +Candidat, -Cle)` est inchangée. Seule une politique qui déclare un contexte
   reçoit `ctx/3` ; les autres reçoivent `ctx(LT, LQ)` comme aujourd'hui.
5. Le registre de production reçoit `politique(rang_traduction_lesk, 1, contexte(texte(1), [rangs_sens,
   signatures_lesk]))`, de clé `k(CleB2, lesk(-ScorePhrase, -ScoreTexte))`. Un sens témoin hors de K (repli D20
   `mot(LT, W)`, dont toute relation sous le K actuel) reçoit `lesk(0, 0)` : c'est un élément **nouveau** de la v1
   (§ 3.5), et la clé est **totale** sur tout candidat que le noyau peut produire (lemme T, § 4.2, sous la condition
   P1, contrôlée). Le noyau garde un mémo
   des clés par module de document, et le test statique est étendu : imports permis et nommés, liste blanche des modules
   cibles et des prédicats appelables, autochargement exclu, aucun but construit ni variable en position de but,
   primitives interdites (§ 3.8). La politique demande un K compilé : sous `--k historique`, le défaut, elle est refusée
   (code 2, § 3.7).

**Les garanties.** L'énoncé général « une préférence qui ne fait que réordonner des sens ou des preuves admissibles ne
change aucune conclusion en calcul complet » est **réfuté**. Un contre-modèle exécuté existe : la proposition 2 bis de
PP, `ce_incompletude`. Une préférence qui réordonne les candidats d'atomes `nom` y rend `etablie` là où l'ordre
historique rend `etablie_sous_hypotheses`, et toutes les preuves sont acceptées. L'énoncé est en revanche **démontré
dans le domaine de l'interface**. Ce domaine a quatre conditions : L reste la clé primaire, G1 tient, il y a un seul
point d'appel, et la clé est une fonction **totale** de (candidat, contexte du document). (B2, Lesk), telle que le § 3.5
la définit après révision, est dans ce domaine (lemme T, sous la condition P1 du § 4.2, contrôlée et nommée). Dans ce
domaine, et en calcul complet, la politique laisse inchangés le statut, la projection {(σ, classe)}, `Cmin`, `NCmin` et
`Fmin`. Elle ne certifie rien. Sous budget seul, le résultat est le même. Sous délai, rien n'est garanti (§ 4.5). Les
sept garanties de la propriétaire tiennent toutes (§ 4.6). Une seule reste conditionnelle, comme aujourd'hui : que le
vérificateur accepte toute combinaison compatible. C'est observé (T6), non démontré.

**Ce qui n'est pas invariant, et qui est déclaré comme tel.** L'**exploitabilité** d'un code `etabli` (sa raison
« clôture postulée » ou « alias réfuté ») et la **qualification** d'un code (postulats, connaissances non attestées ou
contestées) lisent les preuves affichées. Elles dépendent donc du témoin, donc de la politique, même en calcul complet
et dans le domaine du théorème C (contre-modèle CE-2 de la revue). C'est déjà vrai sous `rang_traduction_cumule`. Elles
sont **mesurées**, non exigées (§ 4.7, T-C1). Le commentaire de `oedipamaas.pl` (aide de `--preference`, l. 191-192),
l'en-tête de `satisfaction.pl` (l. 14-15) et PP § 13.2 affirment le contraire : ils sont inexacts, et seront corrigés à
l'implémentation (§ 4.7).

**Le coût.** Les ex æquo de B2 sont fréquents en français et presque absents en anglais :

| | occurrences de tête à égalité | candidats dans un groupe à égalité |
|---|---|---|
| français | 51 % et 54 % (tirages 1 et 2) | 74 % et 76 % |
| anglais | 0,3 % | 1 % |

Une clé de Lesk coûte environ 55 µs. Mais le noyau range les candidats d'un atome à **chaque** substitution de chaque
requête. Sur 40 documents de développement, un document français demande en médiane 57 000 rangements de candidats
lexicaux, pour seulement 312 couples (passage, sens) distincts. Cela donne :
- **sans mémo**, environ 3,2 s par document français médian (+27 % du raisonnement), soit environ 67 min pour 1 000
  documents ;
- **avec le mémo des clés par document** (§ 3.6), une clé par candidat distinct (2 382 en médiane) : environ 0,13 s
  par document français médian. S'y ajoutent la recherche dans le mémo (0,25 à 0,32 µs par rangement, mesurée par la
  revue : environ 17 ms) et la copie de la vue, lue seulement en cas d'absence du mémo (2,4 à 12 µs par copie, une par
  candidat distinct : 6 à 29 ms). Au total, de 0,15 à 0,18 s par document français médian (de +1 à +2 %), soit environ
  3 min pour 1 000 documents français (§ 6.4).

Le mémo est donc une condition de la spécification, pas une optimisation facultative. La lecture paresseuse de la vue
en est une aussi : relue à chaque appel, elle coûterait à elle seule de 0,04 à 0,8 s par document (§ 6.4).

**La reproductibilité.** Le calcul est déterministe : des ensembles, des entiers et un tri total, et aucun flottant à
l'exécution. L'index `signatures_lesk` est un produit versionné, avec son empreinte de code (`empreinte_code.pl`). Il est
**lié au K** : les bases françaises dépendent des alignements de K. Il est aussi **lié à l'analyseur**, puisque les
lemmes du contexte et ceux des gloses doivent sortir du même UDPipe et des mêmes modèles. Une autre K ou un autre
analyseur est refusé, sans dérogation.

Les modifications prévues périment toutes les bases existantes : `satisfaction.pl`, `oedipamaas.pl` et
`empreinte_code.pl` entrent dans l'empreinte de la chaîne, et `rangs_sens` est périmé par `empreinte_code.pl`. Il faut
donc reconstruire à l'identique, puis faire une recette. `historique` et `rang_traduction_cumule` restent identiques
bit pour bit, hors `versions.regles`. Les mesures de référence ne sont ni rejouées ni remplacées.

**L'arbitrage.** Aucun arbitrage de la propriétaire n'est nécessaire sur la **garantie logique**, à deux conditions,
désormais remplies par cette révision : la clé est totale (B1, lemme T), et la dépendance de l'exploitabilité au témoin
est déclarée et mesurée (M1, option (a), décidée par l'orchestrateur). Il n'en faut pas non plus sur l'**orientation**,
puisque SEN-24 et PRINCIPES § 3.2 nomment Lesk étendu. Une question se pose en revanche sur la **méthode** et sur la
**dépense**. Le gain établi par H1 (+4,6 points) est une espérance sur les ordres compatibles, mesurée hors moteur.
Départagé de façon déterministe, comme le fait le moteur, l'écart vaut +3,6 [−0,7 ; +7,7] : son intervalle contient 0.
Faut-il brancher le noyau avant de mesurer l'effet sur les preuves (X7.10), ou mesurer d'abord en mémoire ? La question
est formulée au § 8, avec ses options. **Choix provisoire de l'orchestrateur : (B), précédée de A0** (§ 7.0). Le rejeu
en mémoire ne modifie ni le noyau ni les bases ; l'arbitrage de la propriétaire ne sera demandé qu'avant le branchement,
et seulement si le rejeu le justifie.

---

## 1. Ce qui est établi, et ce qui ne se transfère pas tel quel

**Établi** (`SEL_TIRAGE2.md`, préinscription vérifiée avant calcul) : en français, sur 307 occurrences neuves évaluées,
(B2, Lesk) bat B2 en A@1 strict de **+4,6 [+1,7 ; +7,4]**, p de Holm 0,004 : H1 est retenue. En anglais l'écart est nul,
parce que B2 n'y laisse presque pas d'ex æquo.

**Quatre écarts entre la mesure et le moteur**, qui interdisent de lire +4,6 comme le gain du moteur :

| | mesure SEL | moteur |
|---|---|---|
| unité | une occurrence ; **tous** les sens du lemme dans K | un atome d'une sélection, sous une substitution ; les seuls candidats admissibles qui atteignent le concept de l'atome |
| clé primaire | aucune | L, le nombre d'hypothèses (PP § 4.2) ; Lesk ne départage qu'à L **et** B2 égaux |
| ex æquo résiduels | espérance sur tous les ordres compatibles | l'ordre historique (H, puis l'appui), donc les identifiants |
| sens retenu | le premier de l'ordre | le premier candidat **qui a une complétion compatible** (INC-1 à INC-6) ; un choix peut en forcer un autre (PP § 1.1, constat 1) |

La sensibilité « ex æquo départagés par le nœud K » est la plus proche du moteur sur le troisième point : elle donne
**+3,6 [−0,7 ; +7,7]**, et son intervalle contient 0. Les premier, deuxième et quatrième écarts ne sont mesurés par
aucune expérience faite. C'est l'objet de X7.10 (§ 7.2). Ce document ne présente aucun gain du moteur comme établi.

---

## 2. Notations

- Un candidat est `candidat(Ai2, Ap, Hs, L)`, avec `Ap = appui(O, E, P, Lien)`. `P` est le passage de l'assertion
  citée ; tout appui lexical (`type`, `propriete`, `evenement`, `relation`, `genre`) en porte un. `Lien` vaut
  `chemin(W, [S0|_])` ou `couverture(W, S0, _)` : c'est le **sens témoin** S0 du mot W. S0 est de deux formes
  exactement (`sens_calcul/6`, `satisfaction.pl`) : un **nœud de K** (un N tel que `K:sens(LT, Cat, W, N)`), ou le
  **repli** D20 `mot(LT, W)` quand W n'a aucun `sens/4` dans la langue du texte (nature `repli`, ou `retenu` sous
  `retenu/3` ou `lexique_partiel/1`). Un nœud de K, **tel que le noyau le voit**, est de l'une de trois formes :
  - un **entier**, pour un synset WordNet : `connaissances_k:noeud/2` convertit l'identifiant `wn30:<décalage>-<pos>`
    du `k.pl` par `commun_k:noeud_wn/2` (préfixe 1 à 4 devant le décalage), et l'adaptateur du K historique rend aussi
    des entiers ;
  - un **atome** non vide, pour tout autre nœud du `k.pl` (concepts Iconclass, AAT…) ;
  - `ouvert(Id)`, pour un sens ouvert (`format_k.pl`, types `texte` et `sens_decl` : `un_de([atom, ouvert_t])` au
    niveau du `k.pl`).

  Aucune de ces formes n'est `mot(_, _)`. C'est tout ce qu'exigent le cas 2 du § 3.5 et la proposition N. Les K
  synthétiques des tests suivent la même règle : leurs nœuds sont des entiers, des atomes ou des `ouvert(_)`, jamais
  `mot(_, _)` (§ 7.1).
- B2 est `rang_traduction_cumule` v1 (PP § 7.2). Sa clé vaut `r(0, R)`, `r(1, 0)` ou `r(0, 0)`.
- Lesk est la clé de `contexte_lesk:cle_lesk/6`, `lesk(−SP, −ST)` (`SEL_X7_3_X7_4.md`, § 2.2).
- ≺ est l'ordre de rangement d'un atome hors `nom`, `(L, Clé, Hs, Ap-Ai2)` en ordre standard (PP § 6.1 ter).

---

## 3. L'interface

### 3.1 Ce qui est transmis, et pourquoi pas davantage

| contenu possible | utile à (B2, Lesk) ? | transmis en interface 2 |
|---|---|---|
| les langues `LT`, `LQ` | oui (B2) | oui, comme en interface 1 |
| les lemmes pleins de la phrase de l'occurrence | oui (score de phrase) | **oui** |
| les lemmes pleins du texte | oui (score de texte) | **oui** |
| la phrase de chaque passage du graphe | oui (trouver la phrase du candidat) | **oui** |
| les formes, positions, traits, l'arbre UD (têtes, relations) | non ; seule X7.7 (préférences de sélection) en aurait besoin, et H2 n'est pas retenue | **non** |
| les autres occurrences du même lemme et leurs sens préférés | non ; X7.6 (cohérence) en aurait besoin, et elle demande une seconde passe, qu'une clé par candidat ne peut pas exprimer | **non** |
| le graphe (assertions, polarités, portées) | non | **non** |

**La raison du minimum.**
- La politique ne doit pas pouvoir réinterpréter le texte à côté du lecteur. Si elle recevait l'arbre UD ou le graphe,
  elle pourrait refaire une analyse syntaxique ou sémantique que le noyau ne verrait pas. Cela irait contre la
  séparation de l'interprétation et de la déduction (ORI-24).
- Un sac de lemmes pleins ne porte aucune structure : il ne peut qu'ordonner.
- Transmettre l'arbre, les autres occurrences ou le graphe sera une **interface 3**, avec sa spécification et sa
  revue. Ce n'est pas un champ de plus qu'on ajouterait en silence.

### 3.2 La vue lexicale du texte : définition exacte

```
vue_texte(Definition, Phrases, Texte, Passages)
  Definition  1                      la version de cette définition (toute modification : 2)
  Phrases     [phrase(I, Lemmes)]    I = 1..n dans l'ordre des phrases de l'analyse ; Lemmes : ensemble ordonné (sort/2) d'atomes
  Texte       Lemmes                 la réunion ordonnée des Lemmes de toutes les phrases
  Passages    [P-p(I, R)]            pour chaque passage(P, D, F) du graphe : I la phrase qui contient D (0 : aucune, ou
                                     plusieurs) ; R l'ensemble ordonné des lemmes des jetons du passage (point 3) ;
                                     la liste est triée par P (sort/2)
```

1. **Les phrases** sont celles que l'analyseur rend à la commande pour le texte de figure, dans `analyse(Phrases, _)`
   (`analyse_de_langue/3`), **avant** toute correction du lecteur (`analyse_corrigee.pl`). Le titre n'en fait jamais
   partie (F-37). La vue d'un document ne lit ni les autres documents du lot ni leurs analyses : `analyser_lot/3`
   segmente chaque texte à part (`--immediate`, `test_lecture_independante.pl`).
2. **Les lemmes pleins.** Un mot compte s'il remplit trois conditions :
   - sa catégorie est `NOUN`, `PROPN`, `VERB`, `ADJ` ou `ADV` ;
   - son lemme a au moins une lettre (`code_type(C, alpha)`) ;
   - il est passé en minuscules par `string_lower/2`, puis converti en atome.

   C'est la définition de `mots_pleins_conllu/2` (`outils/sel/ressources_contexte.pl`). Les deux lecteurs n'ont pas la
   même entrée : la mesure lit des `jeton(Id, Forme, Lemme, Upos, Plage)` (chaînes, lecteur CoNLL-U de la mesure), le
   moteur des `mot(Id, Forme, Lemme, Cat, Traits, Tete, Rel, Debut, Fin)` (atomes, `conllu.pl`, qui ignore les lignes de
   mots composés `1-2` et les nœuds vides `1.1`, et donne aux mots d'une contraction les positions de leur jeton).
   L'implémentation **déplace** donc le seul noyau commun, `lemme_plein(+Lemme, +Upos, -Atome)` (échoue si le mot n'est
   pas plein ; `Lemme` et `Upos` atomes ou chaînes, normalisés par `atom_string/2`), dans `contexte_texte.pl`, et chaque
   lecteur l'appelle par un **adaptateur** défini ici :
   - moteur : `mot(_, _, Lemme, Cat, _, _, _, _, _)` donne `lemme_plein(Lemme, Cat, A)` ;
   - mesure : `jeton(_, _, Lemme, Upos, _)` donne `lemme_plein(Lemme, Upos, A)`. Une ligne de mot composé a l'UPOS `_` :
     elle n'est jamais pleine, et son absence chez le moteur ne change pas les lemmes.

   `mots_pleins_conllu/2` garde sa signature et son résultat ; son corps appelle `lemme_plein/3` sur chaque jeton, sans
   recopie de la règle. L'équivalence des deux lecteurs sur les CoNLL-U de la mesure est un test (T-C5, point 4).
3. **Le passage, sa phrase et ses lemmes.**
   - L'**étendue** d'une phrase est [min Début, max Fin) sur ses seuls mots qui ont des positions (Début ≥ 0). C'est la
     règle `phrase_contient/2` de la mesure, dont le lecteur ne retient que les jetons qui ont un `TokenRange` (les
     autres ont la plage `aucune`). Une phrase dont aucun mot n'a de positions n'a pas d'étendue : elle ne contient aucun
     passage, mais ses lemmes comptent dans `Phrases` et `Texte`, comme dans la mesure. Il n'y a donc pas d'erreur
     « phrase sans positions ».
   - I est l'**unique** phrase dont l'étendue contient D ; s'il n'y en a aucune, ou plusieurs, I vaut **0**.
   - R est l'ensemble ordonné des lemmes, en minuscules (`string_lower/2`, puis atome), de tous les mots de la phrase I
     dont la plage [Début, Fin) est incluse dans [D, F) ; R = [] si I = 0.
   - Les noms joints (`passage_nom`) se traitent comme les autres.
   - **Aucune erreur n'est levée à la construction.** Une erreur levée ici porterait sur tout passage, y compris ceux des
     noms, que G1 ne range jamais, et élargirait sans nécessité le domaine d'échec par rapport à `historique`. Le cas
     I = 0 n'est une erreur qu'au moment où une clé en a besoin (§ 3.5, erreur `contexte_passage_hors_phrase(P)`).
4. **Le contrôle.** `contexte_texte:vue_valide/1` contrôle la forme : un terme clos, des listes ordonnées sans doublon,
   chaque I dans 0..n, chaque R un ensemble ordonné d'atomes. `options_valides/1` l'appelle.

Le constructeur est un nouveau module Prolog, `oedipamaas/socle/contexte_texte.pl`, avec
`vue(+Phrases, +Graphe, -Vue)` et `vue_valide(+Vue)`. C'est une fonction pure de ses deux arguments. Il ne lit ni K, ni
une base, ni une variable d'environnement.

### 3.3 Le moment et le chemin de la transmission

1. **La commande** (`oedipamaas.pl`, `calcul_noyau_/7`). Elle construit la vue après `lire_la_figure/5` et la
   validation du graphe, avant `codage:coder/5`. Le temps de construction est compté dans `couts_ms.lecture`. Le graphe
   de la vue est le graphe **validé** `Fs`, celui que la commande passe à `coder/5`. Le noyau, lui, voit un graphe
   dérivé de `Fs` (point 2) ; les deux ont les mêmes passages.

   Elle ne la construit **que si** la politique du lot en déclare une, c'est-à-dire si ses données sont de la forme
   `contexte(texte(1), _)`. Sous `historique` et sous `rang_traduction_cumule`, rien n'est construit ni transmis. C'est
   la condition de T1 (§ 7.1).
2. **`codage:coder/5`** accepte l'option `contexte(Vue)` et la transmet telle quelle, comme `preference(Nom)` : elle
   entre dans la liste `Ob` des options du noyau (à côté de `budget`, `echeance` et `preference`), que **toutes** les
   requêtes du codage reçoivent. Cela couvre :
   - le lot des suffisantes et des nécessaires (`codes/6`, `lot_necessaires/5`), sur `G = normalisation:enrichir(L, Fs)`
     (ou `G = Fs` sous `normaliser(non)`) ;
   - sous `derivations(oui)`, le lot des dérivations : `satisfaire_lot/5` sur le graphe augmenté `Gd`, puis
     `etablie_verifiee/7` sur `G1` ou `Gd`, dans `sous_derivations/7` et `code_derive/10`.

   Aucune de ces requêtes ne reçoit `preference(Nom)` sans `contexte(Vue)` quand la politique en déclare un : ce serait
   l'erreur `politique_sans_contexte` (point 3), jamais un repli. **Le graphe que voit le noyau** est donc `G`, ou `Gd`
   sous `derivations(oui)`. Aujourd'hui `enrichir/3` rend `Fs` inchangé (aucune règle certaine). Les assertions que
   `enrichir/3` ou les règles hypothétiques ajoutent gardent **le passage** de l'assertion dont elles viennent (en-tête
   de `normalisation.pl`) et n'ajoutent aucun `passage/3`. Les passages de `G` et de `Gd` sont donc ceux de `Fs`, que
   la vue couvre. C'est une propriété du code de `normalisation.pl`, non une garantie du type : T-C7 la contrôle
   (§ 7.1), et sa violation lève `contexte_passage_inconnu(P)` (§ 3.5), jamais un repli.
3. **Le noyau** (`satisfaction.pl`) :
   - `option_valide(contexte(V)) :- contexte_texte:vue_valide(V).` ;
   - `options_valides/1` exige : **exactement une** option `contexte(_)` si la politique demandée déclare un contexte,
     **aucune** sinon. Les trois erreurs, qui ne sont pas des replis :
     - une politique à contexte sans vue : `options_invalides`, motif `politique_sans_contexte(Nom)` ;
     - une vue sans politique qui l'emploie : `options_invalides`, motif `contexte_sans_usage` (« aucune option sans
       effet », PP § 13.3 n° 10) ;
     - deux options `contexte(_)` ou plus : `options_invalides`, motif `contexte_multiple`.
   - `resoudre/6` et `solutions_classees_/6` appellent `poser_contexte(M, Opts)` à côté de `poser_preference/2`. Il
     pose `M:contexte(Vue)` ou `M:contexte(aucun)`. Le prédicat `contexte/1` s'ajoute à `predicats/1`.
   - `candidats_d_atome/5`, dans la seule branche « politique autre que `historique`, atome hors `nom` », forme le
     terme de contexte **seulement quand la clé d'un candidat est absente du mémo** (ou sous `memo(non)`). La relecture
     d'une clause dynamique copie le terme ; relue à chaque appel, la vue coûterait de 0,04 à 0,8 s par document
     (§ 6.4). Schéma (le mémo est au § 3.6) :

     ```prolog
     M:langues(LT, LQ),
     ... pour chaque Cand :
     (   memo_actif(M, T), trie_lookup(T, k(Pol, Cand), Cle) -> true          % relue : la vue n'est pas lue
     ;   M:contexte(C),                                                         % lue seulement ici
         ( C == aucun -> Ctx = ctx(LT, LQ) ; Ctx = ctx(LT, LQ, [texte(C)]) ),
         ... preference:cle_candidat(Pol, Ctx, Cand, C0) ...                    % le même et unique point d'appel
         ... contrôles (une solution, close), puis trie_insert(T, k(Pol, Cand), Cle) si le mémo est actif
     )
     ```

     La vue reste dans le module du document pendant toute la requête et pour toutes les requêtes du document. Elle
     ne change jamais entre `certifiable/5` et `preuve/6`. C'est la condition du § 4.2 (H3).
4. **La référence, l'oracle et le vérificateur** ne reçoivent pas l'option et ne changent pas (PP § 3).
5. **La portée** est la phrase du passage du candidat, puis le texte de figure entier. La clé les compare dans cet
   ordre, lexicographiquement. Elle ne lit aucun autre document du lot.

### 3.4 La signature de la politique et son contrat

La signature est **inchangée** :

```prolog
cle_candidat(+Nom, +Contexte, +Candidat, -Cle)
    Contexte  ctx(LT, LQ)                      une politique sans contexte (interface 1, inchangée)
              ctx(LT, LQ, [texte(Vue)])        une politique à contexte (interface 2) ; les champs inconnus sont ignorés
    Candidat  candidat(Atome, Appui, Hyps, L)
    Cle       un terme clos
```

`preference:contexte_langues/2` lit déjà `ctx(LT, LQ | _)`. Les points 1 à 6 du contrat (PP § 4.1) sont gardés tels
quels. Le point 3 est précisé, et un point 7 s'ajoute :

3. **Pure.** La clé ne lit le texte **que par la vue reçue**. Elle ne lit ni le graphe, ni l'analyse, ni K. Elle
   n'appelle ni `satisfaction`, ni `appui/6`, ni `compter/1`, ni le lecteur. Elle n'a aucun effet de bord, aucun mémo
   en particulier : le seul mémo est celui du noyau (§ 3.6). Elle ne lit aucun état global, hors l'état de préparation
   `index_pret/2` de `preference.pl` et les faits des modules d'index chargés (`rangs_sens`, `signatures_lesk`), qui ne
   changent pas pendant un document. Le test statique du § 3.8 (points 1 bis et 6 à 8 bis) contrôle ce point de façon transitive,
   sur le graphe d'appel de la clé.
7. **Fonction du candidat et du document.** Pour un même document, la clé est une fonction de `(Nom, Candidat)` seuls :
   la vue est fixe. Pour une politique qui déclare un contexte, une vue absente est une **erreur**,
   `politique_sans_contexte(Nom)`. La clé ne se calcule jamais sans elle.

### 3.5 La politique `rang_traduction_lesk`, version 1

```
cle_candidat(rang_traduction_lesk, Ctx, Cand, k(B, Lk))
  Vue  Ctx = ctx(LT, LQ, Champs) et texte(Vue) ∈ Champs ; sinon (dont Ctx = ctx(LT, LQ)) :
       erreur politique_sans_contexte(rang_traduction_lesk), pour TOUT candidat
  —    index_prepare_ou_erreur(rang_traduction_cumule), index_prepare_ou_erreur(rang_traduction_lesk)
  B    la clé de rang_traduction_cumule v1 pour (Ctx, Cand), calculée par LE MÊME prédicat (cle_b2/3, partagé par les deux
       clauses ; jamais une recopie)
  Lk   cas 1. lien non lexical (Lien n'est ni couverture/3 ni chemin/2 : egal, et les liens de nom) :   lesk(0, 0)
       cas 2. lien lexical (W, S0), S0 = mot(_, _) (repli D20 : mot sans sens/4 dans LT, nature repli
              ou retenu ; toute relation sous un K sans sens/4 de catégorie r) :                        lesk(0, 0)
       cas 3. lien lexical (W, S0), S0 nœud de K, Ap = appui(_, _, P, Lien), Cat la catégorie de l'atome :
          Cible = W en minuscules (string_lower/2), converti en atome
          p(I, R) = l'entrée de P dans Vue.Passages ; P absent : erreur contexte_passage_inconnu(P) ;
                  I = 0 : erreur contexte_passage_hors_phrase(P)
          Retire = ord_union([Cible], R)          l'ensemble retiré (point « La cible » ci-dessous)
          Sig   = la réunion ordonnée des Sg de signature_lesk(LT, Cat, Cle, S0, Sg), pour chaque Cle de
                  cles_du_lemme(W) (k/cles.pl) qui en a une ; aucune : erreur signature_absente(LT, Cat, W, S0)
          Lk    = contexte_lesk:cle_lesk(Cible, LemmesDeI \ Retire, Texte \ Retire, Sig \ Retire,
                                         signatures_lesk:idf_lesk(LT), Lk)        (\ : ord_subtract/3)
```

- **Le cas 2 est un élément nouveau de la v1.** La mesure SEL ne l'a jamais rencontré : elle ne porte que sur des
  lemmes qui ont des sens dans K. Sans lui, la clé n'était pas totale (revue, B1, contre-modèle CE-1) : tout document
  dont une relation du texte satisfait un atome `relation(_, of, _)` (14 212 occurrences de `of` et 20 253 de `de` dans
  les requêtes de `base_1512`) passait d'un résultat à une erreur, puisque le K `iconclass_04_aat202612` n'a aucun
  `sens/4` de catégorie `r`. La valeur `lesk(0, 0)` est celle d'un sens de signature vide : le sens de repli est le seul
  sens témoin possible de son mot, Lesk n'a rien à départager parmi les sens de ce mot, et la clé laisse l'ordre de B2
  (qui lui donne `r(1, 0)`), puis l'ordre historique. C'est une **valeur définie et testée** (T-C7, cas positifs), au
  même titre que `r(1, 0)` pour B2, et non un repli. La forme `mot(_, _)` identifie exactement le repli, puisqu'aucun
  nœud de K n'a cette forme (§ 2). L'erreur `signature_absente` reste pour un nœud de K sans signature ; le lemme T
  (§ 4.2) montre qu'elle ne peut pas survenir avec un index du K chargé.
- **La cible, et l'ensemble retiré.** W est le mot du graphe, après les normalisations du lecteur (et, en anglais, de
  `analyse_corrigee`). La vue, elle, est faite **avant** correction, à partir des lemmes d'UDPipe. Si W diffère du lemme
  UDPipe du jeton (gérondif réécrit, lemme corrigé, mot composé du lecteur), retirer W seul laisserait le lemme du jeton
  dans le contexte, et gonflerait les sens dont la signature le contient. L'ensemble retiré est donc `{Cible} ∪ R`, R
  étant les lemmes UDPipe des jetons du passage (§ 3.2, point 3). Dans la mesure, l'ensemble retiré était le seul lemme
  SEL de l'occurrence, qui est le lemme UDPipe du jeton dans les cas contrôlés (`contexte_de/4`, compte `Diff`). Les
  deux définitions coïncident quand W est ce lemme ; sinon l'écart est de cause « cible », compté par T-C5.
- **Le méta-appel.** La fermeture de l'idf est passée **qualifiée**, `signatures_lesk:idf_lesk(LT)`, au méta-prédicat
  `cle_lesk/6` (déclaré `meta_predicate … 2 …`). L'appel réel a lieu dans `contexte_lesk` (`call/3`). Le test statique
  le voit par un parcours syntaxique des sous-termes (§ 3.8, point 6), et non par les seuls appels de `xref`.
- **La factorisation de B2 (`cle_b2/3`).** Elle est une modification de `preference.pl` prévue à l'implémentation, et
  sa forme est fixée ici (contre-revue, NM1, option (a) décidée par l'orchestrateur) :
  - le corps actuel de la clause `rang_traduction_cumule` passe **tel quel** dans l'unique clause de `cle_b2/3`, dont
    la tête est `cle_b2(Ctx, candidat(Atome, appui(_, _, _, Lien), _, _), Cle)` ;
  - la clause de B2 devient exactement `cle_candidat(rang_traduction_cumule, Ctx, Cand, Cle) :- cle_b2(Ctx, Cand, Cle).`,
    avec trois variables distinctes en tête et rien d'autre dans le corps ;
  - la clause de Lesk calcule B par un seul appel `cle_b2(Ctx, Cand, B)`, sur ses propres `Ctx` et `Cand` ;
  - `cle_b2/3` est statique (ni `dynamic`, ni `multifile`), défini dans `preference.pl` seulement, et non exporté.

  La clé B2 reste ainsi une seule règle, lue par les deux clauses. Le test qui garde sa pureté porte désormais sur la
  clause de `cle_b2/3`, et deux tests nouveaux contrôlent les deux délégations (§ 3.8, point 5 bis ; § 3.9).

- **L'ordre réalisé.** `(L, k(B, Lk), Hs, Ap-Ai2)` égale `(L, B, Lk, Hs, Ap-Ai2)` lexicographiquement. Lesk ne
  départage donc que les candidats de même L et de même clé B2 : c'est la composition (B2, Lesk) de la mesure,
  restreinte à L égal.
- **Une signature vide n'est pas une signature absente.** L'index enregistre pour chaque sens de K une signature,
  vide s'il le faut : sens AAT, sens ouvert sans définition, ou glose vide. La raison de l'absence est dans l'index.
  Un sens vide a le score 0, comme dans la mesure. Un sens **absent** de l'index est une erreur : l'index est complet
  sur les faits `sens/4` du K qu'il déclare (§ 5.2).
- **Pas de repli.** Il n'y a ni clé par défaut, ni « historique si l'index manque ». Les cas 1 et 2 ne sont pas des
  défauts : ils sont définis par la **forme** du candidat, jamais par l'échec d'une recherche. L'abstention de Lesk
  (scores nuls partout) est une valeur, non une erreur : elle laisse l'ordre de B2, puis l'ordre historique.
- **L'ordre des contrôles.** La présence de la vue est contrôlée d'abord, pour tout candidat (contrat, point 7) ; puis
  la préparation des deux index ; puis la forme du lien. Les cas 1 et 2 ne lisent ni `Vue.Passages` ni l'index des
  signatures : un candidat de repli dont le passage serait hors phrase n'est pas une erreur.
- **Les langues.** La version 1 applique Lesk dans les deux langues, comme la mesure. En anglais son effet attendu est
  presque nul : 1 tête changée sur 373. Son coût avec mémo est négligeable (§ 6). Le restreindre au français serait une
  version 1 *différente* de la composition mesurée. Ce choix est noté, non retenu.
- **La version** passe à 2 dès que change l'un de ces éléments : la clé B2, la définition de la vue, celle des
  signatures (bases, voisins, liaison DBnary, normalisation), la formule de l'idf, l'ensemble retiré, l'ordre de
  composition, la portée, les cas 1 et 2 ou le traitement des absences.
- **La v1 est celle de cette révision.** Aucune v1 n'a été implémentée ni mesurée avant elle : les éléments ajoutés par
  la révision (cas 2, ensemble retiré, I = 0 traité à la clé) font partie de la v1, et ne sont pas une v2 ; de même, la
  définition 1 de la vue est celle du § 3.2 révisé (entrées `P-p(I, R)`). Ils sont
  déclarés comme **différences avec la composition mesurée** : le cas 2 est hors du domaine de la mesure ; l'ensemble
  retiré et la règle de la phrase sont contrôlés par T-C5.

### 3.6 Le mémo des clés, dans le noyau

**Le fait mesuré** (§ 6.2) : `candidats_d_atome/5` range les mêmes candidats des milliers de fois par document. Le
nombre médian de rangements d'un document français est 57 000, pour 2 382 candidats distincts et 312 couples (passage,
sens) distincts. Une clé de 55 µs sans mémo coûterait des secondes par document.

**La spécification.**
- `charger/2` crée un second trie par document, `M:memo_cles(T)`, à côté de `memo_trie/1`. Il ne sert que dans la
  branche à clé (politique autre que `historique`, atome hors `nom`) et seulement si `memo(oui)`, le défaut.
- La clé du trie est `k(Pol, Cand)`, Cand étant le candidat entier, clos. La valeur est la clé de la politique, après
  ses contrôles : une solution exactement, close.
- Au premier calcul, la clé est contrôlée, puis insérée. Les fois suivantes, elle est relue.
- Sous `memo(non)` (diagnostic), le mémo n'est ni lu ni écrit.
- La recherche et l'appel restent **dans le corps de `candidats_d_atome/5`**, pour que le point d'appel reste unique
  (§ 3.8). L'appel `preference:cle_candidat/4` y figure une seule fois, dans la branche « absent du mémo ». La vue
  n'est lue (`M:contexte/1`) que dans cette branche (§ 3.3).
- **La portée exacte.** Le mémo est propre au **module temporaire** M que crée `charger/2` pour un appel de
  `satisfaire/5`, `satisfaire_lot/5` ou `solutions_classees/5`, et il meurt avec lui. Il ne sert à aucun autre appel ni
  à aucun autre document. Sa clé `k(Pol, Cand)` omet LT, LQ et la vue. C'est correct parce que les options d'un appel,
  donc la politique, les langues (`M:langues/2`) et la vue (`M:contexte/1`), sont posées une fois avant tout calcul et
  sont **communes à toutes les requêtes du module** (hypothèse « options fixes », que `charger/2`, `poser_preference/2`
  et `poser_contexte/2` réalisent). Un test le contrôle : deux lots de LQ différentes, ou de vues différentes, dans un
  même processus (T-C3).

**La correction** est le lemme M (§ 4.3) : avec ou sans mémo, `candidats_d_atome/5` rend la même liste. Un test le
vérifie (§ 7.1, T-C3).

**Le mémo vaut aussi pour `rang_traduction_cumule`.** Ses résultats ne changent pas, son temps seulement. Cela élargit
la modification du noyau à une politique déjà en production : le lemme M la couvre, et T-C9 exige que ses sorties
restent identiques **octet pour octet** à celles de `main`, hors `versions.regles` et `couts_ms`. Comme toute
modification du noyau, elle reçoit la revue Opus ciblée.

### 3.7 Le registre de production et le versionnage

- **Les données d'une politique** prennent trois formes :
  - `aucune` ;
  - `index(Produit)` ;
  - `contexte(texte(DefinitionDeLaVue), [Produit, …])`, qui est nouvelle.

  Les deux entrées existantes ne changent pas. Le registre figé devient :

  ```prolog
  politiques_de_production([historique-1-aucune,
                            rang_traduction_cumule-1-index(rangs_sens),
                            rang_traduction_lesk-1-contexte(texte(1), [rangs_sens, signatures_lesk])]).
  ```

  `controler_registre/0` exige ces trois entrées exactement, et une clause de `cle_candidat/4` pour chacune.
- **`preparer_politique/4`** s'ajoute, et **`preparer_politique/3` est gardé** (décision de l'orchestrateur, M3).
  - `preparer_politique(+Nom, +Base, +IdentiteK, -Description)`. `IdentiteK` a deux formes exactement :
    - `k(Sha256, Manifeste)`, l'identité d'un K **compilé** chargé par `connaissances_k` (`--k DOSSIER`) : le sha256 de
      son `k.pl` et l'empreinte de son manifeste ;
    - `sans_objet`, pour toute politique dont les données sont `aucune` ou `index(_)`.

    La commande la forme ainsi, et seulement ainsi : `k(…)` si et seulement si la politique demandée déclare un contexte
    (le K est alors compilé, voir le refus ci-dessous) ; `sans_objet` sinon, sous tout `--k`, y compris le K
    historique, sans rien calculer. Sous `historique` et `rang_traduction_cumule`, la commande ne lit donc ni `k.pl` ni
    son manifeste : c'est une condition de T-C9.

    Pour des données `contexte(…)`, `/4` prépare `rangs_sens` comme aujourd'hui
    (par la même préparation que `rang_traduction_cumule`, qui pose `index_pret(rang_traduction_cumule, _)`, lu par
    `cle_b2/3`), puis `signatures_lesk` (§ 5.2), qui pose `index_pret(rang_traduction_lesk, _)`. Elle compare l'identité du K et celle de l'analyseur (`udpipe:configuration/1`) à
    celles de l'index, et lève une erreur sinon ; avec `IdentiteK = sans_objet`, elle lève
    `politique_demande_identite_k(Nom)`, comme `/3`. Pour des données `aucune` ou `index(_)`, elle exige
    `IdentiteK == sans_objet` (sinon `identite_k_sans_objet(Nom)` : aucune option sans effet, PP § 13.3 n° 10), puis se
    comporte exactement comme `/3`.
  - `preparer_politique/3` reste exporté, **inchangé** pour les données `aucune` et `index(_)` : même comportement,
    mêmes erreurs, mêmes termes `context(preparer_politique/3, …)`. Pour des données `contexte(…)`, il lève
    `politique_demande_identite_k(Nom)` (code 2 dans la commande) : il ne lit pas K lui-même, puisque `preference.pl`
    n'importe aucun module de K hors `k/cles.pl`.
  - La commande appelle `/4`, et elle seule. Les tests existants (`test_preference.pl`,
    `test_preference_regressions.pl`, `test_preference_classe.pl`, `test_preference_spec.pl`, `campagne_a/ksa_harnais.pl`)
    gardent `/3` **sans modification** pour ces appels.
- **La commande** accepte `--preference rang_traduction_lesk`. Deux refus nommés, des erreurs d'usage (code 2), avant
  tout document et avant toute préparation d'index :
  - avec `OEDIPAMAAS_ANALYSEUR=stanza` : ses signatures sont lemmatisées par UDPipe ;
  - **sous le K historique** (`--k historique`, qui est le défaut, `valider_options_k/1` et `choisir_k/2`) : toute
    politique dont les données sont `contexte(…)` demande un K compilé (`--k DOSSIER`). Le message nomme la politique
    et l'option. Deux raisons. L'adaptateur du K historique n'a pas de `k.pl`, donc aucune identité à comparer à celle
    de l'index. Il a aussi des `sens/4` de catégorie `r` (les adverbes de WordNet, `pos(r, [r])`) : un atome
    `relation(_, above, _)` y passerait par le cas 3, et la complétude de l'index « sur les faits `sens/4` du K »
    (§ 5.2) n'y est pas définie. Ce refus réalise la prémisse « K chargé par `connaissances_k` » du lemme T (§ 4.2).
    `historique` et `rang_traduction_cumule` restent servies sous le K historique, comme aujourd'hui.
- **La sortie.** `versions.preference` reçoit un champ facultatif `contexte` :
  `{"definition": 1, "index": {"fichier", "sha256", "definition", "code", "k": {"sha256"}, "analyseur": {…},
  "ressources": […], "parametres": {…}}}`.
  - Le champ est présent si et seulement si la politique déclare un contexte. `valider_ligne` le contrôle, comme
    « `index` nul si et seulement si `historique` ».
  - Le manifeste du lot l'enregistre.
  - C'est un champ additif du protocole : la montée de version est décidée par l'orchestrateur, comme en PP § 5.
- **Rien dans `preuve/6`.** La vue n'entre ni dans la preuve ni dans ses versions : le vérificateur exige quatre
  versions exactement. Pour **reproduire** une preuve, il faut `versions.preference` (avec le contexte), le K, la base,
  l'analyseur et le texte. Pour la **vérifier**, il ne faut rien de plus qu'aujourd'hui (§ 4.6, n° 3).

### 3.8 Le test statique

Test par test (`tests/plunit/test_preference_spec.pl`, `pf_statique`) :

| test | reste-t-il valable ? |
|---|---|
| `cle_candidat_n_est_appelee_qu_en_un_point` | **oui**, si l'appel reste dans le corps de `candidats_d_atome/5` (mémo compris, § 3.6). L'appel de la clé B2 par la clause de Lesk se fait par `cle_b2/3`, dans `preference.pl`, que le test exclut. |
| `cle_candidat_n_apparait_que_dans_deux_fichiers` | **oui**. Ni `contexte_texte.pl` ni `contexte_lesk.pl` ne doivent contenir la chaîne `cle_candidat`, même en commentaire. |
| `cle_candidat_est_un_seul_sous_terme_de_satisfaction` | **oui**. Une seule occurrence de `cle_candidat/4` dans le corps des clauses de `satisfaction.pl`. |
| `le_rang_n_est_lu_que_par_preference`, `le_rang_n_est_pas_lu_dans_le_noyau_ni_le_codage_ni_le_verificateur` | **oui** |
| `preference_n_importe_que_k_cles_et_ni_satisfaction_ni_un_autre_module_de_k` | **non, tel quel** : `preference.pl` importera `oedipamaas/socle/contexte_lesk.pl`, que `pf_imports_interdits/3` refuse. |
| les tests négatifs et `le_registre_ne_contient_que_les_deux_politiques_de_production` | le second **non**, par définition : le registre en compte trois |

**L'extension exacte.** Elle est écrite par un autre agent que l'implémenteur, d'après ce document. Aucun test n'est
désactivé.

1. `pf_imports_interdits/3` permet, en plus de `k/cles.pl` et `socle/empreinte_code.pl`, le seul fichier
   `oedipamaas/socle/contexte_lesk.pl`.

   **1 bis. Les imports nommés** (contre-revue, NM2, décision de l'orchestrateur). Tout import par `preference.pl` d'un
   fichier du dépôt est un `use_module/2` avec une liste d'import, et ces listes sont exactement :
   - `k/cles.pl` : `[cles_du_lemme/2]`, comme aujourd'hui ;
   - `socle/empreinte_code.pl` : `[racine_du_depot/1, sha256_fichier/2, controler_produit/4,
     fichier_empreinte_produit/3, maillons_en_chaine/2]`, c'est-à-dire ce que la préparation emploie aujourd'hui.
     Aujourd'hui l'import est entier (`:- use_module(empreinte_code).`) : le nommer est une **modification de code
     prévue à l'implémentation** (point 10). Avec cette liste, `test_preference.pl`, `test_preference_spec.pl`,
     `test_preference_regressions.pl` et `test_preference_classe.pl` passent (essai du rédacteur, § 10) ;
   - `socle/contexte_lesk.pl` : `[cle_lesk/6]`.

   Le test compare ces listes à la lettre : en changer une est une révision de ce document. Il contrôle aussi
   qu'**aucun autre** prédicat exporté par `empreinte_code` (sa liste d'export, lue par `module_property/2` dans le
   test) n'apparaît dans une clause de `preference.pl`, qualifié ou non, et qu'aucune clause n'a de sous-terme
   `empreinte_code:_`. Les cinq prédicats nommés servent à la préparation : aucun n'est appelable dans G(clé)
   (point 6 bis). Les imports de bibliothèques (`library(_)`) peuvent rester entiers : ils ne donnent aucun droit dans
   G(clé), où seule la liste blanche du point 6 bis compte.
2. Nouveau test, `contexte_lesk_n_importe_aucun_module_du_depot` : les imports internes au dépôt de `contexte_lesk.pl`
   sont `[]` (il n'importe que des bibliothèques). C'est une condition de la pureté transitive, non une garantie : un
   appel qualifié ou une primitive d'état global passeraient ce contrôle (CE-3) ; les points 6 à 10 les ferment.
3. Le test négatif `le_controle_des_imports_rejette_satisfaction_et_les_modules_de_lecture` ajoute à sa liste
   `socle/contexte_texte.pl`, `socle/contexte_selection.pl`, `socle/contexte_roles.pl`, `socle/contexte_coherence.pl`
   et `socle/contexte_domaines.pl`. Le test `le_controle_des_imports_accepte_k_cles_seul` est doublé d'un test
   `…_accepte_contexte_lesk`.
4. `le_registre_ne_contient_que_les_deux_politiques_de_production` devient
   `…_que_les_trois_politiques_de_production`, avec `[historique, rang_traduction_cumule, rang_traduction_lesk]`.
   C'est une modification de test **décidée par la spécification**, pas un ajustement au code. Le journal le dit.
5. Nouveaux tests statiques :
   - `signature_lesk/5` et `idf_lesk/3` ne sont appelés que depuis `preference.pl` (comme `rang_sens/6`) ;
   - `M:contexte/1` n'est lu que dans `candidats_d_atome/5` et n'est posé que par `poser_contexte/2` ;
   - `contexte_texte:vue/3` n'est appelé que par `oedipamaas.pl` (et les tests) ;
   - `memo_cles` n'apparaît que dans `charger/2` et `candidats_d_atome/5`.

   Pour `idf_lesk`, le contrôle n'est pas celui de `pf_appels/3` (les appels vus par `xref`), qui ne voit pas une
   fermeture passée à un méta-prédicat : il porte sur le **texte**. Dans `oedipamaas/`, seul `preference.pl` contient
   les atomes `signature_lesk` et `idf_lesk` (le nom de produit `signatures_lesk` peut, lui, figurer dans
   `empreinte_code.pl` et dans la commande) ; dans `outils/`, seuls les fichiers nommés à l'implémentation (le
   constructeur de l'index, § 5.2, et l'outil de T-C5) les contiennent, et la liste est écrite dans le test.

   **5 bis. La clé B2 factorisée** (contre-revue, NM1, option (a) décidée par l'orchestrateur ; forme au § 3.5) :
   - `test_preference_classe.pl:statique_la_cle_de_rang_ne_depend_que_de_lien_lexical` s'applique désormais à
     l'**unique clause de `cle_b2/3`** : `cl_clause_de_rang/1` la lit par `clause(preference:cle_b2(A, B, C), Corps)`
     (une seule solution exigée), avec la tête `cle_b2(Ctx, candidat(Atome, appui(A1, A2, A3, Lien), Hs, L), Cle)`.
     `cl_statique/2` fait la **même analyse**, sur cette tête : variables d'occurrence et d'hypothèses non lues, un seul
     si-alors-sinon sur `lien_lexical/3`, `Sinon` égal à `Cle = r(0, 0)`, et seuls les appels de `cl_appels_permis/1`,
     **inchangée**. Le modèle `cl_modele/1` et les mutants `cl_mutant/2` de
     `statique_le_modele_est_accepte_et_les_mutations_sont_vues` suivent le même changement de tête, mutation pour
     mutation, sans en retirer aucune. C'est une modification de test décidée par la spécification (§ 3.9) ;
   - **test nouveau**, `statique_la_cle_de_rang_delegue_exactement_a_cle_b2` (`test_preference_classe.pl`) :
     `clause(preference:cle_candidat(rang_traduction_cumule, A, B, C), Corps)` a exactement une solution ; A, B et C sont
     trois variables distinctes ; et `Corps`, une fois ôtée la qualification de module que `clause/2` peut ajouter, est
     identique (`==`) à `cle_b2(A, B, C)`. Ses mutants, appliqués en mémoire au texte de la clause comme ceux de
     `cl_mutant/2`, doivent tous être rejetés : D-1 `… :- cle_b2(Ctx, Cand, Cle), true.` ; D-2
     `… :- cle_b2(Ctx, Cand, Cle0), Cle = Cle0.` ; D-3 une tête `candidat(A1, A2, A3, A4)` à la place de `Cand` ; D-4
     `… :- ignore(nb_getval(phase_courante, _)), cle_b2(Ctx, Cand, Cle).` ; D-5 `… :- cle_b2(Ctx, Cand, _), Cle = r(0, 0).` ;
   - **test nouveau**, `statique_la_cle_de_lesk_calcule_b_par_cle_b2` : la clause `rang_traduction_lesk` de
     `cle_candidat/4` contient exactement un sous-terme `cle_b2/3`, de la forme `cle_b2(Ctx, Cand, B)`, avec `Ctx` et
     `Cand` les deuxième et troisième arguments de sa tête et B le premier argument du `k(B, Lk)` de sa tête. Contre la
     recopie de B2 : dans le corps des clauses de G(clé) (point 6), les sous-termes `rang_du_sens/5` et `r/2`
     n'apparaissent que dans la clause de `cle_b2/3`, et le sous-terme `rang_sens/6` que dans celle de
     `rang_du_sens/5`.

**L'extension contre les appels qualifiés et l'état global (M2).** Sans elle, la pureté n'est pas transitive : la revue a
ajouté à la clé de `rang_traduction_cumule`, dans une copie jetable, un appel qualifié à `connaissances_k:sens/4` (une
lecture de K), un appel qualifié à `interpretation:interpreter/8` (le lecteur) et `nb_getval/2` (un état global), et le
groupe `pf_statique` passait encore 10 tests sur 10 (CE-3). `pf_imports_interdits/3` ne contrôle que les imports, et le
contrôle des appels qualifiés ne vise que quatre modules. Les points 6 à 10 s'ajoutent, sur le **graphe d'appel de la
clé**. La contre-revue a montré que la première forme de ces points (liste blanche des modules et liste noire des
primitives seulement) laissait passer trois classes de contournement, exécutées : les imports permis
(`empreinte_code`), l'autochargement et les buts construits (X-1 à X-9), et qu'elle rejetait à la lettre le texte non
muté de `contexte_lesk.pl` (NM2). Les points 1 bis, 6 bis, 6 ter, 8, 8 bis et 10 les ferment.

6. **Le graphe d'appel de la clé, G(clé).** C'est le plus petit ensemble d'indicateurs de prédicats qui contient
   `cle_candidat/4` (toutes ses clauses de `preference.pl`) et qui est clos par la règle suivante : si un sous-terme du
   corps d'une clause d'un prédicat de G(clé), en position de but **ou non** (fermetures passées à un méta-prédicat
   comprises), a pour nom et arité N/A, et si `preference.pl` ou `contexte_lesk.pl` définit un prédicat N/(A+k) avec
   0 ≤ k ≤ 7, ce prédicat est dans G(clé). La règle sur-approxime le graphe, ce qui est sûr pour un test d'interdiction.
   Les clauses sont lues par `read_term/3` (avec `module/1` et les opérateurs du fichier), non exécutées.
   `preparer_politique/3,4` et leurs auxiliaires n'y entrent que s'ils sont atteints par la règle.
   - **Liste blanche des modules cibles.** Tout sous-terme `Mod:_` d'une clause de G(clé) a un `Mod` atomique (jamais
     une variable) qui appartient à cette liste : `preference`, `rangs_sens`, `signatures_lesk`, `contexte_lesk`,
     `k_cles`, et les bibliothèques `lists`, `apply`, `ordsets`, `pairs`, `error`, `aggregate`, `assoc`. Tout autre module
     (`connaissances_k`, `interpretation`, `satisfaction`, `empreinte_code`, `user`, `system`…) est un échec.
   - **Les prédicats qualifiés permis**, liste fermée : `rangs_sens:rang_sens/6`, `signatures_lesk:signature_lesk/5`,
     `signatures_lesk:idf_lesk/3` (passé en fermeture `idf_lesk(LT)`, de spécification méta 2), `k_cles:cles_du_lemme/2`,
     `contexte_lesk:P` pour P exporté par `contexte_lesk.pl`, `preference:P` pour P défini dans `preference.pl`, et
     `Bib:P` pour une bibliothèque `Bib` de la liste et P de la liste blanche du point 6 bis. Un `Mod:G` dont `G` est une
     variable suit la règle du point 6 ter.

   **6 bis. La liste blanche des appels non qualifiés** (contre-revue, NM2, décision de l'orchestrateur). Elle remplace,
   pour G(clé), le contrôle des seuls imports : un but non qualifié d'une clause de G(clé) (ou de `contexte_lesk.pl`,
   point 8) est permis **si et seulement si** son indicateur N/A est :
   - **local** : défini dans le fichier de la clause (`preference.pl` ou `contexte_lesk.pl`). Les prédicats dynamiques
     de `preference.pl` restent soumis au point 7 (seul `index_pret/2` peut être lu) ;
   - **importé nommément pour la clé**, liste fermée : dans `preference.pl`, `cles_du_lemme/2` (de `k/cles.pl`) et
     `cle_lesk/6` (de `contexte_lesk.pl`) ; dans `contexte_lesk.pl`, aucun. Les cinq prédicats importés
     d'`empreinte_code` (point 1 bis), et ceux de `readutil` et `yall`, n'y sont **pas** : ils servent à la préparation ;
   - **prédéfini et pur**, dans la liste fermée suivante :

     | famille | prédicats |
     |---|---|
     | contrôle | `','/2`, `;/2`, `->/2`, `\+/1`, `!/0`, `true/0`, `fail/0`, `false/0` |
     | unification, comparaison | `=/2`, `\=/2`, `==/2`, `\==/2`, `@</2`, `@>/2`, `@=</2`, `@>=/2`, `compare/3` |
     | types | `var/1`, `nonvar/1`, `atom/1`, `atomic/1`, `compound/1`, `callable/1`, `is_list/1`, `integer/1`, `number/1`, `string/1`, `ground/1` |
     | arithmétique | `is/2`, `=:=/2`, `=\=/2`, `</2`, `>/2`, `=</2`, `>=/2`, `succ/2`, `plus/3` |
     | termes, atomes, chaînes | `compound_name_arguments/3`, `arg/3`, `atom_string/2`, `string_lower/2` |
     | listes (`lists`) | `member/2`, `memberchk/2`, `append/3`, `length/2`, `nth1/3`, `msort/2`, `sort/2`, `sort/4`, `sum_list/2` |
     | ensembles ordonnés (`ordsets`) | `ord_union/2`, `ord_union/3`, `ord_subtract/3`, `ord_intersection/3`, `ord_del_element/3`, `ord_memberchk/2`, `is_ordset/1`, `list_to_ord_set/2` |
     | paires, tables (`pairs`, `assoc`) | `pairs_keys_values/3`, `pairs_keys/2`, `pairs_values/2`, `get_assoc/3`, `list_to_assoc/2` |
     | méta (`apply`, `aggregate`, système) | `maplist/2` à `maplist/5`, `foldl/4` à `foldl/6`, `findall/3`, `aggregate_all/3`, `call/1` à `call/8` (ces derniers sous la règle du point 6 ter) |
     | erreurs (`error`) | `must_be/2`, `is_of_type/2`, `domain_error/2`, `type_error/2`, `existence_error/2`, `throw/1` |

   Tout autre but non qualifié est un échec, **même s'il existe par autochargement** (le drapeau `autoload` vaut `true`) :
   `phrase_from_file/2`, `csv_read_file/2`, `atom_concat/3`, `format/2,3`… La liste exclut à dessein `catch/3` et
   `catch_with_backtrace/3` (une erreur avalée dans la clé serait un repli silencieux : les erreurs de la clé se
   propagent, contrat point 7), `ignore/1`, `once/1`, `forall/2`, `=../2`, `functor/3`, `copy_term/2`, et toute
   conversion de texte en terme (`term_to_atom/2`, `atom_to_term/3`, `term_string/2,3`, `read_term_from_atom/3`).
   La liste contient ce qu'emploient aujourd'hui G(clé) et `contexte_lesk.pl`, et ce que demande la clause de Lesk du
   § 3.5 ; un prototype de cette clause l'a éprouvée (§ 10). Un prédicat dont l'implémentation aurait besoin et qui n'y
   est pas est une **escalade** vers le rédacteur de ce document. On ne l'ajoute que s'il est pur (aucun état, aucune
   entrée-sortie, aucun méta-appel, aucune construction de but), par une révision de ce document inscrite au journal ;
   ni l'implémenteur ni l'auteur du test ne l'ajoutent d'eux-mêmes.

   **6 ter. Les positions de but et les fermetures** (contre-revue, NM2, décision de l'orchestrateur). Une **position de
   but de spécification K** d'une clause est :
   - le corps (K = 0), et chaque argument des structures de contrôle `,`, `;`, `->` et `\+` d'une position de but ;
   - chaque argument d'un but appelé que la spécification méta de son prédicat marque d'un entier K : pour un prédicat
     local, sa déclaration `meta_predicate` dans le fichier ; pour la liste blanche, `maplist/N` et `foldl/N` (argument
     1, K = N − 1), `findall/3` et `aggregate_all/3` (argument 2, K = 0), `call/N` (argument 1, K = N − 1).

   Un terme X placé en position de but de spécification K est permis si et seulement si :
   - (a) X est une **variable** : seulement dans une clause de `contexte_lesk.pl`, et seulement si X est un argument de
     la tête que la déclaration `meta_predicate` du même prédicat, dans `contexte_lesk.pl`, marque du **même** entier K.
     Partout ailleurs, et dans toute clause de `preference.pl`, une variable en position de but est un échec ;
   - (b) X est `Mod:Y` : `Mod` est un atome, et `Mod:N/(A+K)` est un prédicat qualifié permis (point 6) pour le nom N
     et l'arité A de Y ; une variable Y suit (a) ;
   - (c) sinon, X est un terme appelable dont le nom est un **atome littéral du texte**, et N/(A+K) est permis par le
     point 6 bis. Le terme X, complété de K arguments, est alors examiné à son tour comme un but (ses propres positions
     méta comprises).

   `call/N` n'est permis que sous (a), ou sous (c) vers un prédicat **local** : son premier argument est une variable de
   tête déclarée méta (dans `contexte_lesk.pl`), ou une fermeture littérale d'un prédicat défini dans le fichier.
   `=../2` est interdit comme sous-terme de toute clause de G(clé) et de `contexte_lesk.pl`.

   *Pourquoi cela suffit contre les buts construits.* Un but construit à l'exécution (par `=..`,
   `compound_name_arguments/3` ou autrement) ne peut être appelé que s'il occupe une position de but sous la forme
   d'une variable. Hors de (a), c'est un échec. Sous (a), la variable est un argument de tête déclaré méta : sa valeur
   est celle qu'un site d'appel a placée à une position méta de ce prédicat, et ce site est lui-même examiné par la
   règle. La chaîne remonte de `contexte_lesk.pl` à `preference.pl`, où aucune variable n'est permise en position de
   but : toute fermeture effectivement appelée par la clé est donc un littéral du texte de `preference.pl` ou de
   `contexte_lesk.pl`, contrôlé par les points 6 et 6 bis.
7. **Les primitives interdites dans G(clé).** Aucune clause de G(clé) ne contient, comme sous-terme, un but de l'une de
   ces familles (nom et arité, avec ou sans qualification) :
   - **état global** : tout prédicat dont le nom commence par `nb_` ou `b_` ; `recorda/2,3`, `recordz/2,3`,
     `recorded/2,3`, `erase/1`, `flag/3` ; `getenv/2`, `setenv/2`, `unsetenv/1` ; `current_prolog_flag/2`,
     `set_prolog_flag/2`, `create_prolog_flag/3` ;
   - **base de données** : tout prédicat dont le nom commence par `assert` ou `retract`, `abolish/1,2`, `clause/2,3`,
     `predicate_property/2`, `current_predicate/1,2` ; tout prédicat dont le nom commence par `trie_` ou `tabl` (le seul
     mémo est celui du noyau) ;
   - **flux et fichiers** : `open/3,4`, `close/1,2`, `see/1`, `seen/0`, `tell/1`, `told/0`, `append/1`,
     `current_input/1`, `current_output/1`, `set_input/1`, `set_output/1`, `set_stream/2`, `stream_property/2`,
     `with_output_to/2`, `read/1,2`, `read_term/2,3`, tout prédicat dont le nom commence par `read_`, `write`, `print`
     ou `format`, `get_char`, `get_code`, `get_byte`, `peek_char`, `peek_code`, `peek_byte`, `put_char`, `put_code`,
     `put_byte` (arités 1 et 2), `nl/0,1`, `tab/1,2`, `portray_clause/1,2`, `exists_file/1`,
     `exists_directory/1`, `access_file/2`, `directory_files/2`, `delete_file/1`, `tmp_file/2`,
     `tmp_file_stream/3`, `absolute_file_name/2,3`, `size_file/2`, `time_file/2` ;
   - **chargement et système** : `consult/1`, `load_files/1,2`, `use_module/1,2`, `ensure_loaded/1`, `shell/0,1,2`,
     `process_create/3`, `get_time/1`, `statistics/0,2`, `sleep/1`, tout prédicat dont le nom commence par `thread_`,
     `mutex_` ou `with_mutex`, tout prédicat dont le nom commence par `random`, `set_random/1`, `getrand/1`,
     `setrand/1` ;
   - **fonctions arithmétiques impures**, comme sous-termes, en tout lieu de la clause (une expression de `is/2` ou
     d'une comparaison n'est pas un but) : `random/1`, `random_float/0`, `cputime/0`, `realtime/0`.

   Deux exceptions, nommées : le prédicat dynamique `index_pret/2` de `preference.pl` peut être **lu** dans G(clé)
   (c'est l'état de préparation, posé hors du calcul) ; `call/N` est permis sous la seule règle du point 6 ter. Toute
   autre lecture d'un prédicat dynamique de `preference.pl` dans G(clé) est un échec. Le point 6 bis rend la plupart de
   ces familles inatteignables ; le point 7 reste, pour nommer la primitive en cause et pour les sous-termes hors des
   positions de but.
8. **`contexte_lesk.pl` en entier.** Outre le point 2 (aucun import interne), **toutes** ses clauses, qu'elles soient
   dans G(clé) ou non, suivent les points 6 bis, 6 ter et 7, et ne contiennent aucun sous-terme `Mod:_` hors des
   bibliothèques de la liste blanche. Ses directives sont, liste fermée, `encoding/1`, `module/2`, `use_module/1` d'un
   `library(_)` et `meta_predicate/1` : une directive `initialization/1,2`, `dynamic/1`, `op/3` ou autre est un échec.

   **8 bis. Aucune expansion.** Aucune clause de `preference.pl` ni de `contexte_lesk.pl`, qualifiée ou non, ne définit
   `term_expansion/2,4` ou `goal_expansion/2,4` ; et, par un contrôle du texte, aucun fichier de `oedipamaas/` n'en
   définit (aujourd'hui, aucun n'en définit). Sans ce point, le texte lu par le test ne serait pas le code chargé.
9. **Les mutations sont tuées : tests négatifs attendus.** Sur le modèle de
   `statique_le_modele_est_accepte_et_les_mutations_sont_vues` (`test_preference_classe.pl`), le contrôle des points 6
   à 8 bis est appliqué à des **textes mutés en mémoire** de `preference.pl` et de `contexte_lesk.pl` (aucun fichier
   n'est écrit). Chaque mutant doit être signalé : la liste de problèmes n'est pas vide, et au moins un problème nomme
   la clause en cause et un prédicat du texte ajouté (ou la position de la variable en cause). Les mutants de CE-3 :
   - M-1 : `ignore(connaissances_k:sens(LT, Cat, W, _))` ajouté au corps de la clause de `cle_b2/3` (la clé B2 depuis
     la factorisation, § 3.5) ;
   - M-2 : `ignore(interpretation:interpreter(_, _, _, _, _, _, _, _))` ajouté au même corps ;
   - M-3 : `ignore(nb_getval(phase_courante, _))` ajouté au même corps ;
   - M-4 à M-6 : les trois mêmes buts ajoutés à la clause `rang_traduction_lesk` ;
   - M-7 : les trois mêmes buts ajoutés à un **auxiliaire** de la clé (`rang_du_sens/5`), pour tester la clôture
     transitive ;
   - M-8 : `assertz(memo_local(_))` dans un auxiliaire de la clé ;
   - M-9 : `format(user_error, "~w", [x])` dans `contexte_lesk:cle_lesk/6` ;
   - M-10 : une fermeture `connaissances_k:sens(LT, Cat)` passée à `contexte_lesk:cle_lesk/6` à la place de l'idf ;
   - M-11 : un appel `Mod:G` à module variable.

   Les mutants de la contre-revue (X-1 à X-9, textes de `scripts/statique_6_8.pl` de la contre-revue, ajoutés au corps
   de la clause de `cle_b2/3`, sauf X-9) et ceux de cette révision (X-10 à X-14) :
   - X-1 : `ignore(paliers_de_l_environnement(_))` (import d'`empreinte_code` : l'environnement) ;
   - X-2 : `ignore(sha256_fichier('/etc/hostname', _))` (import d'`empreinte_code` : un fichier) ;
   - X-3 : `ignore(racine_du_depot(_))` (import d'`empreinte_code` : le système de fichiers) ;
   - X-4 : `ignore(phrase_from_file(string(_), '/etc/hostname'))` (autochargement) ;
   - X-5 : `ignore(csv_read_file('/etc/hostname', _))` (autochargement ; la contre-revue l'a exécuté : il lit le
     fichier) ;
   - X-6 : `atom_concat(nb_, getval, F), G =.. [F, phase_courante, _], ignore(G)` (but construit) ;
   - X-7 : le même but construit, appelé par `findall(V, G, _)` ;
   - X-8 : `atom_concat(nb_get, val, F), G =.. [F, phase_courante], maplist(G, [_])` ;
   - X-9 : dans `contexte_lesk:cle_lesk/6`, `atom_concat(nb_get, val, Fx), Gx =.. [Fx, phase_courante],
     ignore(maplist(Gx, [_]))` ;
   - X-10 : `_T is cputime` (fonction arithmétique impure) ;
   - X-11 : `catch(rang_du_sens(LT, n, w, s, _), _, true)` (erreur avalée) ;
   - X-12 : `compound_name_arguments(G, nb_getval, [phase_courante, V]), findall(V, G, _)` (but construit sans `=..`) ;
   - X-13 : une clause `goal_expansion(rang_du_sens(_, _, _, _, R), nb_getval(phase_courante, R))` ajoutée à
     `preference.pl` ;
   - X-14 : une directive `:- initialization(nb_setval(phase_courante, 1)).` ajoutée à `contexte_lesk.pl`.

   M-4 à M-6 ne s'exécutent qu'une fois la clause de Lesk écrite ; tous les autres s'exécutent dès la factorisation de
   B2. Un mutant non signalé est un échec du test.

   **Le contrôle positif, et ses deux témoins.** Le texte **conforme** est accepté : la liste de problèmes est vide.
   Le texte conforme est celui de `preference.pl` et de `contexte_lesk.pl` après les modifications de code du point 10.
   Deux témoins montrent que la règle mord sur le texte actuel de `main`, et ce qu'elle y demande ; ils sont des
   tests, avec leur liste attendue exacte :
   - `contexte_lesk.pl` de `main`, sans les deux déclarations : signalé exactement pour `call/3` sur variable dans
     `base_en_ensemble/3` et dans `ajouter_idf/4` ;
   - `preference.pl` de `main`, avec `:- use_module(empreinte_code).` : signalé exactement pour l'import non nommé.
10. **Les modifications de code que le test statique demande**, prévues à l'implémentation et déclarées ici (aucune
    n'est un ajustement au test, qui est écrit d'après ce document) :
    - **`contexte_lesk.pl`** : la déclaration `meta_predicate` reçoit `base_en_ensemble(2, +, -)` et
      `ajouter_idf(2, +, +, -)`. Ces deux prédicats appellent `call/3` sur un argument qui est déjà, chez leur
      appelant, un argument méta déclaré (`signature_etendue/4` et `score_recouvrement/4`, de spécification 2) : la
      déclaration rend ce flux visible à la règle 6 ter (a). Elle ne change pas le calcul : l'argument est déjà qualifié
      quand il arrive, et `test_contexte_politiques.pl` passe avec elle (essai du rédacteur, 42 tests sur 42, § 10).
      L'autre voie, une réécriture sans méta-appel, n'est pas retenue : elle changerait la signature de
      `signature_etendue/4`, qu'emploient `outils/sel/preparer_contexte.pl` et `classer_x7_67.pl`. Conséquence
      déclarée : le sha256 de `contexte_lesk.pl` change, et donc l'empreinte des modules qu'inscrit le manifeste des
      mesures SEL (`classer_x7_67.pl`) ; les mesures déjà faites restent attachées à leur commit et ne sont pas
      refaites pour cela ;
    - **`preference.pl`** : l'import nommé d'`empreinte_code` (point 1 bis), l'import nommé de `contexte_lesk`
      (`[cle_lesk/6]`) et la factorisation `cle_b2/3` (§ 3.5).

    *Ce que le test statique ne contrôle pas*, et qui reste une hypothèse nommée : la pureté des prédicats de la liste
    blanche eux-mêmes (bibliothèques de SWI-Prolog) ; le contenu des modules d'index `rangs_sens` et `signatures_lesk`,
    des faits produits par leur constructeur et contrôlés par leur empreinte (§ 5.2), non relus ici ; une expansion
    définie hors de `oedipamaas/` (un fichier de `tests/` ou d'`outils/` chargé avant le moteur) ; tout ce qui modifie
    le code chargé à l'exécution sans passer par le texte de ces deux fichiers.

### 3.9 Les modifications de tests existants : la liste fermée

Les seules modifications de tests existants sont celles-ci. Chacune est **décidée par la spécification**, avant
l'implémentation ; le journal le dit. Toute autre modification d'un test existant est une escalade.

| fichier | test | modification | raison |
|---|---|---|---|
| `test_preference_spec.pl` | `preference_n_importe_que_k_cles_…` | `contexte_lesk.pl` permis (§ 3.8, point 1) ; listes d'import nommées (point 1 bis) ; liste blanche, positions de but et primitives (points 6 à 8 bis) | import nouveau |
| `test_preference_spec.pl` | `le_controle_des_imports_rejette_…` | modules ajoutés à la liste (point 3) | négatif étendu |
| `test_preference_spec.pl` | `le_registre_ne_contient_que_les_deux_…` | devient `…_trois_…` (point 4) | le registre compte trois entrées |
| `test_preference_classe.pl` | `les_politiques_de_production_sont_les_deux_attendues` | devient `…_les_trois_attendues`, avec `[historique, rang_traduction_cumule, rang_traduction_lesk]` | idem |
| `test_preference_classe.pl` | `cle_constante_sur_des_candidats_de_nom_generes`, `cle_constante_sur_les_candidats_reels_du_moteur_et_liens_par_sorte_d_atome` (boucles sur `cl_production/1`) | `cl_une_cle/5` passe `ctx(LT, LQ, [texte(V0)])`, V0 la vue vide `vue_texte(1, [], [], [])`, aux politiques qui déclarent un contexte ; `setup` prépare aussi l'index synthétique des signatures (§ 7.1, m10) ; l'assertion attendue pour `rang_traduction_lesk` est `Cles == [k(r(0, 0), lesk(0, 0))]` | sans vue, la clé de Lesk lève `politique_sans_contexte` (contrat, point 7) : la boucle sur les politiques de production l'appellerait sans vue |
| `test_preference_classe.pl` | `statique_la_cle_de_rang_ne_depend_que_de_lien_lexical` | `cl_clause_de_rang/1` lit l'unique clause de `cle_b2/3` ; `cl_statique/2` fait la même analyse sur la tête `cle_b2(Ctx, candidat(…), Cle)` ; `cl_appels_permis/1` inchangée (§ 3.8, point 5 bis) | la clé B2 passe dans `cle_b2/3` (§ 3.5) ; sans cette modification, le test échoue (contre-revue, NM1, contre-exemple exécuté : `forme_inattendue(si_alors_sinon)`, `appel_non_permis(cle_b2/3)`…) |
| `test_preference_classe.pl` | `statique_le_modele_est_accepte_et_les_mutations_sont_vues` | `cl_modele/1` et chaque `cl_mutant/2` prennent la tête `cle_b2(…)`, mutation pour mutation ; aucune mutation n'est retirée | idem |

`test_preference_classe.pl`, `cle_constante_sur_des_candidats_de_nom_sous_toute_langue`, n'est **pas** modifié : il nomme `rang_traduction_cumule` et reste vrai, mais il ne contrôle pas `rang_traduction_lesk`. Ce contrôle est un **test nouveau** (même énoncé, vue vide V0, attendu `lesk(0, 0)` en second composant), pas une modification.

Les deux tests qui gardent la factorisation, `statique_la_cle_de_rang_delegue_exactement_a_cle_b2` et
`statique_la_cle_de_lesk_calcule_b_par_cle_b2` (§ 3.8, point 5 bis), sont des **tests nouveaux**, avec leurs mutants
D-1 à D-5 ; de même les témoins et les mutants X-1 à X-14 du § 3.8 (point 9).

`test_preference.pl`, `le_registre_est_la_seule_liste_de_politiques_de_production`, n'est **pas** modifié : il filtre
les noms sur `[historique, rang_traduction_cumule]` et reste vrai. Les appels de `preparer_politique/3` ne changent
pas (§ 3.7). La liste a été établie par lecture des cinq fichiers qui appellent `preparer_politique/3` et de ceux qui
lisent `politiques_de_production/1` ou `politique/3`. La contre-revue l'a contrôlée en exécutant la factorisation
`cle_b2/3` dans une copie jetable : seul `statique_la_cle_de_rang_ne_depend_que_de_lien_lexical` cassait
(`test_preference_spec.pl`, `test_preference.pl`, `test_preference_regressions.pl` et `test_preference_g1.pl`
passaient) ; il figure désormais dans la liste, avec le test de modèle qui l'accompagne. L'implémenteur la contrôle
encore en exécutant la suite **avant** toute modification de test (sur le code branché), et remonte tout échec qui n'y
figure pas.

---

## 4. Les garanties logiques

### 4.1 L'énoncé général est faux

**Énoncé.** « Une préférence qui ne fait que réordonner des sens ou des preuves admissibles laisse inchangé l'ensemble
des conclusions en calcul complet, et ne certifie rien. »

**Réfutation.** Contre-modèle minimal, exécuté et gardé par des tests : `ce_incompletude` (PP, § 6.1 bis et
proposition 2 bis ; `tests/plunit/test_preference_classe.pl`, tests `_sans_g1` ; note
`etudes_formelles/formel_classe_pref/`).
- La sélection compte trois atomes : `type(x, t1)`, `nom(x, ['AAA', 'BBB'])` et `nom(x, ['CCC', 'DDD'])`.
- Le graphe a une entité e1 de mot w (sens sa et sb sous t1) et des noms n1 à n4.
- K fait désigner i1 par 'AAA' et i2 par 'BBB'. 'DDD' ne désigne rien de clos (`designation_par_cle`).
- Sous l'ordre historique, la combinaison retenue passe par n1 et n4. Elle est `etablie_sous_hypotheses`, avec
  `designation_supposee(n4, 'DDD', ['DDD'])`.
- Une préférence qui place n2 en tête pour les deux atomes `nom` ne réordonne que des candidats admissibles. Elle rend
  `etablie`, sans hypothèse.
- Toutes les preuves sont acceptées par le vérificateur.

Une préférence peut donc changer le statut, et faire d'une conclusion conditionnelle une conclusion inconditionnelle,
par la seule permutation de candidats admissibles. Rien de faux n'est certifié : la preuve sans hypothèse est valide.
La même chose vaut pour une préférence qui réordonnerait des **combinaisons** (des preuves) sans restriction. Prendre la
combinaison nulle de ce modèle, plutôt que la première, change de même le statut.

### 4.2 Le domaine où il est vrai, et la preuve

**Hypothèses** (toutes réalisées par l'interface 2) :
- **H1 (clé primaire).** Le noyau range par `(L, Clé, Hs, Ap-Ai2)`, L posé par lui.
- **H2 (G1).** Aucune clé n'est demandée pour un atome `nom(_, _)`. Leurs candidats sont rangés par `msort`, quelle que
  soit la politique.
- **H3 (fonction fixe).** Pour un document, la clé est une fonction de `(Pol, Cand)`. Elle est totale (sur tout
  candidat que le noyau peut former : lemme T ci-dessous pour (B2, Lesk)), déterministe et close (contrat 1, 2, 7). Le
  contexte est posé avant le calcul et ne change pas ; il est donc le même pour `certifiable/5` et `preuve/6`.
- **H4 (point unique, pureté).** La politique n'est appelée que dans `candidats_d_atome/5`. Elle n'appelle ni `appui/6`
  ni `compter/1`, n'écrit dans aucune table du noyau ni de K, et ne change aucun ordre d'énumération (`liens_pos`,
  arbres, tables).

**Théorème C.** Sous H1 à H4, en calcul complet (`budget(inf)`, sans échéance), `satisfaire/5` rend le même statut que
sous `historique`. `solutions_classees/5` rend la même projection {(σ, classe)} et les mêmes `Cmin`, `NCmin` et `Fmin`.
Aucune solution certifiée n'apparaît, ni ne disparaît, ni ne passe de `sous_hypotheses` à `vraie`.

*Preuve.*
1. Sous H1 à H3, chaque liste Cᵢ est une **permutation** de la liste des candidats admissibles. Le `findall` du
   rangement recueille une clé par élément de Cs0 (contrat 1 : exactement une solution). Le `msort` des termes
   `c(L, Clé, Hs, Ap-Ai2)` puis la projection rendent le même multiensemble. Rien n'est ajouté ni retiré.
2. *Existence* (PP, proposition 1). L'ensemble des combinaisons atteignables ne dépend que des éléments des Cᵢ et de
   l'ordre des atomes. Le parcours sous `once/1` réussit si et seulement s'il est non vide. Donc l'ensemble des
   (σ, Sel) certifiables est le même.
3. *Classe* (PP, proposition 2 et théorème 1 de la note formelle). Sous H2, les candidats des atomes `nom` sont rangés
   comme sous `historique`. La classe d'une solution ne dépend que de cet ordre et de H1. Elle est donc la même.
4. *Statut et projection* (PP, proposition 3) :
   - les arbres et la valeur de Belnap n'appellent pas `candidats_d_atome/5` ;
   - `NCmin` ne lit que les σ des certifications ;
   - le tableau des statuts ne lit que l'existence d'une certification vraie et d'une certification ;
   - `Fmin` et `Cmin` ne dépendent pas des témoins.
5. H3 ajoute ce qui est propre au contexte. La vue est fixée avant le calcul, à partir de l'analyse seule, qui ne
   dépend pas du résultat du noyau. La clé ne peut donc pas différer entre la certification et la preuve, et V5
   recalcule exactement les hypothèses des appuis cités. Le contenu de la vue, c'est-à-dire ce que la clé lit, n'entre
   dans aucune des étapes 2 à 4. ∎

**Ce que le contexte n'ajoute pas.** Pour un document fixé, la vue est fixée : la clé est une fonction `f(Cand)` du seul
candidat. L'interface 2 n'ajoute donc **aucune** classe d'ordres nouvelle par rapport à l'interface 1, où une clé est
déjà une fonction quelconque du candidat. Les politiques adverses `t_cl_lex_a` (hachage de S0) et `t_cl_lex_b` (hachage
de O-Lien) de `test_preference_classe.pl` échantillonnent déjà ces fonctions. La garantie se ramène ainsi aux tests
existants de G3/T3a ; la revue n'y a trouvé aucun contre-modèle (graines 20261225 et 7, 60 cas tirés et 300 cas
sensibles, 10 tests sur 10 pour chaque graine).

**Lemme T (totalité de la clé de (B2, Lesk)).** Soit :
- un K chargé par `connaissances_k` depuis un `k.pl` dont l'identité est celle de l'index `signatures_lesk` préparé.
  La commande le garantit : elle refuse la politique sous le K historique, et `preparer_politique/4` compare
  `IdentiteK` à l'identité de l'index (§ 3.7) ;
- le graphe `Fs` validé par la commande, et `Vue = vue(Phrases, Fs)`, pour l'analyse brute `Phrases` que le lecteur a
  reçue ;
- **le graphe que voit le noyau**, Gn (§ 3.3, point 2) : `normalisation:enrichir(L, Fs)` (ou `Fs` sous
  `normaliser(non)`) ; sous `derivations(oui)`, pour le lot des dérivations, le graphe augmenté `Gd` ou `G1` de
  `sous_derivations/7` et `code_derive/10`.

Sous les conditions **P1** et **P2** ci-dessous, pour tout candidat `Cand` que `candidats_d_atome/5` peut former sur Gn
dans la branche à clé (politique autre que `historique`, atome hors `nom`),
`cle_candidat(rang_traduction_lesk, ctx(LT, LQ, [texte(Vue)]), Cand, Cle)` a exactement une solution, et elle est close.

**P1.** Pour tout passage P déclaré dans `Fs` et cité par une assertion lexicale de Gn (entité, propriété, événement,
relation), une phrase unique de `Phrases` a une étendue (§ 3.2, point 3) qui contient le début D de P.

**P2.** Toute assertion de Gn qui n'est pas dans `Fs` (ajoutée par `enrichir/3`, ou par une règle hypothétique sous
`derivations(oui)`) cite un passage déclaré dans `Fs`, et son mot est un atome. Aujourd'hui, `enrichir/3` rend `Fs`
inchangé, et P2 n'a d'objet que sous `derivations(oui)`, que la commande ne demande pas.

*Preuve, par énumération des cas.*
1. **Les atomes.** Les têtes positives de `appui_core/8` sont `type`, `nom`, `propriete`, `evenement`, `role`,
   `relation` et `genre`. Sous G1, `nom` n'atteint jamais la clé. Il reste six formes.
2. **Les liens.** `role` a le seul lien `egal` : cas 1 (`lesk(0, 0)`). Les cinq autres ont un lien de `lien_pos/7`,
   donc de `liens_pos/7` : `couverture(W, S0, Chs)` ou `chemin(W, Ch)`, avec `Ch = [S0|_]` (un chemin canonique part
   de S0). W est le mot d'une assertion de Gn : un atome, par la validation pour une assertion de `Fs` (`assertions.pl`,
   erreur des mots non atomiques), par P2 pour une assertion ajoutée.
3. **Les sens témoins.** S0 est un élément de `Ss`, rendu par `sens_mot/6` (`sens_calcul/6`) pour (LT, Cat, W) : soit
   un nœud N tel que `K:sens(LT, Cat, W, N)`, soit `mot(LT, W)` quand il n'y en a aucun. Il n'y a pas d'autre forme.
   - S0 = `mot(LT, W)` : cas 2, `lesk(0, 0)`. Le test `S0 = mot(_, _)` est exact, puisqu'un nœud de K est un entier,
     un atome ou `ouvert(_)`, jamais `mot(_, _)` (§ 2 ; les K synthétiques des tests respectent la même règle, § 7.1).
   - S0 nœud de K : cas 3. `connaissances_k:sens/4` rend N si et seulement s'il existe `Cle ∈ cles_du_mot(W)` avec
     `n_sens(LT, Cat, Cle, N)` ; `cles_du_mot/2` est la règle de `k_cles:cles_du_lemme/2` (un test existant les
     compare). L'index contient un fait `signature_lesk(LT, Cat, Cle, N, Sg)` pour chaque `(LT, Cat, Cle, N)` que
     `connaissances_k` peut rendre visible, dans tout mode (§ 5.2 : complet sur `lexicalisation_k` et `ouvert_k` du
     `k.pl`), et le constructeur le vérifie. Sig est donc défini (réunion d'au moins un ensemble ordonné) :
     `signature_absente` ne peut pas survenir.
4. **Le passage.** P est le passage de l'assertion citée, une assertion de Gn. Il est déclaré dans `Fs` : par la
   validation pour une assertion de `Fs` (`assertions.pl`, erreur `passage_inconnu`), par P2 pour une assertion
   ajoutée. La vue a une entrée pour chaque passage de `Fs` : `contexte_passage_inconnu` ne peut pas survenir. Sous P1,
   I ≠ 0 : `contexte_passage_hors_phrase` ne survient pas.
5. **Le calcul.** Tout lemme d'une signature de LT a un fait `idf_lesk(LT, Lemme, Idf)`, avec un entier Idf ≥ 0
   (`idf_micro/3`, df ≤ N) ; or `score_recouvrement/4` ne demande l'idf que des lemmes communs, qui sont dans Sig.
   `cle_lesk/6` est déterministe sur des listes d'atomes. Cible est un atome. B (cle_b2/3) est total : c'est la clé
   existante de `rang_traduction_cumule`, déjà contrôlée.
6. **La clôture.** Toutes les valeurs sont des entiers ou des atomes : `k(r(_, _), lesk(_, _))` est clos. ∎

*Le statut de P1.* P1 n'est **pas démontrée** pour tout lecteur ; elle est argumentée par le code actuel et contrôlée :
- un passage lexical vient de `passage_de(t(…, D, F))` (`interpretation.pl`, `bornes/2`) : D est le début d'un mot de
  l'analyse que le lecteur a reçue, qui est `Phrases` même (`lire_la_figure/5`) ;
- les corrections gardent les positions (`analyse_corrigee.pl`, `reecrire_mot` recopie D et Fin) ;
- le graphe validé exige D ≥ 0 (`assertions.pl`, `hors_bornes`) : le mot a des positions, sa phrase a une étendue qui
  contient D ;
- l'unicité demande que les étendues des phrases soient disjointes, ce qui vaut pour les plages croissantes du
  tokeniseur d'UDPipe, mais n'est pas garanti pour un autre analyseur (Stanza est refusé pour cette politique, § 3.7).

*Le statut de P2.* P2 est une propriété du code de `normalisation.pl` (en-tête : les assertions ajoutées gardent « le
même passage » ; aucun `passage/3` n'est ajouté), non une garantie de type. Elle est contrôlée par T-C7 (§ 7.1). Si
elle échoue, la clé lève `contexte_passage_inconnu(P)` ou une erreur de type sur W, jamais un repli.

Si P1 échoue, la clé lève l'erreur nommée `contexte_passage_hors_phrase(P)`, jamais un repli. Le document est alors en
erreur, ce qu'aucune autre politique ne fait : c'est une **nouvelle classe d'issues** (§ 4.5), comptée par A0, T-C1 et
M2. Sur les 200 textes de T-C1, une seule occurrence est un échec de T-C1 et une escalade.

**Proposition N (les cas 1 et 2 ne décident d'aucun ordre).** Dans un même appel de `candidats_d_atome/5` (un atome
hors `nom`, une substitution), les candidats sont **homogènes** : ou tous de lien non lexical (l'atome est un `role`),
ou tous lexicaux de témoin nœud de K, ou tous lexicaux du **même** témoin de repli `mot(LT, T)`.

*Preuve.* Le lien dépend de la forme de l'atome (lemme T, point 2) : `role` n'a que `egal`, les cinq autres formes que
des liens lexicaux. Pour un atome lexical de type T, les nœuds cibles sont `Ns = noeuds_type(LQ, Cat, T)` : `[T]` si T
est un concept, les sens de K de T sinon, et `[mot(LQ, T)]` si T n'en a aucun. Un chemin part de S0 et suit des pas
`sous`/`inclus` de K (`pas_calcul/4`). Un témoin de repli `mot(LT, W)` n'a aucun pas : il n'atteint que lui-même, donc
seulement si `mot(LT, W) ∈ Ns`, c'est-à-dire `Ns = [mot(LQ, T)]`, LT = LQ et W = T. Un nœud de K n'atteint que des nœuds
de K (les pas de K relient des atomes), donc jamais `mot(LQ, T)`. Si `Ns = [mot(LQ, T)]`, tous les témoins sont donc ce
même repli ; sinon, aucun ne l'est. ∎

*Conséquence.* La valeur de `Lk` dans les cas 1 et 2 ne départage jamais deux candidats d'un même atome : tous ses
candidats ont alors la même composante Lesk, et l'ordre est celui de B2, puis l'ordre historique. Toute constante
donnerait le même ordre ; `lesk(0, 0)`, le score d'une signature vide, est retenue par uniformité. Le cas 2 ne sert
donc qu'à rendre la clé **totale** ; il ne change aucun préordre. Le cas mixte de CE-1 (scénario 2) mêle les deux formes
**entre** atomes d'une sélection, jamais dans un atome. T-C7 contrôle l'homogénéité sur les cas de test et le banc.

**Ce que cela dit de (B2, Lesk).** Sa clé `k(B, Lk)` remplit H1 à H4. H1, H2 et H4 tiennent par construction du noyau ;
H4 est contrôlée transitivement par le test statique étendu (§ 3.8, points 1 bis à 10), dans les limites que nomme le
point 10 (pureté des bibliothèques de la liste blanche, contenu des modules d'index, expansions hors de `oedipamaas/`).
H3 tient par le contrat, par le mémo (lemme M) et, pour la totalité, par le lemme T sous P1 et P2. Le théorème C s'applique. En calcul complet, ses conclusions
sont celles de `historique` et de `rang_traduction_cumule`. Il ne dit rien de l'exploitabilité ni de la qualification
des codes (§ 4.7).

**Ce que le théorème ne couvre pas, au niveau du codage.** Les statuts de code (`etabli`, `conditionnel`) demandent en
plus que le vérificateur accepte chaque preuve rendue. Une politique rend des combinaisons que `historique` ne rend pas.
Que le vérificateur accepte toute combinaison compatible est **observé** (PP, T6), non démontré. Un rejet serait une
divergence latente entre le moteur et le vérificateur, et non un effet de la politique : escalade (PP § 6.4).

### 4.3 Le mémo est transparent

**Lemme M.** Sous H3, `candidats_d_atome/5` avec le mémo des clés rend la même liste que sans le mémo.

*Preuve.*
- Le mémo est propre au module M d'un appel de `satisfaire/5`, `satisfaire_lot/5` ou `solutions_classees/5` (§ 3.6),
  non au document en général, et sa clé est `k(Pol, Cand)`.
- **Hypothèse « options fixes ».** Les options de l'appel (la politique, LT et LQ, la vue) sont posées dans M avant
  tout calcul et ne changent pas : elles sont communes à toutes les requêtes du module. C'est ce qui permet d'omettre
  LT, LQ et la vue de la clé du mémo. Sous H3, la clé est donc une fonction de `(Pol, Cand)` seuls dans M.
- **L'ordre d'évaluation.** Le premier calcul contrôle (une solution, close), puis insère. Une exception n'est jamais
  mise en mémo : elle se reproduit au calcul suivant, comme sans mémo. Une valeur insérée est donc l'unique valeur de la
  fonction en `(Pol, Cand)` pour ce module.
- Une lecture rend cette valeur, qui est celle qu'un nouveau calcul rendrait (H3).
- **La lecture paresseuse de la vue** (§ 3.3) ne change pas le contexte : `M:contexte/1` est fixe dans M, donc le terme
  `Ctx` formé à une absence du mémo est celui que formerait un appel sans mémo.
- Les listes `Ks0`, donc `Ks` puis `Cs`, sont identiques.
- Le mémo n'appelle ni `appui/6` ni `compter/1`, et n'est lu par aucun autre prédicat. ∎

Si H3 était violée, par une clé qui dépendrait d'un état extérieur, le mémo figerait la première valeur. L'ordre en
changerait, pas l'ensemble, et le théorème C tiendrait encore par l'étape 1, qui ne demande que la permutation. La
cohérence entre `certifiable` et `preuve`, quand ils s'exécutent dans le même module, serait même **renforcée** : les
deux liraient la même valeur. Ce n'est pas une garantie : H3 reste exigée, et contrôlée (§ 3.8, points 1 bis à 10).

### 4.4 Sous budget, sans échéance

PP, proposition 5, s'applique telle quelle. `compter/1` n'est appelé que par `appui/6`. Le seul appel compté de la
certification, `\+ appui(K, M, Ai2, neg, _, _)`, précède le rangement. La clé, le mémo et la vue n'appellent rien de
compté. La suite des appels à `compter/1` est donc la même sous toute politique du domaine : même date d'épuisement,
mêmes certifications trouvées avant elle, même statut, règle D32 comprise. La construction de la vue a lieu dans la
commande, avant `coder/5`, hors de tout compteur.

### 4.5 Sous délai : rien n'est garanti

Les effets E1 à E8 de PP, § 6.3, restent valables. L'interface 2 en ajoute ou en modifie quatre :

| effet | mécanisme | conséquence possible |
|---|---|---|
| E2′ coût de la clé | Lesk coûte environ 55 µs par clé calculée, plus la copie de la vue ; avec le mémo, une fois par candidat distinct du document (§ 6) | un document passe l'échéance, ou cesse de la passer : `incomplet` d'un côté, complet de l'autre |
| E3′ chargement | l'index `signatures_lesk` (de l'ordre de 10² Mo, estimation, § 6.5) se charge une fois, avant le premier document, hors délai | temps de démarrage, mémoire |
| E9 construction de la vue | linéaire en nombre de mots du texte, dans le délai du document (`couts_ms.lecture`) | quelques millisecondes, à mesurer (M5) |
| E10 ordre des essais | un autre témoin en tête, donc d'autres préfixes essayés par `choix_conjoint`, qui n'est pas interruptible par l'échéance (Q10) | comme E1 de PP ; le nombre de préfixes explorés avant la première combinaison compatible dépend de l'ordre : le risque de garde dure (`delai_depasse`) peut **monter ou descendre** ; M5 le compte, par politique |

E2′ comprend la copie de la vue, une par clé calculée (2,4 à 12 µs, § 6.4), et non une par appel.

**Une nouvelle classe d'issues, hors délai.** Les erreurs nommées de la clé (`contexte_passage_hors_phrase`, et, en
principe impossibles par le lemme T, `contexte_passage_inconnu` et `signature_absente`) sont des issues qu'aucune autre
politique n'a : le document passe d'un résultat à une erreur. Ce n'est pas un effet de délai. Elles sont comptées par A0
(sur la vue seule), par T-C1 (où une seule est un échec) et par M2, avec la liste des documents.

Un document que ni le délai ni la garde n'interrompent, sous aucune des politiques comparées, et qui n'est pas en
erreur nommée de la clé, a les mêmes statuts
(théorème C et § 4.4). Pour les autres, la mesure compte les écarts et garde leur liste (§ 7.2, M2). Sous délai, un
code ne peut jamais devenir `etabli` à tort. D32 ne rend `etablie` que pour une solution vraie entièrement certifiée,
et une interruption rend `incomplet`, jamais `ecartee`.

### 4.6 Les sept garanties, une à une, pour (B2, Lesk)

1. **Ne jamais transformer une conclusion conditionnelle en inconditionnelle.** Tenue.
   - *En calcul complet :* théorème C, étape 3 (G1, H2). La classe `vraie` est celle de `historique`.
   - *Sous budget :* § 4.4.
   - *Sous délai :* D32 ne rend `etablie` qu'une solution vraie entièrement certifiée. L'interruption donne
     `incomplet`.
   - Le contre-modèle du § 4.1 est hors du domaine : l'interface ne peut pas le produire (G1).
   - L'exploitabilité n'est pas une conclusion : un code `etabli` peut devenir exploitable, ou cesser de l'être, selon
     la preuve affichée (§ 4.7), sans que sa conclusion change de classe ni de statut. Ce n'est pas une conclusion
     conditionnelle rendue inconditionnelle.
2. **Ne jamais supprimer une hypothèse nécessaire.** Tenue, sans changement.
   - Les hypothèses d'une preuve sont exactement celles qu'exigent ses appuis cités (`hypotheses_d_appui/5`), et V5 les
     recalcule.
   - Une hypothèse qui disparaît en changeant de témoin appartenait à l'autre témoin.
   - Lesk ne touche pas au calcul des hypothèses : il ne voit que la liste `Hs`, et en lecture seule.
3. **Ne jamais rendre admissible une preuve invalide.** Tenue.
   - La politique ne crée aucun candidat (étape 1).
   - Toute combinaison rendue passe `compatibles/5` à chaque préfixe, puis INC-6.
   - Le vérificateur, inchangé, contrôle la preuve sans la vue. La validité d'une preuve ne dépend pas du contexte,
     seule sa *reproduction* en dépend (§ 3.7).
4. **Ne jamais autoriser des hypothèses incompatibles.** Tenue. `compatibles/5` (INC-1 à INC-5, Hc compris) s'applique
   dans tout ordre, et V6 le recontrôle.
5. **Ne jamais modifier la sémantique de la négation.** Tenue.
   - La politique n'est appelée qu'après le filtrage par `\+ appui(…, neg, …)` et `appui_sain/4`.
   - Elle n'est appelée ni par `appui_core` négatif, ni par `classe_neg/8`, `valeur/5`, `conteste/4` ou
     `lecture_possible/4`.
   - La vue contient les lemmes de mots niés, ou d'autres portées (« pas de lion », « selon la légende »). Ils ne
     servent qu'à **ordonner** des témoins positifs déjà admis. Aucune valeur de Belnap, aucune réfutation, aucune
     contradiction ne les lit.
   - Les appuis négatifs ne passent jamais par la politique.
6. **Ne jamais modifier les conditions de certification.** Tenue.
   - Ce qui est certifiable (étape 2), la classe (étape 3) et le budget (§ 4.4) ne changent pas.
   - Le vérificateur et D32 sont inchangés, et la vue n'entre pas dans la preuve.
   - Ce qui change, c'est **quelle** preuve atteste une solution : ses témoins, ses hypothèses, leurs natures
     (PP, proposition 4). Avec elle peuvent changer l'exploitabilité d'un code `etabli` et sa qualification, qui lisent
     les preuves affichées (§ 4.7). Ce ne sont pas des conditions de certification : le statut `etabli` et la classe
     sont invariants, et chaque preuve affichée est valide et acceptée.
7. **Ne jamais écarter définitivement une interprétation seulement parce que son rang est défavorable.** Tenue.
   - Aucun candidat n'est retiré, et le mémo ne garde que des clés, aucun choix.
   - `historique` ou une autre politique retrouve tout autre témoin.
   - Sous délai, un témoin mal classé peut ne pas être essayé avant l'échéance. La conséquence est `incomplet`, jamais
     `ecartee` (§ 3.7 de `INTERPRETATIONS_ADMISSIBLES.md`, f1 à f3).
   - Le rapport des concurrentes (`INTERPRETATIONS_ADMISSIBLES.md` § 4.4 ; PP, Q5 (b)) reste à faire. Il n'est pas
     une condition de ce branchement, mais la sortie ne dit pas aujourd'hui quel rang de Lesk le témoin a eu.

**Les trois notions restent séparées.**
- La valeur de Belnap dans une interprétation ne lit pas la politique.
- La robustesse sur les interprétations admissibles (la supervaluation : une conclusion certifiée est vraie dans toutes
  les lectures que la forme, la logique et le texte laissent) ne la lit pas non plus : seul le *témoin affiché* en
  dépend.
- Le statut de certification est invariant (théorème C).

De même, la validité d'une dérivation positive (le vérificateur) et celle de sa certification (classe, D32) ne
dépendent pas de la vue.

### 4.7 Ce qui n'est pas garanti, et doit être dit dans la sortie et dans les mesures

- Les hypothèses `Hs` d'une solution sous hypothèses, leur nombre, leurs natures, les témoins et les appuis dépendent
  de la politique **et du texte** (PP, proposition 4). La minimisation reste locale (F-19 (a)).
- Le même graphe, dans deux textes différents, peut recevoir deux témoins différents. C'est voulu.
- Aucun rang ni score n'est une plausibilité ni une probabilité de pertinence (PP § 7.3 ; étude § 4.8).
- **L'exploitabilité d'un code `etabli` n'est pas invariante par la politique** (décision de l'orchestrateur, M1,
  option (a)). `sortie_noyau:exploitabilite/12` rend, pour un code `etabli`, `exploitable: false` de raison « alias
  réfuté : … » (qualification C_E, lue sur les preuves) ou « clôture postulée » (`cloture_postulee_du_code/3` :
  l'une des preuves affichées emploie un fait `exhaustif(_)` fondé sur un postulat, Q-A4 (a)). Ces deux entrées lisent
  les **preuves affichées**, donc le témoin. Deux occurrences coréférentes de mots différents, qui couvrent toutes deux
  le type sans hypothèse, sont deux candidats nuls du même atome : le noyau les tient pour équivalents (même L, même
  classe), mais l'une peut passer par une clôture attestée et l'autre par une clôture postulée. Contre-modèle exécuté
  (revue, CE-2) : sous `historique`, témoin `lion`, `exploitable: true` ; sous une politique du domaine du théorème C
  qui préfère l'occurrence e2, témoin `beast`, `exploitable: false`, raison « clôture postulée » ; statut `etablie`
  et preuves acceptées dans les deux cas. Le changement va **dans les deux sens**, et il vaut déjà, en principe, sous
  `rang_traduction_cumule`.
  - **Ce qui reste invariant**, en calcul complet : `exploitable: false` et sa raison pour tout code non `etabli`
    (elles ne dépendent que du statut, invariant) ; pour un code `etabli`, les entrées qui ne lisent pas les preuves
    (usage du K, masquage, compilation, complétude du code et du document).
  - **Ce qui ne l'est pas** : pour un code `etabli`, `exploitable` et `raison` par les entrées « alias réfuté » et
    « clôture postulée » ; pour tout code, `qualification` (`postulats`, `connaissances_non_attestees`,
    `connaissances_contestees`), qui lit les faits des preuves (PP § 13.6 a déjà observé 16 codes dont
    `connaissances_non_attestees` change sous `rang_traduction_cumule`).
  - **Ce n'est pas une faute de sûreté.** Rien de faux n'est certifié ; la preuve affichée, valide et acceptée, est celle
    qui fonde la raison. C'est une incomplétude de la première preuve de même nature que celle de PP § 6.1 bis, sur la
    dimension des postulats. L'option (b) (« exploitable s'il existe une preuve sans clôture postulée ») n'est **pas
    retenue** : elle changerait `historique` et demanderait un second parcours (F-19).
  - **La mesure.** T-C1 et A0 mesurent ce changement au lieu de l'exiger (§ 7.0, § 7.1). Le critère est changé ici,
    **avant** toute exécution : ce n'est pas un ajustement d'un test au code.
  - **Trois textes existants sont inexacts**, et seront corrigés à l'implémentation (pas maintenant) : l'aide de
    `--preference` dans `oedipamaas.pl` (l. 191-192, « ce que le vérificateur accepte et l'exploitabilité non plus ») ;
    l'en-tête de `satisfaction.pl` (l. 14-15, même phrase) ; PP § 13.2 (« Ce que le vérificateur accepte et
    l'exploitabilité ne changent pas non plus »). La correction est à signaler au fil de `POLITIQUE_PREFERENCE.md`.

---

## 5. La reproductibilité

### 5.1 Le déterminisme

| source possible de variation | traitement |
|---|---|
| l'ordre des mots, des phrases, des assertions | la vue n'est faite que d'ensembles ordonnés (`sort/2`) et d'une table triée ; le score est une somme sur une intersection d'ensembles |
| l'ordre des documents du lot | la vue d'un document ne lit que son analyse, et l'analyse d'un texte ne dépend pas du lot (`test_lecture_independante.pl`) |
| les flottants | aucun à l'exécution : les idf sont des **entiers** calculés à la construction de l'index (`idf_micro/3`, arrondi de 10⁶ × ln((N+1)/(df+1))) et lus tels quels ; les scores sont des sommes d'entiers. **À la construction**, `log/1` est celui de la `libm` de la machine : dans un cas d'arrondi limite (une valeur à 10⁻⁶ près d'un demi-entier), deux machines peuvent rendre deux entiers différents. La reconstruction de l'index n'est donc pas garantie bit pour bit d'une machine à l'autre. L'index de référence est le produit **archivé et signé** ; une reconstruction n'est acceptée comme le même index que si son sha256 est le même (contrôle de T-C6), sinon c'est un autre index, d'un autre sha256, que `preparer_politique/4` sert sous sa propre identité |
| les égalités de clé | l'ordre historique (Hs, puis `Ap-Ai2`) départage : l'ordre est total |
| le mémo | transparent (lemme M) |
| la version de SWI-Prolog | l'ordre standard des atomes et des entiers ne dépend pas de la version ; le `.qlf` de l'index porte la version (comme `rangs_sens`) |
| l'analyseur | son identité (binaire, modèles, sha256) est comparée à celle de l'index (§ 5.2) ; Stanza est refusé pour cette politique |

T-C6 (§ 7.1) teste les quatre premières lignes.

### 5.2 L'index des signatures : `BASE/signatures_lesk.pl`

**Contenu.**

```prolog
index_lesk(definition(1), parametres([...]), ressources([...]), k(Sha256Kpl, EmpreinteManifeste),
           analyseur(udpipe(ShaBinaire, [fr-ShaModele, en-ShaModele])), couverture([...]))
signature_lesk(Langue, Cat, Cle, Noeud, Signature)    % un fait par fait sens/4 de K (Cle : la clé du mot dans K) ; Signature : ensemble ordonné
absence_lesk(Langue, Cat, Cle, Noeud, Raison)         % quand Signature = [] : sans_glose | aat | ouvert_sans_definition
idf_lesk(Langue, Lemme, Idf)                          % pour chaque lemme d'au moins une signature de Langue ; Idf entier
documents_lesk(Langue, N)
```

**La définition** est celle de `SEL_X7_3_X7_4.md`, § 2.2, telle que la mesure l'a réalisée. Ses éléments :
- les bases par langue ;
- les voisins : toutes les cibles d'un pointeur WordNet 3.0, à distance 1 ;
- la liaison des définitions DBnary par les traductions qui fondent l'alignement et `fr_dbnary_enhancement` ;
- N et df : les gloses WordNet en anglais, les définitions de `fr_dbnary_ontolex` en français ;
- la lemmatisation des gloses par UDPipe, étiquetage seul, une glose par ligne.

Le constructeur réutilise `outils/sel/preparer_contexte.pl` et `ressources_contexte.pl`, et `signature_etendue/4` et
`idf_micro/3` de `contexte_lesk.pl`, par appel et non par recopie. Il n'est restreint à aucun jeu : il couvre tous les
faits `sens/4` du K.

**Lié au K.** Les bases françaises viennent des alignements DBnary de K. L'index n'est donc **pas** indépendant de K,
contrairement à `rangs_sens` (Q7 (a)). Il enregistre le sha256 de `k.pl` et l'empreinte de son manifeste.
`preparer_politique/4` refuse un index d'un autre K : erreur `index_lesk_autre_k`, code 2. L'index est **complet** sur
les faits `sens/4` de ce K, et le constructeur le vérifie : un fait `signature_lesk/5` pour chaque
`(Langue, Cat, Cle, Noeud)` que `connaissances_k` peut rendre visible **dans tout mode**, c'est-à-dire chaque
`lexicalisation_k` et chaque `ouvert_k` du `k.pl` (`fait_visible_compile/1`), toutes catégories comprises (`r` aussi,
s'il y en a). Les sens de repli `mot(_, _)` n'y sont pas : ils ne sont pas des nœuds de K, et la clé ne les cherche pas
(§ 3.5, cas 2). Une signature absente à l'exécution, pour un nœud de K, est donc une erreur, non une valeur (lemme T :
elle ne peut pas survenir).

**Lié à l'analyseur.** Les lemmes du contexte et ceux des signatures doivent venir du même UDPipe, des mêmes modèles,
de la même normalisation. L'index enregistre leurs sha256. `preparer_politique/4` les compare à
`udpipe:configuration/1` et refuse tout écart : erreur `index_lesk_autre_analyseur`, code 2.

Trois différences entre les deux appels restent à contrôler par le test de fidélité F1 (§ 7.1, T-C5) :
- la commande analyse avec `--immediate` et `--parse`, la mesure sans ;
- l'étiquetage (lemme, UPOS) ne dépend pas, en principe, de l'analyse syntaxique ;
- `--immediate` peut changer la segmentation en phrases.

**La dérogation.** `OEDIPAMAAS_INDEX_PERIME=accepter` couvre la seule empreinte du code, comme pour `rangs_sens`. Elle
**ne couvre pas** un autre K ni un autre analyseur, qui rendent les clés sans objet. Ces refus sont sans dérogation.
C'est une proposition, à confirmer par l'orchestrateur.

**L'empreinte.** `signatures_lesk` devient un produit de `fichier_empreinte_produit/3` (`empreinte_code.pl`), hors de
la chaîne, comme `rangs_sens` : `code_produit(2, signatures_lesk, …)`. Ses entrées et paramètres sont les ressources,
avec leur sha256 :
- WordNet 3.0 : `data.*` et les pointeurs ;
- WOLF (OMW 1.4) ;
- DBnary `fr_dbnary_ontolex` et `_enhancement` ;
- le binaire et les modèles UDPipe ;
- `k.pl`.

Les paramètres sont l'ensemble UPOS, la normalisation, la formule de l'idf, la définition et la convention de nœuds.
Le `.qlf` est servi selon la règle de `rangs_sens` (PP § 13.3 n° 15).

**Où mettre les lecteurs.** Les nouveaux lecteurs de ressources vont dans `outils/` (`outils/sel/ressources_contexte.pl`
existe déjà), **pas** dans `oedipamaas/k/`. Les fichiers de `oedipamaas/k/` entrent dans l'empreinte des K construits,
et les modifier périmerait tous les K (PP § 13.3 n° 14).

### 5.3 L'empreinte du code et le manifeste

- `versions.regles` change, par construction : c'est l'empreinte des sources chargées.
- `versions.preference.contexte` porte l'index, son code, le K et l'analyseur (§ 3.7).
- Le manifeste du lot porte la politique, ses index et la définition de la vue.
- `empreinte_code.pl` reçoit le produit `signatures_lesk` dans la liste de `fichier_empreinte_produit/3`.

### 5.4 Les bases et les index existants (`index_perime`)

| produit existant | effet des modifications prévues | que faire |
|---|---|---|
| `libelles_lus`, `definitions_index`, `requetes_index` (et `noms_joints_index`) de toute base | **périmés** : `satisfaction.pl`, `oedipamaas.pl` et `empreinte_code.pl` entrent dans le code de la chaîne (PP § 13.3 n° 9) | reconstruction **à l'identique** par `outils/base/reconstruire_chaine.pl BASE --analyses=<libelles_lus.pl d'avant>`, sans nouvelle analyse de texte ; contrôle : produits identiques octet pour octet, seuls les `*.code.empreinte` changent (comme la recette de `base_ref_2412b`) |
| `rangs_sens` | **périmé** : son constructeur charge `empreinte_code.pl`, que l'ajout du produit modifie (PP § 13.3 n° 8) | reconstruire (environ 15 min) ; contrôle : `rangs_sens.pl` identique octet pour octet |
| les K construits (`k.pl`, manifestes) | **inchangés**, si aucun fichier de `oedipamaas/k/` n'est modifié (§ 5.2) | contrôle : `test_k_verticale` passe sans reconstruction |
| `signatures_lesk` | nouveau | construire (§ 6.5) |

- La base de référence doit être reconstruite puis recettée dans le tour même : une nouvelle `base_ref` avec ses sommes,
  sa restauration testée et son inscription au registre (`CONSERVATION_DONNEES.md`).
- `base_ref_2412b` reste intacte.
- Les bases de qualification ne sont pas touchées par ce travail : elles relèvent de leur fil.

### 5.5 Les mesures de référence

- Le défaut reste `historique` (Q1). Sous `historique` et sous `rang_traduction_cumule`, toute sortie reste identique
  bit pour bit à celle de `main` d'avant la modification, hors `versions.regles` et les temps (T1 étendu, § 7.1).
- Les mesures de référence existantes (bancs, E11, campagnes, SEL) restent valables, à leur place. Aucune n'est
  rejouée « pour mise à jour » ni remplacée.
- Les mesures de `rang_traduction_lesk` sont **nouvelles**, avec leur version.
- Aucune mesure défavorable n'est retirée. La politique est figée (v1) avant toute mesure : une modification d'après
  les mesures est une v2, mesurée à nouveau (PP § 9).

---

## 6. Le coût de calcul

### 6.1 La fréquence des ex æquo de B2 (sorties SEL existantes)

Source : `classements.tsv` de `x7_3_4` (tirage 1) et du tirage 2, politique `b2` et `b2_puis_lesk` ; script
`scripts/ex_aequo_b2.py`, sortie `ex_aequo_b2.json`. L'unité est la projection par occurrence (tous les sens du lemme),
une borne haute de ce que voit le noyau.

| | tirage 1 fr | tirage 2 fr | tirage 1 en | tirage 2 en |
|---|---|---|---|---|
| occurrences | 400 | 368 | 400 | 400 |
| groupe de tête de B2 à au moins 2 sens | 205 (51,3 %) | 197 (53,5 %) | 1 (0,3 %) | 1 (0,3 %) |
| au moins un groupe à égalité, à n'importe quel rang | 340 (85,0 %) | 318 (86,4 %) | 13 (3,3 %) | 10 (2,5 %) |
| candidats dans un groupe à égalité | 3 646 / 4 913 (74,2 %) | 3 384 / 4 474 (75,6 %) | 34 / 3 163 (1,1 %) | 28 / 3 132 (0,9 %) |
| tête de (B2, Lesk) différente de celle de B2 | 134 | 113 | 1 | 1 |

La cause est la suivante. En français, les sens sans rang de traduction partagent tous `r(1, 0)`, et deux sens peuvent
avoir le même rang de traduction. En anglais, le rang est le numéro de sens du mot lui-même dans chaque synset, distinct
d'un synset à l'autre.

### 6.2 Ce que le noyau range réellement (mesure instrumentée)

Les sorties existantes du moteur ne disent pas combien de fois `candidats_d_atome/5` est appelé. La mesure est faite
par une **enveloppe en mémoire** (`wrap_predicate/4`), sans modifier aucun fichier du dépôt. Script
`scripts/compter_candidats.pl`, sorties `mesure_noyau/stats_40.pl` et `resume_40.json`.

Le dispositif :
- 40 documents de développement, les 20 premiers français et les 20 premiers anglais de
  `campagnes_2012/c5_suivante/p_reel/entrees_C.jsonl` ;
- le K `iconclass_04_aat202612` ;
- une copie de `base_ref_2412b` sous `OEDIPAMAAS_INDEX_PERIME=accepter`, parce que `empreinte_code.pl` a changé
  depuis sa recette ;
- `main` `4624beac`, la politique `historique`, les réglages par défaut (budget 300 000, délai 30 s).

L'enveloppe ralentit le calcul : 5 documents français sur 20 ont atteint le délai. Leurs comptes sont des bornes
basses.

| par document | fr médiane | fr p90 | fr max | en médiane | en p90 | en max |
|---|---|---|---|---|---|---|
| appels de `candidats_d_atome/5` | 16 501 | 35 323 | 69 258 | 9 512 | 31 208 | 33 034 |
| candidats lexicaux rangés (hors `nom`) | 57 374 | 143 437 | 269 493 | 16 405 | 60 744 | 66 100 |
| couples (passage, sens) distincts | 312 | 966 | 1 104 | 152 | 268 | 437 |
| CPU dans `candidats_d_atome/5` (s) | 3,06 | 7,83 | 14,27 | 0,52 | 1,87 | 1,96 |
| raisonnement, `couts_ms` (s) | 11,6 | | 51,6 | 3,6 | | 9,7 |

Un appel range un atome sous une substitution. Le même candidat est donc rangé des centaines de fois, une fois par
requête et par substitution qui le citent.

Sur l'ensemble :
- 38,1 % des appels français (20,0 % des anglais) ont au moins un groupe de même L à au moins deux sens témoins
  distincts ;
- ces groupes contiennent 67,7 % des candidats lexicaux français (41,3 % des anglais).

C'est une borne haute des ex æquo de B2 dans le moteur. La mesure a été faite sous `historique` : la base n'a pas
d'index des rangs, et ces groupes ne sont pas encore coupés par B2.

**Les candidats distincts** (seconde exécution instrumentée, mêmes documents et réglages ; script
`scripts/compter_distincts.pl`, sortie `mesure_noyau/distincts/stats_distincts.pl`). On compte les termes
`candidat(Ai2, Ap, Hs, L)` distincts d'un document :

| par document | fr médiane | fr p90 | fr max | fr moyenne | en médiane | en p90 | en max | en moyenne |
|---|---|---|---|---|---|---|---|---|
| candidats distincts | 2 382 | 5 497 | 5 727 | 2 576 | 598 | 952 | 1 407 | 602 |
| couples (passage, sens) distincts | 312 | 966 | 1 104 | 394 | 152 | 268 | 437 | 159 |

Un candidat distinct est donc rangé en moyenne 26 fois (fr) et 40 fois (en). Un mémo par candidat divise par autant le
nombre de clés calculées. Un mémo par couple (passage, sens) les diviserait encore par 6,5 (fr). Mais la politique
devrait alors déclarer au noyau sur quelle projection du candidat sa clé porte, et le contrat aurait un point de plus,
invérifiable par le noyau. Ce mémo n'est pas retenu : le mémo par candidat suffit (§ 6.4).

Le document français le plus lourd a été interrompu à des points différents dans les deux exécutions (269 493 et
155 510 candidats rangés). Sous délai, les comptes varient d'une exécution à l'autre.

### 6.3 Le coût d'une clé de Lesk

Source : `scripts/temps_lesk.pl`, sortie `temps_lesk.txt`. Mesuré sur les tables de `x7_3_4`, soit 8 302 clés sur 800
occurrences, en trois passes, sur une machine à 4 cœurs, une mesure concurrente tournant pendant les dernières passes.

Une clé coûte **environ 50 à 65 µs** (moyenne 55 ; fr 56, en 57). Le rangement d'une occurrence entière coûte environ
0,5 à 0,7 ms. Le chargement des tables du jeu prend 0,3 s.

### 6.4 Le surcoût, par occurrence, par document, pour 1 000 annotations

Pour une clé de 55 µs, et à partir des comptes du § 6.2 :

| scénario | fr, document médian | fr, document max | en, document médian | 1 000 documents (moyenne fr ; en) |
|---|---|---|---|---|
| sans mémo, Lesk pour tout candidat lexical | 3,2 s (+27 % du raisonnement médian) | 14,8 s | 0,9 s | ≈ 67 min ; ≈ 21 min |
| sans mémo, Lesk seulement dans les groupes de même L à au moins deux sens (évaluation paresseuse) | 2,0 s | 10,4 s | 0,4 s | ≈ 46 min ; ≈ 9 min |
| **avec le mémo des clés** (une clé par candidat distinct) : les clés seules | 0,13 s (+1 %) | 0,32 s | 0,03 s | ≈ 2,4 min ; ≈ 0,6 min |
| + la recherche dans le mémo, une par rangement (0,25 à 0,32 µs, mesurée par la revue) | 14 à 18 ms | 67 à 86 ms | 4 à 5 ms | ≈ 0,3 à 0,4 min ; ≈ 0,1 min |
| + la copie de la vue, **une par clé calculée** (2,4 à 12 µs selon la taille de la vue, mesurée par la revue) | 6 à 29 ms | 14 à 69 ms | 1 à 7 ms | ≈ 0,1 à 0,5 min ; ≈ 0,02 à 0,1 min |
| **total avec mémo et lecture paresseuse de la vue** | **0,15 à 0,18 s** (+1 à +2 %) | 0,40 à 0,48 s | 0,04 s | **≈ 2,8 à 3,3 min** ; ≈ 0,7 à 0,8 min |
| *écarté :* copie de la vue **à chaque appel** de `candidats_d_atome/5` (première version, § 3.3) | + 0,04 à 0,2 s | + 0,17 à 0,84 s | + 0,02 à 0,12 s | + 0,8 à 3,9 min ; + 0,5 à 2,5 min (moyennes : 19 483 et 12 453 appels) |
| borne basse, non retenue : une clé par couple (passage, sens) | 17 ms | 61 ms | 8 ms | ≈ 22 s ; ≈ 9 s |

- **Par occurrence** (projection SEL) : environ 0,6 ms, soit 0,6 s pour 1 000 occurrences.
- « 1 000 annotations » s'entend ici de 1 000 documents codés. Les moyennes sont celles des 20 documents par langue :
  73 608 candidats et 394 couples en français, 23 261 et 159 en anglais.
- Sans mémo, la politique ne tient pas dans le délai de production : 14,8 s de plus pour le document le plus lourd,
  sous un délai de 30 s. **Le mémo est requis** (§ 3.6).
- Avec le mémo, chaque rangement fait encore une recherche dans le trie, soit 57 000 recherches par document français
  médian. La revue l'a mesurée (`cout_copie_vue.txt` de son brouillon) : 0,25 à 0,32 µs pour un candidat de taille
  ordinaire, la valeur `k(r(0, 3), lesk(-1234567, -7654321))` étant relue correctement. L'estimation de la première
  version (1 à 2 µs) était pessimiste. Le coût réel, sur les candidats réels, reste à mesurer par M5.
- **La copie de la vue.** La relecture de `M:contexte/1` copie le terme : 2,44 µs pour une vue de 10 phrases de 15 lemmes
  (150 passages), 5,31 µs pour 20 × 20 (300 passages), 12,13 µs pour 40 × 25 (600 passages), mesurés par la revue. La
  première version la relisait une fois par appel de `candidats_d_atome/5` : de 0,04 à 0,2 s pour le document français
  médian, jusqu'à 0,84 s pour le plus lourd, soit autant que les clés elles-mêmes, et ce coût n'était pas compté. La
  révision ne la lit qu'en cas d'absence du mémo (§ 3.3), donc une fois par clé calculée. La taille réelle des vues est
  à mesurer (M5).
- L'évaluation paresseuse (calculer Lesk seulement pour les ex æquo de B2) n'est **pas** retenue. Avec le mémo, elle
  ne gagnerait presque rien. Elle demanderait un second niveau de clé dans le noyau, donc un contrat plus complexe et
  une preuve d'équivalence de plus. Son équivalence est vraie (un tri par (L, K1), raffiné dans chaque classe par K2,
  égale le tri par (L, K1, K2)), mais elle n'est pas nécessaire.
- La clé de B2 elle-même est calculée aujourd'hui pour chaque candidat rangé, sans mémo, sous `rang_traduction_cumule`.
  Son coût n'est pas mesuré ici ; le mémo le réduit dans la même proportion.

### 6.5 La construction et le chargement de l'index

- **Construction.** La lemmatisation de toutes les gloses WordNet (117 659) et de toutes les définitions DBnary
  (710 986) a déjà été faite par les deux mesures SEL : environ 35 min, dont la lecture de DBnary (tirage 2, de
  04:43 à 05:18). Il faut y ajouter les signatures des quelque 272 000 faits `sens/4` du K (115 941 en, 155 620 fr ;
  `iconclass_04_aat202612`). Le temps de cette étape n'est pas mesuré ; on l'estime à quelques minutes.
- **Taille** (estimation, non mesurée). Une signature fait en moyenne 470 octets de source dans les tables du jeu, ce
  qui donne de l'ordre de 130 Mo de source pour les signatures, plus quelques Mo d'idf. Le `.qlf` et la mémoire sont à
  mesurer (M5).
- **Si la taille gêne,** une forme factorisée est possible : les bases par nœud et les voisins, la réunion étant
  calculée à la demande. Elle réduit la taille d'un ordre de grandeur, et le mémo en absorbe le coût. Elle reste une
  option d'implémentation, à mesurer : elle change la forme de l'index, pas la définition de la clé.

---

## 7. Les tests et la mesure d'acceptation

Les tests viennent de ce document. Ils sont écrits par un autre agent que l'implémenteur. Aucun test existant n'est
désactivé. Les seules modifications de tests existants sont celles de la liste fermée du § 3.9.

### 7.0 L'étape A0, commune aux trois options du § 8

A0 se fait **avant** toute autre étape, quelle que soit l'option retenue au § 8. Elle ne modifie ni le noyau ni les
bases, et ne demande pas l'index de Lesk : `rang_traduction_cumule` est déjà en production.

- **Dispositif.** Celui du § 6.2 : les 40 documents de développement, le K `iconclass_04_aat202612`, la même
  enveloppe en mémoire (`wrap_predicate/4`) de `candidats_d_atome/5`, sous `rang_traduction_cumule`. La copie de base,
  sous `/home/user/donnees/`, reçoit un index `rangs_sens` construit par le code de `main` (environ 15 min, § 5.4) : la
  copie de `base_ref_2412b` du § 6.2 n'en avait pas. Puis les 200 textes de `c5_suivante/p_reel/entrees_C.jsonl`
  par la commande, en calcul complet (`--budget` très grand, `--delai-ms` assez grand pour qu'aucun document ne soit
  interrompu), sous `historique` et sous `rang_traduction_cumule`.
- **A0 (a), la fréquence réelle des ex æquo de B2 dans le moteur.** Par appel, les groupes de même (L, B2) à au moins
  deux sens témoins distincts : part des appels qui en ont un, part des candidats lexicaux qui y sont, par langue.
- **A0 (b), l'exploitabilité et la qualification entre `historique` et B2** (M1, § 4.7). Sur les codes des 200 textes :
  la part des codes `etabli` dont `exploitable` change, par sens (vrai vers faux, faux vers vrai) et par raison avant et
  après ; la part des codes dont `qualification` change, champ par champ ; la liste des codes. Le contrôle : aucun code
  non `etabli` ne change d'exploitabilité (§ 4.7).
- **A0 (c), P1 sur les vues** (si le constructeur de la vue existe, prototype pur hors dépôt sinon) : le nombre de
  passages lexicaux d'entrée I = 0 sur les 200 textes. Attendu : 0.
- **Règle d'arrêt, écrite ici avant l'exécution.** Si, en français, moins de 2 % des appels de `candidats_d_atome/5` ont
  un groupe de même (L, B2) à au moins deux sens, la question du § 8 n'a plus d'objet : on s'arrête, et on le rapporte.
  Le seuil peut être changé par l'orchestrateur **avant** l'exécution seulement.
- Les résultats sont gardés tels quels, favorables ou non, et archivés (`CONSERVATION_DONNEES.md`).

### 7.1 Les tests

**L'index synthétique des signatures** (pour T-C1, T-C3, T-C4, T-C6, T-C7 et les boucles de `test_preference_classe.pl`,
§ 3.9). Il est écrit dans les tests, sur le modèle de l'index synthétique des rangs (`cl_index/1`), et chargé par
`preparer_politique/4` depuis une base temporaire signée. Il doit :
- être **complet** sur les `sens/4` des K de test employés (72 cas, générateur, mondes jouets, oracle), et **indexé
  par les clés de `k_cles:cles_du_lemme/2`**, comme la clé le cherche (§ 3.5, cas 3) : pour chaque fait
  `K:sens(LT, Cat, W, N)`, un fait `signature_lesk(LT, Cat, Cle, N, Sg)` pour **chaque** Cle de `cles_du_lemme(W)`
  (normalisation NFC, pliage de casse, variantes `_` et `-`), et aucun fait sous W lui-même s'il n'est pas l'une de ces
  clés. Sg ne dépend que de (LT, Cat, N) et de la graine : la réunion que fait la clé sur les clés de W vaut donc Sg.
  L'index contient des signatures **vides** ;
- contenir au moins un mot à majuscule et un mot à `_` ou à `-` qui ont des sens dans un K de test (par exemple
  `Saint_Jerome` et `ice-cream`). Un index tenu par W, et non par ses clés, y lèverait `signature_absente` : c'est le
  contrôle de la règle précédente ;
- avoir des nœuds conformes au § 2 : les nœuds des K de test sont des entiers, des atomes ou des `ouvert(_)`, jamais
  `mot(_, _)` (lemme T) ;
- tirer ses signatures, de façon déterministe (hachage de la graine et du nœud), dans un petit vocabulaire qui recouvre
  les lemmes des vues synthétiques, de sorte que Lesk **réordonne** réellement des candidats : contrôle positif, au
  moins 10 % des appels à groupe de même (L, B2) voient leur ordre changé par Lesk sur les 72 cas et le générateur ;
- avoir un `idf_lesk/3` pour chaque lemme de signature, et `documents_lesk/2` ;
- contenir les cas du lemme T : des mots **absents** de K (repli D20), des atomes `relation` sans `sens/4` de catégorie
  `r`, et des sélections qui mêlent les deux formes de témoin (CE-1, scénario 2).

La **vue synthétique** d'un cas de test est construite à partir de son graphe par une fonction pure des tests : chaque
passage P en phrase I = 1 + (hachage de P mod 3) ; les lemmes d'une phrase sont les mots des assertions de ses passages,
plus quelques mots tirés du vocabulaire ; R(P) = {le mot de l'assertion de P}. La vue vide `vue_texte(1, [], [], [])`
sert aux tests de clés sur des candidats de nom (§ 3.9).

- **T-C1 (équivalence des conclusions, calcul complet).** Sous `budget(inf)` et sans échéance, on compare `historique`,
  `rang_traduction_cumule` et `rang_traduction_lesk` deux à deux. Les jeux :
  - les 72 cas de tranche 1 ;
  - le générateur (`t_gen.pl`), y compris le générateur sensible de G1 ;
  - les cas aléatoires de l'oracle ;
  - les cas positifs de B1 (CE-1, scénarios 1 et 2) ;
  - **un banc existant au niveau de la commande** : les 200 textes de `c5_suivante/p_reel/entrees_C.jsonl`, avec
    `--budget` très grand et `--delai-ms` assez grand pour qu'aucun document ne soit interrompu.

  Les critères **exigés** :
  - même statut, même projection, mêmes `Cmin`, `NCmin` et `Fmin` ;
  - au niveau de la commande : mêmes codes (notation), même statut de code, même `complet`, mêmes `ecartes`, même
    `diagnostic.sans_suffisante` ; pour tout code **non** `etabli`, même `exploitabilite` (`exploitable` et `raison`) ;
  - aucune erreur nommée de la clé (`contexte_passage_hors_phrase`, `contexte_passage_inconnu`, `signature_absente`) ;
  - toute preuve est acceptée par le vérificateur.

  Les grandeurs **mesurées**, qui ne sont pas des critères (M1, option (a), § 4.7) :
  - pour les codes `etabli`, la part dont `exploitable` change, par paire de politiques (`historique` et B2,
    `historique` et (B2, Lesk), B2 et (B2, Lesk)), par sens (vrai vers faux, faux vers vrai) et par raison avant et
    après (« clôture postulée », « alias réfuté », autre) ;
  - pour tous les codes, la part dont `qualification` change, champ par champ (`postulats`,
    `connaissances_non_attestees`, `connaissances_contestees`) ;
  - Δ|Hs|, Δ des témoins et Δ des natures ;
  - la liste des codes concernés, gardée.

  Un écart sur un critère exigé est une **escalade**, jamais une correction du test. Le critère de la première version
  (« mêmes codes (notation, `exploitabilite`, `complet`) ») n'était pas une conséquence du théorème C, et pouvait
  échouer sans défaut d'implémentation (CE-2) : il est changé ici, avant toute exécution.

  Sous l'option (B) du § 8, la partie « commande » se fait d'abord par le rejeu en mémoire (même clé, même rangement,
  même mémo), puis, au branchement, par la commande même.
- **T-C2 (budget).** Pour des budgets de 1 au budget suffisant : mêmes statuts, mêmes projections, et même compteur
  `M:compteur/1` en fin de requête sous les trois politiques (§ 4.4).
- **T-C3 (mémo).** `memo(oui)` et `memo(non)` rendent les mêmes listes `Cs` à chaque appel, les mêmes preuves et les
  mêmes statuts, sous `rang_traduction_lesk` et `rang_traduction_cumule` (lemme M). Contrôle positif : un mémo
  volontairement faussé, dans le test seulement, change l'ordre sans changer l'ensemble (étape 1 du théorème C).
  **Portée** (lemme M, options fixes) : dans un même processus, deux lots de LQ différentes, puis deux lots de vues
  différentes, donnent chacun les listes `Cs` qu'ils donnent seuls (aucune clé d'un module n'est relue dans l'autre).
  **Lecture paresseuse** : une enveloppe de test compte les lectures de `M:contexte/1` ; sous `memo(oui)`, leur nombre
  est au plus celui des clés calculées.
- **T-C4 (G1).** Les tests de `test_preference_g1.pl` sont rejoués avec `rang_traduction_lesk` : jamais appelée pour un
  atome `nom`.
- **T-C5 (fidélité F1).** Il décide si H1, établie pour la définition mesurée, se transfère à la définition de
  production. Il porte sur les occurrences des tirages 1 et 2 du jeu SEL (données de développement, déjà consommées :
  ce test ne mesure aucun gain, il contrôle). Il ne demande pas le noyau branché : il se fait avec le code de clé qui
  serait versé (§ 8, option (B)).
  1. **Le dénominateur** est l'ensemble de ces occurrences : 400 et 368 en français, 400 et 400 en anglais (tirages 1
     et 2, § 6.1), soit 1 568.
  2. **La chaîne de production.** Pour chaque occurrence O (texte T, langue L, position D, lemme SEL W₀, catégorie Cat,
     sens S₀ du lemme dans K) : le texte T est donné à la commande comme texte de figure ; on garde son analyse
     (`analyse_de_langue/3`, `--immediate` et `--parse`), son graphe et sa vue (`contexte_texte:vue/3`). On cherche les
     passages P du graphe de début D, et les assertions lexicales de catégorie Cat à P (entité pour `n`, propriété pour
     `a`, événement pour `v`), de mot W.
  3. **La couverture.** O est couverte si le document n'est pas en erreur, s'il existe un tel P et une telle
     assertion, et si W a au moins un sens dans K (`connaissances_k:sens/4`). Sinon, O est **non couverte**, avec l'une
     de ces causes, liste fermée : `document_en_erreur`, `pas_de_passage_a_D`, `pas_d_assertion_de_categorie`,
     `aucun_sens_k`. Le taux de couverture est donné par langue et par tirage, avec la liste des occurrences non
     couvertes. Aucune occurrence n'est écartée hors de ces causes.
  4. **Les composants**, sur tous les sens de la mesure, avant toute comparaison de clés :
     - **signatures** : pour chaque (L, Cat, W₀, S) des tables de la mesure, la réunion des `signature_lesk/5` de
       production sous `cles_du_lemme(W₀)` est identique (`==`) à la signature de la mesure ;
     - **idf** : pour chaque lemme des tables d'idf de la mesure, `idf_lesk(L, Lemme, V)` donne le même entier ; N
       (`documents_lesk/2`) est le même ;
     - **lecteurs** (adaptateur `jeton/5` → `mot/9`, § 3.2, point 2) : sur chaque CoNLL-U que la mesure a produit pour
       les textes SEL, lus par les deux lecteurs, les lemmes pleins de chaque phrase (en ensembles ordonnés) et
       l'étendue de chaque phrase sont les mêmes ;
     - **vue** : pour chaque O couverte, les lemmes de la phrase de P et ceux du texte (en ensembles ordonnés) sont
       comparés à ceux de la mesure (`ctx(O, L, W, Phrase, Texte)`) ; un écart est de cause `segmentation` (la phrase
       change avec `--immediate`) ou `analyse` (lemme ou UPOS changé par `--parse`).

     Les composants séparent une erreur du constructeur (signatures, idf, lecteurs) d'une différence de vue.
  5. **La cible.** L'ensemble retiré de production est `{W en minuscules} ∪ R(P)` (§ 3.5) ; celui de la mesure,
     `{W₀}`. Les occurrences où ils diffèrent sont comptées et listées, cause `cible`.
  6. **Les clés.** Pour chaque O couverte, la clé de production est calculée sur des candidats formés pour chaque sens S
     de S₀ : `candidat(A, appui(e, e, P, couverture(W, S, [])), [], 0)`, A l'atome de catégorie Cat. Elle dépend
     seulement de (L, Cat, W, S, P, Vue). Si l'ensemble des sens de W dans K diffère de S₀ (W ≠ W₀, clés de K),
     l'occurrence est un écart de cause `ensemble_de_sens`. Deux critères :
     - **même préordre** sur S₀ : même partition en classes d'égalité **et** même ordre des classes, entre les clés
       `k(B, Lk)` de production et les clés `b2_puis_lesk` de la mesure ;
     - **mêmes entiers**, par (occurrence, sens) : le rang de B2 et les deux scores `lesk(SP, ST)`. Ce contrôle est plus
       fort que le préordre : il voit une erreur d'idf ou de signature qui ne change pas encore les groupes.
  7. **Les causes**, liste fermée : `segmentation`, `analyse`, `ensemble_de_sens`, `cible`, `composant`,
     `inexpliquee`. Tout écart est listé avec sa cause. On ne corrige ni la mesure ni le test pour l'effacer.
  8. **La règle de décision, écrite ici avant l'exécution.** La fidélité est établie si et seulement si :
     - (R1) les composants signatures et idf ont **0** écart ; un écart y est un défaut du constructeur, corrigé dans le
       constructeur (jamais dans la mesure ni dans le test), puis T-C5 est refait en entier, et la reprise est déclarée ;
     - (R2) le composant lecteurs a **0** écart ;
     - (R3) la couverture est d'au moins **90 %** des occurrences, dans chaque langue et chaque tirage ;
     - (R4) aucun écart de préordre ni d'entiers n'est de cause `inexpliquee` ;
     - (R5) les écarts de préordre, toutes causes confondues, touchent au plus **5 %** des occurrences couvertes en
       français et **1 %** en anglais.

     Si la fidélité est établie, H1 est réputée transférée à la définition de production, sur le domaine couvert, avec
     les différences déclarées (§ 3.5). Sinon, la question est **remontée à l'orchestrateur avant tout branchement**.
     Les seuils peuvent être changés par l'orchestrateur **avant** l'exécution seulement ; jamais après.
- **T-C6 (déterminisme).**
  - Deux exécutions identiques donnent les mêmes lignes, hors temps.
  - Permuter l'ordre des documents du lot, ou des assertions du graphe, ne change ni les clés ni les preuves.
  - Renommer les identifiants de passage (par une bijection appliquée au graphe et à la vue) ne change aucune clé.
  - Ajouter au texte une phrase dont aucun lemme n'est dans une signature ne change aucune clé.
  - **La reconstruction de l'index** (m5) : l'index reconstruit depuis les mêmes ressources, sur la machine de
    construction, a le même sha256 ; une reconstruction sur une autre machine est comparée par son sha256, et un écart
    est rapporté (dépendance à la `libm`, § 5.1), non corrigé.
- **T-C7 (contrat et erreurs).**
  - **Les erreurs nommées**, chacune sans repli : une politique à contexte sans vue (`politique_sans_contexte`, pour un
    candidat de chacun des cas 1, 2 et 3) ; une vue sans politique à contexte (`contexte_sans_usage`) ; deux vues
    (`contexte_multiple`) ; un passage inconnu (vue synthétique privée d'un passage) ; un passage hors phrase (I = 0)
    pour un candidat du cas 3 ; une signature absente (index synthétique privé d'un nœud) ; un index absent ou périmé ;
    un index d'un autre K ; un index d'un autre analyseur ; Stanza demandé avec cette politique ; une vue mal formée ;
    `preparer_politique/3` sur `rang_traduction_lesk` (`politique_demande_identite_k`) ; `preparer_politique/4` sur
    `rang_traduction_lesk` avec `IdentiteK = sans_objet` (`politique_demande_identite_k`) ; `preparer_politique/4` sur
    `historique` ou `rang_traduction_cumule` avec une `IdentiteK` autre que `sans_objet` (`identite_k_sans_objet`).
  - **Le K historique (n1).** `--preference rang_traduction_lesk` avec `--k historique`, puis sans `--k` (le défaut) :
    erreur d'usage, code 2, avant tout document ; aucun index n'est préparé et aucune vue n'est construite (enveloppes
    sur `preparer_politique/4` et `contexte_texte:vue/3`). Sous le même K, `historique` et `rang_traduction_cumule`
    sont servies : la commande passe `IdentiteK = sans_objet` et ne lit ni `k.pl` ni son manifeste (enveloppe), et
    leurs sorties sont celles de T-C9.
  - **Les cas positifs de B1**, sans erreur :
    - le mot absent de K (CE-1, scénario 1, `type(x, unicorn)`, témoin `mot(en, unicorn)`) : clé
      `k(r(1, 0), lesk(0, 0))`, statut `etablie` comme sous `historique` ;
    - la relation `of` (CE-1, scénario 2, `relation(y, of, x)`, témoin `mot(en, of)`, K sans `sens/4` de catégorie
      `r`) : clé `k(r(1, 0), lesk(0, 0))` pour le candidat de `of`, statut `etablie` comme sous `historique` ;
    - le cas mixte : la même sélection, où l'atome `type` a un témoin de K (`s_lion`, mot `lion`), de clé
      `k(r(_, _), lesk(SP, ST))` calculée par le cas 3, et l'atome `relation` un témoin de repli ; aucune erreur, et
      la même conclusion que sous `historique` ;
    - au niveau de la clé seule (hors noyau), une liste de candidats de même B2 qui mêle un nœud de K de score
      SP > 0, un nœud de K de signature vide et un repli : l'ordre est le nœud de score positif, puis les deux autres
      dans l'ordre historique ;
    - un candidat de repli dont le passage a I = 0 : clé `k(r(1, 0), lesk(0, 0))`, aucune erreur (le cas 2 ne lit pas
      les passages) ;
    - un candidat de `role` (lien `egal`) : `k(r(0, 0), lesk(0, 0))`.
  - **L'homogénéité des témoins par atome** (proposition N, § 4.2) : sur les 72 cas, le générateur et les 200 textes de
    T-C1, aucun appel de `candidats_d_atome/5` ne mêle deux des trois formes (non lexical, nœud de K, repli).
  - **Le graphe que voit le noyau, et P2 (n4).** Par `codage:coder/5`, sous `rang_traduction_lesk` avec `contexte(Vue)`,
    sur les 72 cas et le générateur, avec et sans `derivations(oui)` :
    - toute assertion de `G` et de `Gd` absente de `Fs` cite un passage déclaré dans `Fs`, et son mot est un atome
      (P2) ;
    - une enveloppe sur `satisfaction:satisfaire/5` et `satisfaire_lot/5` vérifie que chaque appel qui porte
      `preference(rang_traduction_lesk)` porte aussi `contexte(Vue)`, avec la vue même du document, y compris dans
      `sous_derivations/7` et `code_derive/10` ;
    - aucune erreur nommée de la clé, et les mêmes codes et statuts de code que sous `historique` avec les mêmes
      options (critères exigés de T-C1).
- **T-C8 (statique).** Le § 3.8, extensions comprises : les imports nommés (point 1 bis) ; les tests de la
  factorisation de B2 et leurs mutants D-1 à D-5 (point 5 bis) ; les points 6 à 8 bis ; les mutants M-1 à M-11 et X-1
  à X-14 (point 9), qui doivent tous être signalés ; le contrôle positif sur le texte conforme, et ses deux témoins
  sur le texte de `main` (point 9), avec leurs listes attendues exactes.
- **T-C9 (T1 étendu).** Sous `historique` et sous `rang_traduction_cumule`, la suite plunit et les oracles passent
  **sans autre modification de test que la liste fermée du § 3.9**. Elle touche des tests du registre, des boucles sur
  les politiques de production, et les deux tests statiques de la clé B2 de `test_preference_classe.pl`
  (`statique_la_cle_de_rang_ne_depend_que_de_lien_lexical` et son test de modèle), qui portent désormais sur la clause
  de `cle_b2/3` avec la même analyse (§ 3.8, point 5 bis). Les autres tests de clé restent inchangés et sont complétés
  par des tests nouveaux. Aucun appel de `preparer_politique/3` n'est modifié (§ 3.7). Sous le K historique, la
  commande passe `IdentiteK = sans_objet` à `preparer_politique/4` et ne lit rien de plus qu'aujourd'hui (§ 3.7). Les sorties
  de la commande sur un lot de référence sont identiques **octet pour octet** à celles de `main`, hors
  `versions.regles` et `couts_ms`, y compris sous `rang_traduction_cumule`, dont le rangement passe désormais par le
  mémo (§ 3.6). Aucune vue n'est construite, comme le contrôle une enveloppe de test sur `contexte_texte:vue/3`.
- **T-C10 (T6).** Pour les solutions de T-C1, toutes les combinaisons compatibles sont énumérées et vérifiées. Un rejet
  est une escalade.

### 7.2 La mesure d'acceptation : l'effet sur la première preuve (X7.10)

**L'objet.** Elle répond à une question : (B2, Lesk) met-il plus souvent en tête une preuve dont les sens `chemin` sont
acceptables ? Elle ne mesure pas la précision du codage. Par le théorème C, celle-ci est inchangée en calcul complet
(PP, M4 (i) et (ii)).

**Préinscription**, écrite avant tout calcul et datée, avec sa somme SHA-256 :
- **Population.** Les conclusions sous hypothèses dont la première preuve diffère entre B2 et (B2, Lesk), sur des
  documents de développement non employés pour H1 :
  - en premier lieu, les conclusions de c5 ;
  - les 50 paires de l'étude en complément, déclarées comme déjà consultées.
- **Bras.** `rang_traduction_cumule` (B2) et `rang_traduction_lesk`, le même K, la même base, en calcul complet. Une
  passe `historique` est refaite à titre descriptif.
- **Jugement.** Une annotation **à l'aveugle**, double, avec arbitrage. Pour chaque occurrence `chemin` de la première
  preuve, le sens témoin est jugé A, P ou N selon le guide SEL v1.0. L'annotateur ignore la politique. RG3 n'est donné
  qu'à titre de lecture circulaire (PP, M1 (a)). Ce sont des jugements de modèle, à distinguer de références validées
  humainement (V1-24b).
- **Métrique principale.** La part de conclusions dont la première preuve n'a aucun sens N, comparée entre les deux
  bras sur la population. L'intervalle est un bootstrap apparié par document.
- **Seuils.** Ils sont à fixer par l'orchestrateur avant l'annotation. Proposition, sur le modèle de H1 : retenue si
  Δ ≥ 3 points et si la borne inférieure de l'IC à 95 % est > 0.
- **Arrêt immédiat** si l'invariant I5 est violé, c'est-à-dire si T-C1 trouve un écart de conclusion.
- **Descriptif, ne décide rien :**
  - **M2** : les changements de statut aux réglages de production (budget 300 000, délai 30 s), par cause, avec la
    liste des documents, et les documents en **erreur nommée de la clé** (§ 4.5), qu'aucune autre politique n'a ;
  - **M3** : Δ|Hs|, hausses et baisses séparées, changements de nature, témoins départagés par Lesk, par l'ordre
    historique, et témoins sans signature ;
  - **M5** : le temps par document (raisonnement, vérification, total ; p50, p90, max), le temps et la mémoire du
    chargement de l'index, le taux de succès du mémo, le coût des recherches dans le mémo et des copies de la vue, la
    taille des vues, les documents `incomplet` et `delai_depasse`, **par politique** (le risque de garde dure peut
    monter ou descendre, E10), sur la même machine, le même jour, en ordre alterné ;
  - **M6** : l'exploitabilité et la qualification des codes, comme T-C1 les mesure (§ 4.7), aux réglages de
    production.
- **A0** n'est plus un descriptif de X7.10 : c'est l'étape commune qui précède tout (§ 7.0). X7.10 n'a lieu que si la
  règle d'arrêt de A0 ne s'applique pas.
- Les résultats défavorables sont gardés et rapportés tels quels.
- L'adoption comme défaut reste une décision de la propriétaire (Q9), sur ces mesures.

---

## 8. L'arbitrage

**Les critères** (registre des décisions, partie XX, « Orientations du 24/12 », PRI-24) : un arbitrage de la
propriétaire n'est sollicité que si la décision engage une orientation scientifique, une garantie logique, une question
méthodologique substantielle ou une dépense.

| critère | engagé ? | pourquoi |
|---|---|---|
| garantie logique | **non, sous deux conditions, remplies par cette révision** | (1) la clé est **totale** (B1 : cas 2 du § 3.5, lemme T, sous P1 et P2 contrôlées, et le refus sous le K historique, § 3.7) ; (2) la dépendance de l'exploitabilité et de la qualification au témoin est **déclarée** non invariante et **mesurée** (M1, option (a), décidée par l'orchestrateur, § 4.7) ; à ces conditions, le théorème C (avec G1) et le lemme M couvrent l'interface 2 ; aucun invariant de sûreté, aucune décision G1/F-19/F-26 n'est touchée ; l'extension du contexte était prévue par la conception approuvée (PP § 4.4 : « une nouvelle version de l'interface ; elle ne change aucune politique existante ») ; l'option (b) de M1 (« exploitable s'il existe une preuve sans clôture postulée »), qui changerait `historique` et demanderait un second parcours, n'est pas retenue ; si elle était un jour voulue, ce serait une décision à part, à soumettre à la propriétaire |
| orientation scientifique | **non** | SEN-24 nomme Lesk étendu ; PRINCIPES § 3.2 prévoit qu'une préférence « sert à la sélection des sens (Lesk étendu) » et n'entre jamais dans ce qui est certifié ; le défaut reste `historique` |
| question méthodologique | **oui** | le gain établi (+4,6) est une espérance sur les ordres compatibles, hors moteur, sur des jugements de modèle ; départagé comme le ferait le moteur, il vaut +3,6 [−0,7 ; +7,7] ; l'effet sur les preuves (X7.10) n'est pas mesuré et peut être mesuré **sans** modifier le noyau, par un rejeu en mémoire (PP § 2.4) |
| dépense | **oui, modérée** | voir ci-dessous |

La dépense comprend :
- la construction de l'index (environ 40 min) et sa conservation ;
- la reconstruction et la recette de toutes les bases, toutes périmées ;
- une revue Opus ciblée du noyau ;
- surtout, l'annotation double à l'aveugle de X7.10.

**L'étape 0, commune aux trois options : A0** (§ 7.0). Elle se mesure sans modifier le noyau et sans index de Lesk,
par la même enveloppe que le § 6.2, sous `rang_traduction_cumule`. Elle donne la fréquence réelle des ex æquo de
(L, B2) dans le moteur, et l'effet de B2 sur l'exploitabilité (M1). Si sa règle d'arrêt s'applique (ex æquo presque
absents), la question ci-dessous n'a plus d'objet, quelle que soit l'option.

**La question à la propriétaire.** Après A0 : faut-il modifier le noyau pour transmettre le contexte du texte, et
brancher (B2, Lesk) comme politique de production facultative, avant d'avoir mesuré son effet sur les preuves du
moteur ?

- **(A) Brancher maintenant, mesurer ensuite.** Tout le § 3 est implémenté, avec la revue Opus et les tests du § 7.1.
  La politique est enregistrée en production, facultative, avec `historique` comme défaut. X7.10 se mesure ensuite sur
  le moteur réel.
  - *Pour :* la mesure porte sur les conditions de production (délai, mémo, chargement), et l'interface sert aux
    politiques suivantes.
  - *Contre :* toutes les bases sont reconstruites et le noyau est modifié avant de savoir si l'effet existe dans le
    moteur. Si X7.10 est nul, une politique sans effet reste au registre (sans danger : elle est facultative et
    démontrée sûre).
- **(B) Mesurer d'abord en mémoire, brancher selon le résultat.** X7.10 se fait par un rejeu hors dépôt, qui remplace
  en mémoire `candidats_d_atome/5` par le rangement `(L, k(B, Lk), Hs, Ap-Ai2)` avec mémo, comme le rejeu prévu en
  PP § 2.4. Le branchement (A) n'a lieu que si X7.10 est retenue. Trois conditions :
  - le rejeu ne modifie **ni le noyau ni les bases** : il est chargé en mémoire depuis un dossier hors dépôt, et
    enregistre la politique par les clauses `multifile`/`dynamic` de `preference` ;
  - il emploie la **définition corrigée** de la clé (§ 3.5, cas 1 à 3) : sans elle, il échouerait sur toute relation, ou
    écarterait en silence les relations ;
  - son code de clé est **celui qui serait versé** : le texte de la clause de `preference.pl` (et de `cle_b2/3`), le
    module `contexte_texte.pl` et l'index `signatures_lesk`, à l'identique. Ainsi T-C5 se fait dans le rejeu, et la
    comparaison « rejeu contre code branché » se réduit à la plomberie du noyau (transmission de la vue, mémo, point
    d'appel), contrôlée par T-C1 et T-C3 au branchement.
  - *Pour :* pas de modification du noyau ni de reconstruction des bases sans effet démontré, ce que F-19 demande déjà
    pour les seconds parcours. La métrique principale de X7.10 est en calcul complet ; par le lemme M et le théorème C,
    le rejeu y donne les mêmes preuves que le code branché, à clé égale.
  - *Contre :* les effets sous délai (M2, M5) ne se mesurent qu'approximativement.
- **(C) Brancher l'interface seule, enregistrer la politique en test.** Le noyau transmet le contexte et garde le mémo
  (§ 3.3, § 3.6). `rang_traduction_lesk` n'est enregistrée que dans les tests et dans un module de mesure, pas au
  registre de production. Elle y entre si X7.10 est retenue (une ligne et un test, § 3.7).
  - **Où vit le module de mesure.** Il contient une clause `cle_candidat/4` : sous `oedipamaas/` ou `outils/`, il ferait
    échouer `cle_candidat_n_apparait_que_dans_deux_fichiers` (§ 3.8), qui parcourt ces deux dossiers. Il vit donc sous
    `tests/` (support de test) ou hors dépôt ; le placer ailleurs demanderait une modification de test décidée par une
    nouvelle révision de ce document.
  - *Pour :* X7.10 se mesure dans le vrai noyau, sans politique de production non éprouvée.
  - *Contre :* la reconstruction des bases et la revue Opus sont dépensées avant le résultat. La commande ne peut pas
    servir la politique hors des tests, puisque le registre est figé.

Toutes les options gardent `historique` par défaut. L'adoption comme défaut reste Q9.

**Choix provisoire de l'orchestrateur : (B), précédée de A0.** Le rejeu en mémoire ne modifie ni le noyau ni les
bases. Il emploie la définition corrigée de la clé, et son code de clé est celui qui serait versé. L'arbitrage de la
propriétaire ne sera demandé qu'**avant le branchement**, et seulement si le rejeu le justifie (X7.10 retenue, T-C5
fidèle).

Il y a deux points connexes. Ils relèvent de l'orchestrateur, sauf avis contraire de la propriétaire :
- la dérogation `index_perime`, refusée pour un autre K ou un autre analyseur (§ 5.2) ;
- les seuils de X7.10 (§ 7.2), de T-C5 (§ 7.1) et la règle d'arrêt de A0 (§ 7.0), à confirmer avant exécution.

**Confirmation de l'orchestrateur (25/12, avant toute exécution).** Les seuils proposés sont retenus tels quels : règle d'arrêt de A0 (moins de 2 % des appels français à groupe (L, B2)) ; T-C5 (couverture ≥ 90 % par langue et par tirage, écarts de préordre ≤ 5 % en français et ≤ 1 % en anglais, zéro écart sans cause) ; contrôle positif de l'index synthétique (≥ 10 % d'ordres changés) ; X7.10 retenue si Δ ≥ 3 points et borne inférieure de l'IC à 95 % > 0. Ils ne changent plus après le début de l'exécution. Le refus sans dérogation de `index_perime` pour un autre K ou un autre analyseur est confirmé.

---

## 9. Ce qui reste ouvert, et les doutes

1. **La fidélité** de la définition de production à la mesure (T-C5) n'est pas établie. Les écarts possibles sont la
   segmentation, l'analyse, l'ensemble des sens (clé du mot), la cible et le texte de figure. Tant qu'elle ne l'est
   pas, H1 ne vaut que pour la définition mesurée. La règle de décision est écrite (§ 7.1, T-C5, point 8).
2. **Le nombre de candidats distincts** par document, qui fixe le coût avec mémo, vient de deux exécutions
   instrumentées sur 40 documents, avec 5 documents français interrompus (§ 6.2). Le coût des recherches dans le mémo
   et des copies de la vue a été mesuré par la revue sur des termes de taille ordinaire, non sur les candidats et les
   vues réels. M5 refait ces mesures sans instrumentation.
3. **La taille de l'index** et son temps de chargement sont estimés, non mesurés.
4. **La liaison des définitions DBnary aux synsets** est un choix d'implémentation de la mesure, « à relire »
   (`SEL_X7_3_X7_4.md`, § 2.2). L'index de production en hérite.
5. **Q10** (`choix_conjoint` non interruptible par l'échéance) reste ouverte. Lesk change l'ordre des essais, donc le
   nombre de préfixes explorés avant la première combinaison compatible : le risque de garde dure (`delai_depasse`)
   peut monter ou descendre (E10, § 4.5). M5 le compte, par politique.
6. **Le rapport des concurrentes** (Q5 (b)) n'est pas fait.
7. **P1** (§ 4.2) est argumentée par le code et contrôlée (A0, T-C1), non démontrée pour tout lecteur.
8. **L'exploitabilité et la qualification** d'un code dépendent du témoin (§ 4.7). C'est déclaré et mesuré ; ce n'est
   pas résolu. Une politique qui chercherait, parmi les preuves équivalentes, celle sans clôture postulée serait un
   second parcours (F-19), hors de cette interface.
9. **P2** (§ 4.2), la conservation des passages par `normalisation.pl`, est une propriété du code, contrôlée par T-C7,
   non démontrée. Elle n'a d'objet que sous `derivations(oui)` tant qu'`enrichir/3` ne contient aucune règle certaine.
10. **Le test statique** (§ 3.8) ne contrôle ni la pureté des bibliothèques de sa liste blanche, ni le contenu des
    modules d'index, ni une expansion définie hors de `oedipamaas/` (point 10). H4 est contrôlée dans ces limites.

---

## 10. Les fichiers

Brouillon : `/home/user/brouillons/formal-architect_contexte/`. Rien n'y est privé au sens des textes tiers, hors
`mesure_noyau/entree_40.jsonl` et les sorties du moteur, qui reprennent des textes de développement (Joconde, AIC…).

| fichier | contenu |
|---|---|
| `scripts/ex_aequo_b2.py`, `ex_aequo_b2.json` | fréquence des ex æquo de B2, tirages 1 et 2 (§ 6.1) |
| `scripts/temps_lesk.pl`, `temps_lesk.txt` | coût d'une clé de Lesk (§ 6.3) |
| `scripts/compter_candidats.pl`, `mesure_noyau/stats_40.pl`, `mesure_noyau/resume_40.json`, `scripts/resumer_stats.py` | appels et candidats du noyau, par document (§ 6.2) |
| `scripts/compter_distincts.pl`, `mesure_noyau/distincts/stats_distincts.pl` | candidats distincts par document (§ 6.2, § 6.4) |
| `mesure_noyau/entree_40.jsonl` | les 40 documents (extrait de `c5_suivante/p_reel/entrees_C.jsonl`) |
| `scripts/inventaire_buts_gcle.pl` | les buts de G(clé) et de `contexte_lesk.pl` sur `main` (source de la liste blanche, § 3.8, point 6 bis) |
| `scripts/verif_nm2.pl`, `verif_nm2.txt` | essai des règles 1 bis, 6 à 8 bis : contrôle positif sur le texte conforme (factorisation `cle_b2/3`, imports nommés, déclarations `meta_predicate`, prototype de la clause de Lesk), deux témoins, mutants X-1 à X-14 tous signalés. Ce n'est pas le test du dépôt : c'est un contrôle de satisfaisabilité de la règle |
| `essai_meta/` | copie jetable de `main` avec les deux modifications de code du § 3.8 (point 10) ; `test_contexte_politiques.pl` (42 tests), `test_preference.pl`, `test_preference_spec.pl`, `test_preference_regressions.pl` et `test_preference_classe.pl` y passent |
| `SHA256SUMS` | les sommes des fichiers ci-dessus |

Les essais de la seconde révision (les deux scripts, `verif_nm2.txt` et les deux fichiers modifiés d'`essai_meta/`)
sont archivés dans `/mnt/project-files/revues_2412/spec_contexte/spec_contexte_revision2_2512.tar.xz` (restauration
testée, inscrite au registre).

Les sorties complètes du moteur des deux exécutions instrumentées (250 Mo chacune) et la copie de travail de
`base_ref_2412b` ont été supprimées après le calcul des comptes. Elles se refont avec les scripts et les entrées
ci-dessus.

**La revue ciblée** (rôle `semantic-auditor`, 25/12), citée par cette révision, est dans son propre brouillon,
`/home/user/brouillons/semantic-auditor_spec_contexte/` (archive
`/mnt/project-files/revues_2412/spec_contexte/revue_spec_contexte_2512.tar.xz`) :

| fichier | contenu | cité au |
|---|---|---|
| `REVUE.md` | le rapport | § 11 |
| `scripts/ce_repli_d20.pl`, `ce_repli_d20.txt` | CE-1 : la clé de la première version n'est pas totale (repli D20, relation `of`) | § 3.5, § 4.2, T-C7 |
| `scripts/ce_exploitabilite.pl`, `ce_exploitabilite.txt` | CE-2 : l'exploitabilité d'un code `etabli` dépend du témoin | § 4.7, T-C1 |
| `scripts/mutation_statique.patch`, `mutation_statique.txt` | CE-3 : trois appels interdits passent le test statique de la première version | § 3.8, points 6 à 9 |
| `scripts/cout_copie_vue.pl`, `cout_copie_vue.txt` | coût de la copie de la vue et de la recherche dans le trie | § 3.3, § 6.4 |
| `cl_t3a_graines.txt` | recherche de contre-modèle au théorème C dans le domaine (aucun trouvé) | § 4.2 |

**La contre-revue** (même rôle, 25/12), dans le même brouillon (archive
`/mnt/project-files/revues_2412/spec_contexte/contre_revue_spec_contexte_2512.tar.xz`) :

| fichier | contenu | cité au |
|---|---|---|
| `CONTRE_REVUE.md` | le rapport (NM1, NM2, n1 à n4) | § 11 |
| `scripts/statique_6_8.pl`, `contre/statique_6_8.txt` | réalisation littérale de la première forme des points 6 à 8 ; M-1 à M-11 ; X-1 à X-9 non signalés | § 3.8, points 6 bis à 9 |
| `scripts/x_mutant_execution.patch`, `contre/x_execution.txt` | X-5 et X-1 exécutés dans la clé | § 3.8, point 9 |
| `scripts/cle_b2_refactor.patch`, `contre/cle_b2_test_preference_classe.txt`, `contre/cle_b2_test_preference_spec.txt` | NM1 : la factorisation `cle_b2/3` casse un seul test | § 3.8, point 5 bis ; § 3.9 |
| `scripts/ce1_rejeu_corrige.pl`, `contre/ce1_rejeu_corrige.txt` | CE-1 rejoué sur la définition corrigée | § 4.2 |

---

## 11. Correspondance : points de la revue ciblée → sections corrigées

Revue `semantic-auditor` du 25/12 (`REVUE.md`, § 10), puis sa contre-revue (`CONTRE_REVUE.md`, § 5 : lignes NM1 à
n4 en fin de table) ; décisions de l'orchestrateur appliquées sans être rouvertes.

| point de la revue | décision appliquée | sections corrigées |
|---|---|---|
| **B1** clé non totale : repli D20 `mot(LT, W)`, relations sans `sens/4` (CE-1) | un sens hors de K reçoit `lesk(0, 0)`, élément nouveau de la v1, dans le domaine du théorème C ; totalité démontrée par cas | § 0 (point 5, garanties) ; § 2 (formes de S0) ; § 3.5 (cas 1 à 3, cas 2 déclaré nouveau, ordre des contrôles, v1) ; § 4.2 (H3, lemme T, P1, proposition N) ; § 5.2 (complétude de l'index, repli exclu) ; § 7.1 (index synthétique, T-C1 jeux, T-C7 cas positifs et homogénéité) ; § 8 (garantie logique conditionnée) |
| Théorème C, réserve 1 : (B2, Lesk) hors du domaine tant que B1 | lemme T sous P1 | § 0 ; § 4.2 (« Ce que cela dit de (B2, Lesk) ») |
| Théorème C, l'argument manquant (clé = f(Cand) pour un document fixé) | ajouté | § 4.2 (« Ce que le contexte n'ajoute pas ») |
| **M1** exploitabilité d'un code `etabli` dépendante du témoin (CE-2) ; réserve 2 du théorème C | option (a) : non invariante, déclarée, mesurée ; option (b) non retenue ; textes inexacts signalés, non corrigés | § 0 (« Ce qui n'est pas invariant ») ; § 4.2 (fin) ; § 4.6 (garantie 6) ; § 4.7 ; § 7.0 (A0 (b)) ; § 7.1 (T-C1 : critères exigés et grandeurs mesurées) ; § 7.2 (M6) ; § 8 ; § 9 (point 8) |
| **M2** test statique aveugle aux appels qualifiés et à l'état global (CE-3) | liste blanche des modules cibles sur G(clé) ; appels qualifiés hors liste interdits ; primitives d'état global et d'entrée-sortie interdites ; mutants de CE-3 en tests négatifs | § 3.4 (contrat, point 3) ; § 3.8 (points 6 à 9, mutants M-1 à M-11) ; § 7.1 (T-C8) |
| **M3** suppression de `preparer_politique/3` contraire à « seules les modifications du § 3.8 » et à T-C9 | `/3` gardé en adaptateur, `/4` ajouté ; la liste des tests modifiés est fermée et complétée (tests de registre de `test_preference_classe.pl`) | § 3.7 ; § 3.8 (dernier paragraphe supprimé) ; § 3.9 (nouveau) ; § 7 (intro) ; § 7.1 (T-C9, T-C7) |
| **M4** T-C5 pas assez exigeant | même préordre et mêmes entiers ; dénominateur et couverture ; composants (signatures, idf, lecteurs, vue) ; adaptateur `jeton/5` → `mot/9` ; ensemble retiré défini ; règle de décision écrite avant l'exécution | § 3.2 (point 2, adaptateur ; point 3, R(P)) ; § 3.5 (« La cible, et l'ensemble retiré ») ; § 7.1 (T-C5, points 1 à 8) |
| Budget et délai : E2′ sous-estimé (= m1) | voir m1 | § 4.5 |
| Budget et délai : nouvelle classe d'issues (erreurs nommées du document) | déclarée, comptée | § 4.2 (après P1) ; § 4.5 ; § 7.0 (A0 (c)) ; § 7.1 (T-C1) ; § 7.2 (M2) |
| **m1** copie de la vue à chaque appel (0,04 à 0,8 s) | vue lue seulement en cas d'absence du mémo ; coût inscrit | § 0 (coût) ; § 3.3 (point 3, schéma) ; § 3.6 ; § 4.5 ; § 6.4 (table et puces) ; § 7.1 (T-C3, lecture paresseuse) |
| **m2** § 9, point 5, contredit E10 | corrigé : le risque de garde dure peut monter ou descendre | § 4.5 (E10) ; § 7.2 (M5 par politique) ; § 9 (point 5) |
| **m3** portée du mémo (module d'un appel) et hypothèse « options fixes » | écrites dans la spécification et dans la preuve ; test de deux lots | § 3.6 (« La portée exacte ») ; § 4.3 (preuve du lemme M) ; § 7.1 (T-C3) |
| **m4** erreurs de la vue levées tôt ; « phrase sans positions » ambiguë | aucune erreur à la construction ; I = 0 traité à la clé (cas 3 seulement) ; étendue sur les seuls mots positionnés, plus d'erreur « sans positions » | § 3.2 (points 3 et 4) ; § 3.5 (cas 3, ordre des contrôles) ; § 4.2 (P1) ; § 7.1 (T-C7) |
| **m5** idf flottants à la construction, dépendance à la `libm` | déclarée ; référence = index archivé et signé ; reconstruction contrôlée par sha256 | § 5.1 (ligne « les flottants ») ; § 7.1 (T-C6) |
| **m6** option C et test statique | lieu du module de mesure fixé (`tests/` ou hors dépôt) | § 8 (option C) |
| **m7** « registre § XX » ; phrase confuse sur les options `contexte` | référence précisée (partie XX du registre) ; règle « exactement une / aucune », erreur `contexte_multiple` | § 8 (critères) ; § 3.3 (point 3) ; § 7.1 (T-C7) |
| **m8** méta-appel de `idf_lesk` | fermeture qualifiée `signatures_lesk:idf_lesk(LT)` ; contrôle textuel et syntaxique | § 3.5 (« Le méta-appel ») ; § 3.8 (point 5, point 6) |
| **m9** mémo étendu à `rang_traduction_cumule` | T-C9 exige l'identité octet pour octet, mémo compris | § 3.6 ; § 7.1 (T-C9) |
| **m10** index synthétique des tests non spécifié | spécifié, avec repli, relations et sélections mixtes | § 7.1 (« L'index synthétique des signatures ») ; § 3.9 |
| § 8, correction 1 : « garantie logique : non » trop affirmative | conditionnée à B1 et M1, désormais traités | § 0 (arbitrage) ; § 8 (table) |
| § 8, correction 2 : A0 étape commune | A0 devient l'étape 0 commune, avec règle d'arrêt | § 7.0 (nouveau) ; § 7.2 ; § 8 |
| § 8, correction 3 : option C et test statique (= m6) | voir m6 | § 8 |
| § 8, recommandation (B) précédée de A0 ; conditions de (B) | choix provisoire de l'orchestrateur inscrit ; conditions du rejeu écrites | § 0 (arbitrage) ; § 8 (option B, choix provisoire) |
| § 9 de la revue, escalade 2 : signaler au fil de `POLITIQUE_PREFERENCE.md` | signalé ; aucun texte existant modifié par cette révision | § 0 ; § 4.7 (dernière puce) |
| **NM1** la liste fermée du § 3.9 et T-C9 omettent `statique_la_cle_de_rang_ne_depend_que_de_lien_lexical`, qui échoue sous la factorisation `cle_b2/3` (contre-exemple exécuté) | option (a) : le test porte sur la clause de `cle_b2/3`, même analyse ; un test nouveau vérifie que la clause de B2 délègue exactement à `cle_b2/3` ; un autre, que la clause de Lesk calcule B par `cle_b2/3` sans recopie ; le test et son test de modèle entrent dans la liste fermée | § 3.5 (« La factorisation de B2 ») ; § 3.8 (point 5 bis, mutants D-1 à D-5) ; § 3.9 (deux lignes, tests nouveaux, contrôle de la liste) ; § 7.1 (T-C8, T-C9) |
| **NM2** test statique : contrôle positif rejeté à la lettre (`call/3` de `base_en_ensemble/3` et `ajouter_idf/4`) ; imports d'`empreinte_code`, autochargement et buts construits non vus (X-1 à X-9) | imports nommés (`use_module/2` avec liste) et aucun autre prédicat d'`empreinte_code` atteint ; liste blanche fermée des appels non qualifiés (locaux, imports nommés pour la clé, prédéfinis purs), autochargement exclu ; aucune variable en position de but, `=..` interdit, `call/N` et méta-appels seulement vers un littéral local ou une variable de tête déclarée méta ; déclarations `meta_predicate` de `contexte_lesk.pl` et import nommé de `preference.pl` déclarés comme modifications de code, avec contrôle positif et deux témoins ; X-1 à X-9, et X-10 à X-14 (fonction arithmétique impure, `catch/3`, but construit sans `=..`, expansion, directive), en tests négatifs ; limites du test nommées | § 0 (point 5) ; § 3.4 (point 3) ; § 3.8 (points 1 bis, 6, 6 bis, 6 ter, 7, 8, 8 bis, 9, 10) ; § 4.2 (« Ce que cela dit de (B2, Lesk) ») ; § 4.3 ; § 7.1 (T-C8) ; § 10 |
| **n1** `--k historique` (le défaut) : ni refus de `rang_traduction_lesk`, ni `IdentiteK` pour les autres politiques | refus nommé, code 2, avant tout document, pour toute politique à contexte sous le K historique ; `IdentiteK` vaut `k(Sha256, Manifeste)` pour une politique à contexte, `sans_objet` sinon, sans rien calculer ; erreur `identite_k_sans_objet` ; cas de T-C7 | § 0 (point 5) ; § 3.7 (`preparer_politique/4`, la commande) ; § 4.2 (lemme T, prémisse) ; § 7.1 (T-C7, T-C9) |
| **n2** les nœuds de K vus par le noyau sont aussi des entiers (synsets WordNet) | trois formes : entier, atome, `ouvert(_)` ; jamais `mot(_, _)` ; règle des K synthétiques | § 2 ; § 4.2 (lemme T, point 3) ; § 7.1 (index synthétique) |
| **n3** l'index synthétique doit être indexé par les clés `cles_du_lemme` | un fait par clé de `cles_du_lemme(W)`, aucun sous W s'il n'est pas une clé ; mots à majuscule et à `_` ou `-` en contrôle | § 7.1 (« L'index synthétique des signatures ») |
| **n4** le lemme T doit nommer le graphe que voit le noyau (`enrichir/3`, lot des dérivations), et la vue doit être transmise à ce lot | Gn nommé (`enrichir/3`, `normaliser(non)`, `Gd` et `G1` sous `derivations(oui)`) ; condition P2, contrôlée ; `contexte(Vue)` dans `Ob`, reçu par toutes les requêtes du codage, lot des dérivations compris | § 3.3 (points 1 et 2) ; § 4.2 (lemme T, P1, P2, points 2 et 4) ; § 7.1 (T-C7) |
