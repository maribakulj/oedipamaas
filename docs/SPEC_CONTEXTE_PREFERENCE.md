# Transmettre le contexte du texte aux politiques de préférence (interface 2)

**Statut : spécification proposée, non implémentée.** Rédaction : rôle `formal-architect`, 25/12/2026, branche
`claude/spec-contexte-preference`, créée depuis `main` (`4624beac`). Aucun fichier du noyau, du vérificateur, de l'oracle
ni de l'interpréteur de référence n'est modifié par ce document. Il complète `docs/POLITIQUE_PREFERENCE.md` (désigné
ci-dessous par « PP »), dont il garde toutes les décisions (G1, F-19, F-26, Q1 à Q10 du § 12), et il prépare le
branchement de l'hypothèse H1 : la composition (B2, Lesk), où Lesk ne fait que départager les ex æquo du rang de
traduction.

**Prérequis.** Les modules `oedipamaas/socle/contexte_lesk.pl` et `contexte_classement.pl` ne sont pas sur `main` : ils
sont sur la branche de la PR 122 (`claude/sel-x7-coherence-selection`). Rien de ce qui suit ne s'implémente avant leur
fusion. Les mesures citées viennent de `docs/mesures/SEL_TIRAGE2.md`, `SEL_X7_3_X7_4.md` et `SEL_X7_6_X7_7.md` de cette
branche. Les mesures faites pour ce document, ses scripts et ses sorties sont dans le brouillon
`/home/user/brouillons/formal-architect_contexte/` (§ 10).

---

## 0. Résumé

**L'interface, en cinq lignes.**
1. Ce qui est transmis : une **vue lexicale du texte**, terme clos `vue_texte(1, Phrases, Texte, Passages)` ; les lemmes
   pleins de chaque phrase, ceux du texte entier, et la phrase de chaque passage du graphe. Ni l'arbre UD, ni le graphe.
2. Elle est construite **une fois par document**, par une fonction pure, dans la commande, après le lecteur et avant
   `coder/5`, à partir des phrases que l'analyseur a rendues et des passages du graphe.
3. Elle descend par l'option `contexte(Vue)` de `coder/5`, `satisfaire_lot/5`, `satisfaire/5` et
   `solutions_classees/5`, est posée dans le module du document (`M:contexte/1`) et arrive à la politique dans
   `ctx(LT, LQ, [texte(Vue)])`. La portée de la clé est la phrase, puis le texte.
4. La signature `cle_candidat(+Nom, +Ctx, +Candidat, -Cle)` est inchangée. Seule une politique qui déclare un contexte
   reçoit `ctx/3` ; les autres reçoivent `ctx(LT, LQ)` comme aujourd'hui.
5. Le registre de production reçoit `politique(rang_traduction_lesk, 1, contexte(texte(1), [rangs_sens,
   signatures_lesk]))`, de clé `k(CleB2, lesk(-ScorePhrase, -ScoreTexte))`. Le noyau garde un mémo des clés par
   document, et le test statique est étendu en un seul point, la liste des imports permis (§ 3.8).

**Les garanties.** L'énoncé général « une préférence qui ne fait que réordonner des sens ou des preuves admissibles ne
change aucune conclusion en calcul complet » est **réfuté**. Un contre-modèle exécuté existe : la proposition 2 bis de
PP, `ce_incompletude`. Une préférence qui réordonne les candidats d'atomes `nom` y rend `etablie` là où l'ordre
historique rend `etablie_sous_hypotheses`, et toutes les preuves sont acceptées. L'énoncé est en revanche **démontré
dans le domaine de l'interface**. Ce domaine a quatre conditions : L reste la clé primaire, G1 tient, il y a un seul
point d'appel, et la clé est une fonction de (candidat, contexte du document). (B2, Lesk) est dans ce domaine. Dans ce
domaine, et en calcul complet, la politique laisse inchangés le statut, la projection {(σ, classe)}, `Cmin`, `NCmin` et
`Fmin`. Elle ne certifie rien. Sous budget seul, le résultat est le même. Sous délai, rien n'est garanti (§ 4.5). Les
sept garanties de la propriétaire tiennent toutes (§ 4.6). Une seule reste conditionnelle, comme aujourd'hui : que le
vérificateur accepte toute combinaison compatible. C'est observé (T6), non démontré.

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
  par document français médian (environ +1 %), soit environ 2,4 min pour 1 000 documents français. La recherche dans le
  mémo s'y ajoute, de l'ordre de la microseconde par rangement ; elle est à mesurer.

Le mémo est donc une condition de la spécification, pas une optimisation facultative.

**La reproductibilité.** Le calcul est déterministe : des ensembles, des entiers et un tri total, et aucun flottant à
l'exécution. L'index `signatures_lesk` est un produit versionné, avec son empreinte de code (`empreinte_code.pl`). Il est
**lié au K** : les bases françaises dépendent des alignements de K. Il est aussi **lié à l'analyseur**, puisque les
lemmes du contexte et ceux des gloses doivent sortir du même UDPipe et des mêmes modèles. Une autre K ou un autre
analyseur est refusé, sans dérogation.

Les modifications prévues périment toutes les bases existantes : `satisfaction.pl`, `oedipamaas.pl` et
`empreinte_code.pl` entrent dans l'empreinte de la chaîne, et `rangs_sens` est périmé par `empreinte_code.pl`. Il faut
donc reconstruire à l'identique, puis faire une recette. `historique` et `rang_traduction_cumule` restent identiques
bit pour bit, hors `versions.regles`. Les mesures de référence ne sont ni rejouées ni remplacées.

**L'arbitrage.** Aucun arbitrage de la propriétaire n'est nécessaire sur la **garantie logique**, qui est démontrée et
ne touche à aucun invariant. Il n'en faut pas non plus sur l'**orientation**, puisque SEN-24 et PRINCIPES § 3.2 nomment
Lesk étendu. Une question se pose en revanche sur la **méthode** et sur la **dépense**. Le gain établi par H1 (+4,6
points) est une espérance sur les ordres compatibles, mesurée hors moteur. Départagé de façon déterministe, comme le fait
le moteur, l'écart vaut +3,6 [−0,7 ; +7,7] : son intervalle contient 0. Faut-il brancher le noyau avant de mesurer
l'effet sur les preuves (X7.10), ou mesurer d'abord en mémoire ? La question est formulée au § 8, avec ses options, sans
être tranchée.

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
aucune expérience faite. C'est l'objet de X7.10 (§ 7.3). Ce document ne présente aucun gain du moteur comme établi.

---

## 2. Notations

- Un candidat est `candidat(Ai2, Ap, Hs, L)`, avec `Ap = appui(O, E, P, Lien)`. `P` est le passage de l'assertion
  citée ; tout appui lexical (`type`, `propriete`, `evenement`, `relation`, `genre`) en porte un. `Lien` vaut
  `chemin(W, [S0|_])` ou `couverture(W, S0, _)` : c'est le **sens témoin** S0 du mot W.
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
  Passages    [P-I]                  pour chaque passage(P, D, F) du graphe, I la phrase qui contient D ; triée par P (sort/2)
```

1. **Les phrases** sont celles que l'analyseur rend à la commande pour le texte de figure, dans `analyse(Phrases, _)`
   (`analyse_de_langue/3`), **avant** toute correction du lecteur (`analyse_corrigee.pl`). Le titre n'en fait jamais
   partie (F-37). La vue d'un document ne lit ni les autres documents du lot ni leurs analyses : `analyser_lot/3`
   segmente chaque texte à part (`--immediate`, `test_lecture_independante.pl`).
2. **Les lemmes pleins.** Un mot `mot(_, _, Lemme, Cat, _, _, _, _, _)` (`conllu.pl`) compte s'il remplit trois
   conditions :
   - sa catégorie est `NOUN`, `PROPN`, `VERB`, `ADJ` ou `ADV` ;
   - son lemme a au moins une lettre (`code_type(C, alpha)`) ;
   - il est passé en minuscules par `string_lower/2`, puis converti en atome.

   C'est la définition de `mots_pleins_conllu/2` (`outils/sel/ressources_contexte.pl`). L'implémentation **déplace**
   cette fonction dans un module du socle, que la mesure et le moteur appellent tous deux. Elle ne la recopie pas.
3. **Le passage et sa phrase.** La phrase d'un passage `passage(P, D, F)` est celle dont l'étendue des jetons
   [min Début, max Fin) contient D. C'est la règle `phrase_contient/2` de la mesure. Les noms joints (`passage_nom`) se
   traitent comme les autres. Deux cas sont des **erreurs nommées** du document, jamais un repli :
   - un passage qu'aucune phrase ne contient : `contexte_passage_hors_phrase(P)` ;
   - une phrase sans positions (Début = −1) : `contexte_sans_positions`.

   La ligne du document est alors en erreur ; elle est comptée au manifeste.
4. **Le contrôle.** `contexte_texte:vue_valide/1` contrôle la forme : un terme clos, des listes ordonnées sans doublon,
   chaque I dans 1..n. `options_valides/1` l'appelle.

Le constructeur est un nouveau module Prolog, `oedipamaas/socle/contexte_texte.pl`, avec
`vue(+Phrases, +Graphe, -Vue)` et `vue_valide(+Vue)`. C'est une fonction pure de ses deux arguments. Il ne lit ni K, ni
une base, ni une variable d'environnement.

### 3.3 Le moment et le chemin de la transmission

1. **La commande** (`oedipamaas.pl`, `calcul_noyau_/7`). Elle construit la vue après `lire_la_figure/5` et la
   validation du graphe, avant `codage:coder/5`. Le temps de construction est compté dans `couts_ms.lecture`.

   Elle ne la construit **que si** la politique du lot en déclare une, c'est-à-dire si ses données sont de la forme
   `contexte(texte(1), _)`. Sous `historique` et sous `rang_traduction_cumule`, rien n'est construit ni transmis. C'est
   la condition de T1 (§ 7.1).
2. **`codage:coder/5`** accepte l'option `contexte(Vue)` et la transmet telle quelle, comme `preference(Nom)`.
3. **Le noyau** (`satisfaction.pl`) :
   - `option_valide(contexte(V)) :- contexte_texte:vue_valide(V).` ;
   - `options_valides/1` exige au plus une option `contexte`, et une seule dans deux cas exactement : si la politique
     demandée en déclare une, et seulement dans ce cas. Les deux erreurs, qui ne sont pas des replis :
     - une politique à contexte sans vue : `options_invalides`, motif `politique_sans_contexte(Nom)` ;
     - une vue sans politique qui l'emploie : `options_invalides`, motif `contexte_sans_usage` (« aucune option sans
       effet », PP § 13.3 n° 10).
   - `resoudre/6` et `solutions_classees_/6` appellent `poser_contexte(M, Opts)` à côté de `poser_preference/2`. Il
     pose `M:contexte(Vue)` ou `M:contexte(aucun)`. Le prédicat `contexte/1` s'ajoute à `predicats/1`.
   - `candidats_d_atome/5`, dans la seule branche « politique autre que `historique`, atome hors `nom` », forme le
     terme de contexte, une fois par appel :

     ```prolog
     M:langues(LT, LQ), M:contexte(C),
     ( C == aucun -> Ctx = ctx(LT, LQ) ; Ctx = ctx(LT, LQ, [texte(C)]) ),
     ... preference:cle_candidat(Pol, Ctx, Cand, C0) ...        % le même et unique point d'appel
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
   n'appelle ni `satisfaction`, ni `appui/6`, ni `compter/1`. Elle n'a aucun effet de bord, aucun mémo en particulier :
   le seul mémo est celui du noyau (§ 3.6).
7. **Fonction du candidat et du document.** Pour un même document, la clé est une fonction de `(Nom, Candidat)` seuls :
   la vue est fixe. Pour une politique qui déclare un contexte, une vue absente est une **erreur**,
   `politique_sans_contexte(Nom)`. La clé ne se calcule jamais sans elle.

### 3.5 La politique `rang_traduction_lesk`, version 1

```
cle_candidat(rang_traduction_lesk, Ctx, Cand, k(B, Lk))
  B   la clé de rang_traduction_cumule v1 pour (Ctx, Cand), calculée par LE MÊME prédicat (cle_b2/3, partagé par les deux
      clauses ; jamais une recopie)
  Lk  - lien non lexical (cle, alias, egal) :                lesk(0, 0)
      - lien lexical, Ap = appui(_, _, P, Lien), (W, S0) :
          Cible = le lemme W en minuscules (string_lower/2), converti en atome
          I     = la phrase de P dans Vue.Passages ; P absent : erreur contexte_passage_inconnu(P)
          Sig   = la réunion ordonnée des signatures signature_lesk(LT, Cat, Cle, S0, Sg) pour chaque Cle de
                  cles_du_lemme(W) (k/cles.pl) qui en a une ; aucune : erreur signature_absente(LT, Cat, W, S0)
          Lk    = contexte_lesk:cle_lesk(Cible, LemmesDeI, Texte, Sig, idf_lesk(LT), Lk)
```

- **L'ordre réalisé.** `(L, k(B, Lk), Hs, Ap-Ai2)` égale `(L, B, Lk, Hs, Ap-Ai2)` lexicographiquement. Lesk ne
  départage donc que les candidats de même L et de même clé B2 : c'est la composition (B2, Lesk) de la mesure,
  restreinte à L égal.
- **Une signature vide n'est pas une signature absente.** L'index enregistre pour chaque sens de K une signature,
  vide s'il le faut : sens AAT, sens ouvert sans définition, ou glose vide. La raison de l'absence est dans l'index.
  Un sens vide a le score 0, comme dans la mesure. Un sens **absent** de l'index est une erreur : l'index est complet
  sur les faits `sens/4` du K qu'il déclare (§ 5.2).
- **Pas de repli.** Il n'y a ni clé par défaut, ni « historique si l'index manque ». L'abstention de Lesk (scores nuls
  partout) est une valeur, non une erreur : elle laisse l'ordre de B2, puis l'ordre historique.
- **Les langues.** La version 1 applique Lesk dans les deux langues, comme la mesure. En anglais son effet attendu est
  presque nul : 1 tête changée sur 373. Son coût avec mémo est négligeable (§ 6). Le restreindre au français serait une
  version 1 *différente* de la composition mesurée. Ce choix est noté, non retenu.
- **La version** passe à 2 dès que change l'un de ces éléments : la clé B2, la définition de la vue, celle des
  signatures (bases, voisins, liaison DBnary, normalisation), la formule de l'idf, le retrait de la cible, l'ordre de
  composition, la portée ou le traitement des absences.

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
  (§ 3.8). L'appel `preference:cle_candidat/4` y figure une seule fois, dans la branche « absent du mémo ».
- Le mémo vit et meurt avec le module temporaire du document. Il ne sert à aucun autre document.

**La correction** est le lemme M (§ 4.3) : avec ou sans mémo, `candidats_d_atome/5` rend la même liste. Un test le
vérifie (§ 7.1, T-C3).

**Le mémo vaut aussi pour `rang_traduction_cumule`.** Ses résultats ne changent pas, son temps seulement. Comme toute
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
- **`preparer_politique/3`** devient `preparer_politique/4`. Le nouvel argument est l'identité du K chargé : le
  sha256 de `k.pl` et l'empreinte de son manifeste. Pour `contexte(…)`, elle prépare `rangs_sens` comme aujourd'hui, puis
  `signatures_lesk` (§ 5.2). Elle compare l'identité du K et celle de l'analyseur (`udpipe:configuration/1`) à celles
  de l'index. Elle lève une erreur sinon. L'arité 3 disparaît, puisqu'il n'y a qu'un appelant, la commande ;
  `test_preference.pl` est à adapter en conséquence (§ 3.8).
- **La commande** accepte `--preference rang_traduction_lesk`. Avec `OEDIPAMAAS_ANALYSEUR=stanza`, cette politique est
  une erreur d'usage, code 2 : ses signatures sont lemmatisées par UDPipe.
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
2. Nouveau test, `contexte_lesk_n_importe_aucun_module_du_depot` : les imports internes au dépôt de `contexte_lesk.pl`
   sont `[]` (il n'importe que des bibliothèques). La pureté de la clé reste ainsi transitive.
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

`test_preference.pl` (tests de l'implémentation, non du contrat) suit le passage de `preparer_politique/3` à `/4`. Ce
changement est décidé ici.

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
- **H3 (fonction fixe).** Pour un document, la clé est une fonction de `(Pol, Cand)`. Elle est totale, déterministe et
  close (contrat 1, 2, 7). Le contexte est posé avant le calcul et ne change pas ; il est donc le même pour
  `certifiable/5` et `preuve/6`.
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

**Ce que cela dit de (B2, Lesk).** Sa clé `k(B, Lk)` remplit H1 à H4. H1, H2 et H4 tiennent par construction du noyau,
H3 par le contrat et par le mémo (lemme M). Le théorème C s'applique. En calcul complet, ses conclusions sont celles de
`historique` et de `rang_traduction_cumule`.

**Ce que le théorème ne couvre pas, au niveau du codage.** Les statuts de code (`etabli`, `conditionnel`) demandent en
plus que le vérificateur accepte chaque preuve rendue. Une politique rend des combinaisons que `historique` ne rend pas.
Que le vérificateur accepte toute combinaison compatible est **observé** (PP, T6), non démontré. Un rejet serait une
divergence latente entre le moteur et le vérificateur, et non un effet de la politique : escalade (PP § 6.4).

### 4.3 Le mémo est transparent

**Lemme M.** Sous H3, `candidats_d_atome/5` avec le mémo des clés rend la même liste que sans le mémo.

*Preuve.*
- Le mémo est propre au document (`M`) et sa clé est `k(Pol, Cand)`.
- Une valeur n'y est insérée qu'après les contrôles (une solution, close). C'est donc l'unique valeur de la fonction
  en `(Pol, Cand)` pour ce document.
- Une lecture rend cette valeur, qui est celle qu'un nouveau calcul rendrait (H3).
- Les listes `Ks0`, donc `Ks` puis `Cs`, sont identiques.
- Le mémo n'appelle ni `appui/6` ni `compter/1`, et n'est lu par aucun autre prédicat. ∎

Si H3 était violée, par une clé qui dépendrait d'un état extérieur, le mémo figerait la première valeur. L'ordre en
changerait, pas l'ensemble, et le théorème C tiendrait encore par l'étape 1, qui ne demande que la permutation. La
cohérence entre `certifiable` et `preuve` serait même **renforcée** : les deux liraient la même valeur.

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
| E10 ordre des essais | un autre témoin en tête, donc d'autres préfixes essayés par `choix_conjoint`, qui n'est pas interruptible par l'échéance (Q10) | comme E1 de PP |

Un document que ni le délai ni la garde n'interrompent, sous aucune des politiques comparées, a les mêmes statuts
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
     (PP, proposition 4).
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

---

## 5. La reproductibilité

### 5.1 Le déterminisme

| source possible de variation | traitement |
|---|---|
| l'ordre des mots, des phrases, des assertions | la vue n'est faite que d'ensembles ordonnés (`sort/2`) et d'une table triée ; le score est une somme sur une intersection d'ensembles |
| l'ordre des documents du lot | la vue d'un document ne lit que son analyse, et l'analyse d'un texte ne dépend pas du lot (`test_lecture_independante.pl`) |
| les flottants | aucun à l'exécution : les idf sont des **entiers** calculés à la construction de l'index (`idf_micro/3`, arrondi de 10⁶ × ln((N+1)/(df+1))) et lus tels quels ; les scores sont des sommes d'entiers |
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
les faits `sens/4` de ce K, et le constructeur le vérifie. Une signature absente à l'exécution est donc une erreur,
non une valeur.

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
| **avec le mémo des clés** (une clé par candidat distinct) | 0,13 s (+1 %) | 0,32 s | 0,03 s | ≈ 2,4 min ; ≈ 0,6 min |
| borne basse, non retenue : une clé par couple (passage, sens) | 17 ms | 61 ms | 8 ms | ≈ 22 s ; ≈ 9 s |

- **Par occurrence** (projection SEL) : environ 0,6 ms, soit 0,6 s pour 1 000 occurrences.
- « 1 000 annotations » s'entend ici de 1 000 documents codés. Les moyennes sont celles des 20 documents par langue :
  73 608 candidats et 394 couples en français, 23 261 et 159 en anglais.
- Sans mémo, la politique ne tient pas dans le délai de production : 14,8 s de plus pour le document le plus lourd,
  sous un délai de 30 s. **Le mémo est requis** (§ 3.6).
- Avec le mémo, chaque rangement fait encore une recherche dans le trie, soit 57 000 recherches par document français
  médian. Leur coût dépend de la taille du terme candidat. Il n'est pas mesuré ; à 1 ou 2 µs la recherche, il
  ajouterait de 0,06 à 0,11 s. M5 le mesure.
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
désactivé. Les seules modifications de tests existants sont celles du § 3.8.

### 7.1 Les tests

- **T-C1 (équivalence des conclusions, calcul complet).** Sous `budget(inf)` et sans échéance, on compare `historique`,
  `rang_traduction_cumule` et `rang_traduction_lesk` deux à deux. Les jeux :
  - les 72 cas de tranche 1 ;
  - le générateur (`t_gen.pl`), y compris le générateur sensible de G1 ;
  - les cas aléatoires de l'oracle ;
  - **un banc existant au niveau de la commande** : les 200 textes de `c5_suivante/p_reel/entrees_C.jsonl`, avec
    `--budget` très grand et `--delai-ms` assez grand pour qu'aucun document ne soit interrompu.

  Les critères :
  - même statut, même projection, mêmes `Cmin`, `NCmin` et `Fmin` ;
  - au niveau de la commande, mêmes codes (notation, `exploitabilite`, `complet`), mêmes `ecartes`, même
    `diagnostic.sans_suffisante` ;
  - toute preuve est acceptée par le vérificateur.

  Δ|Hs|, Δ des témoins et Δ des natures sont **enregistrés** : ce sont des mesures, pas des échecs. Un écart de
  conclusion est une **escalade**, jamais une correction du test.
- **T-C2 (budget).** Pour des budgets de 1 au budget suffisant : mêmes statuts, mêmes projections, et même compteur
  `M:compteur/1` en fin de requête sous les trois politiques (§ 4.4).
- **T-C3 (mémo).** `memo(oui)` et `memo(non)` rendent les mêmes listes `Cs` à chaque appel, les mêmes preuves et les
  mêmes statuts, sous `rang_traduction_lesk` et `rang_traduction_cumule` (lemme M). Contrôle positif : un mémo
  volontairement faussé, dans le test seulement, change l'ordre sans changer l'ensemble (étape 1 du théorème C).
- **T-C4 (G1).** Les tests de `test_preference_g1.pl` sont rejoués avec `rang_traduction_lesk` : jamais appelée pour un
  atome `nom`.
- **T-C5 (fidélité F1).** Sur les occurrences des tirages 1 et 2 du jeu SEL (données de développement, déjà
  consommées : ce test ne mesure rien, il contrôle), la clé `k(B, Lk)` calculée par le code de production est comparée
  à celle de la mesure (`b2_puis_lesk`). Le code de production comprend l'index de production, la vue construite
  depuis l'analyse de la commande et la recherche par `cles_du_lemme/2`. Le critère est l'**identité des groupes, par
  occurrence**.
  - Tout écart est listé avec sa cause : segmentation `--immediate`, analyse syntaxique, texte de figure ou texte SEL,
    clés de K, cible.
  - On ne corrige ni la mesure ni le test pour l'effacer.
  - S'il reste des écarts, la question de savoir si H1 se transfère à la définition de production est **remontée à
    l'orchestrateur**.
- **T-C6 (déterminisme).**
  - Deux exécutions identiques donnent les mêmes lignes, hors temps.
  - Permuter l'ordre des documents du lot, ou des assertions du graphe, ne change ni les clés ni les preuves.
  - Renommer les identifiants de passage (par une bijection appliquée au graphe et à la vue) ne change aucune clé.
  - Ajouter au texte une phrase dont aucun lemme n'est dans une signature ne change aucune clé.
- **T-C7 (contrat et erreurs).** Chaque cas lève une erreur nommée, sans repli :
  - une politique à contexte sans vue ;
  - une vue sans politique à contexte ;
  - un passage inconnu ;
  - une signature absente ;
  - un index absent ou périmé ;
  - un index d'un autre K ;
  - un index d'un autre analyseur ;
  - Stanza demandé avec cette politique ;
  - une vue mal formée.
- **T-C8 (statique).** Le § 3.8, extensions comprises.
- **T-C9 (T1 étendu).** Sous `historique` et sous `rang_traduction_cumule`, la suite plunit et les oracles passent
  sans modification. Les sorties de la commande sur un lot de référence sont identiques octet pour octet à celles de
  `main`, hors `versions.regles` et `couts_ms`. Aucune vue n'est construite, comme le contrôle une enveloppe de test sur
  `contexte_texte:vue/3`.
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
    liste des documents ;
  - **M3** : Δ|Hs|, hausses et baisses séparées, changements de nature, témoins départagés par Lesk, par l'ordre
    historique, et témoins sans signature ;
  - **M5** : le temps par document (raisonnement, vérification, total ; p50, p90, max), le temps et la mémoire du
    chargement de l'index, le taux de succès du mémo, les documents `incomplet` et `delai_depasse`, par politique,
    sur la même machine, le même jour, en ordre alterné ;
  - **A0** : avant tout, la fréquence réelle des ex æquo de B2 dans le moteur. C'est le compte du § 6.2, refait sous
    `rang_traduction_cumule` avec l'index des rangs : les groupes de même (L, B2) à au moins deux sens. Si A0 est
    presque nul sur la population, X7.10 n'a pas d'objet et on s'arrête là.
- Les résultats défavorables sont gardés et rapportés tels quels.
- L'adoption comme défaut reste une décision de la propriétaire (Q9), sur ces mesures.

---

## 8. L'arbitrage

**Les critères** (orientations du 24/12, PRI-24, registre § XX) : un arbitrage de la propriétaire n'est sollicité que si
la décision engage une orientation scientifique, une garantie logique, une question méthodologique substantielle ou
une dépense.

| critère | engagé ? | pourquoi |
|---|---|---|
| garantie logique | **non** | le théorème C (avec G1) et le lemme M couvrent l'interface 2 ; aucun invariant de sûreté, aucune décision G1/F-19/F-26 n'est touchée ; l'extension du contexte était prévue par la conception approuvée (PP § 4.4 : « une nouvelle version de l'interface ; elle ne change aucune politique existante ») |
| orientation scientifique | **non** | SEN-24 nomme Lesk étendu ; PRINCIPES § 3.2 prévoit qu'une préférence « sert à la sélection des sens (Lesk étendu) » et n'entre jamais dans ce qui est certifié ; le défaut reste `historique` |
| question méthodologique | **oui** | le gain établi (+4,6) est une espérance sur les ordres compatibles, hors moteur, sur des jugements de modèle ; départagé comme le ferait le moteur, il vaut +3,6 [−0,7 ; +7,7] ; l'effet sur les preuves (X7.10) n'est pas mesuré et peut être mesuré **sans** modifier le noyau, par un rejeu en mémoire (PP § 2.4) |
| dépense | **oui, modérée** | voir ci-dessous |

La dépense comprend :
- la construction de l'index (environ 40 min) et sa conservation ;
- la reconstruction et la recette de toutes les bases, toutes périmées ;
- une revue Opus ciblée du noyau ;
- surtout, l'annotation double à l'aveugle de X7.10.

**La question à la propriétaire.** Faut-il modifier le noyau pour transmettre le contexte du texte, et brancher (B2,
Lesk) comme politique de production facultative, avant d'avoir mesuré son effet sur les preuves du moteur ?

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
  PP § 2.4. Aucun fichier du noyau n'est modifié. Le branchement (A) n'a lieu que si X7.10 est retenue.
  - *Pour :* pas de modification du noyau ni de reconstruction des bases sans effet démontré, ce que F-19 demande déjà
    pour les seconds parcours.
  - *Contre :* les effets sous délai (M2, M5) ne se mesurent qu'approximativement. Le code du rejeu est en partie
    refait au branchement : il faudra montrer que le rejeu et le code branché donnent les mêmes clés (T-C5 étendu).
- **(C) Brancher l'interface seule, enregistrer la politique en test.** Le noyau transmet le contexte et garde le mémo
  (§ 3.3, § 3.6). `rang_traduction_lesk` n'est enregistrée que dans les tests et dans un module de mesure, pas au
  registre de production. Elle y entre si X7.10 est retenue (une ligne et un test, § 3.7).
  - *Pour :* X7.10 se mesure dans le vrai noyau, sans politique de production non éprouvée.
  - *Contre :* la reconstruction des bases et la revue Opus sont dépensées avant le résultat. La commande ne peut pas
    servir la politique hors des tests, puisque le registre est figé.

Toutes les options gardent `historique` par défaut. L'adoption comme défaut reste Q9.

Il y a deux points connexes. Ils relèvent de l'orchestrateur, sauf avis contraire de la propriétaire :
- la dérogation `index_perime`, refusée pour un autre K ou un autre analyseur (§ 5.2) ;
- les seuils de X7.10 (§ 7.2).

---

## 9. Ce qui reste ouvert, et les doutes

1. **La fidélité** de la définition de production à la mesure (T-C5) n'est pas établie. Les écarts possibles sont la
   segmentation, la clé du mot, la cible et le texte de figure. Tant qu'elle ne l'est pas, H1 ne vaut que pour la
   définition mesurée.
2. **Le nombre de candidats distincts** par document, qui fixe le coût avec mémo, vient de deux exécutions
   instrumentées sur 40 documents, avec 5 documents français interrompus (§ 6.2). Le coût des recherches dans le mémo
   n'est pas mesuré. M5 refait les deux mesures sans instrumentation.
3. **La taille de l'index** et son temps de chargement sont estimés, non mesurés.
4. **La liaison des définitions DBnary aux synsets** est un choix d'implémentation de la mesure, « à relire »
   (`SEL_X7_3_X7_4.md`, § 2.2). L'index de production en hérite.
5. **Q10** (`choix_conjoint` non interruptible par l'échéance) reste ouverte. Le risque ne grandit pas avec Lesk, qui
   ne change que l'ordre et non la taille du parcours, mais il demeure.
6. **Le rapport des concurrentes** (Q5 (b)) n'est pas fait.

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
| `SHA256SUMS` | les sommes des fichiers ci-dessus |

Les sorties complètes du moteur des deux exécutions instrumentées (250 Mo chacune) et la copie de travail de
`base_ref_2412b` ont été supprimées après le calcul des comptes. Elles se refont avec les scripts et les entrées
ci-dessus.
