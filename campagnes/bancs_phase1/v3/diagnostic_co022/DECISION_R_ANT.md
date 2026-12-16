# R-ANT : l'événement antérieur (décision de l'orchestrateur, 07/12)

Source : diagnostic `LISEZMOI.md` du même dossier (§ 4.1 pour l'énoncé, § 4.2 pour les options, § 6 pour les tests). Cette page fixe les
options retenues. Elles sont toutes du côté sûr : la règle ne fait que retirer des conclusions, elle n'en ajoute aucune, et elle ne nie rien.

## Options retenues

- **D1 (a), marqueurs explicites seulement.** Un événement est antérieur si son verbe T est un participe passé actif sous l'un de ces marqueurs :
  - en : l'auxiliaire `having` (forme non finie) ou `had` (plus-que-parfait) ;
  - fr : `ayant` + participe, l'infinitif passé (`avoir` + participe à l'infinitif, dont « après avoir dansé »), le plus-que-parfait (`avait`, `avaient`… + participe), le passé antérieur (`eut` + participe) ;
  - en et fr : T est le verbe d'une subordonnée introduite par `after` / `après` (`après que`), sauf si T est un présent fini (D6, ci-dessous).

  Exclus du premier pas :
  - le parfait présent actif (`has`/`have` + VBN, `a`/`ont` + participe) hors subordonnée `after`/`après` : une décision ultérieure, quand un cas le demandera ;
  - tout passif parfait (`has been V-ed`, `a été V-é`, `ayant été V-é`) ;
  - tout `être` + participe en français (D5) ;
  - le participe présent, le présent et le futur.

  « After Nicodemus has drawn the nail » est marqué par la subordonnée `after`.
- **D2 (i).** L'événement n'est pas présent, sans autre effet : pas de `portee histoire`, et la continuité des participants est inchangée.
- **D3-b.** Nouvelle valeur de modalité `anterieur` dans le vocabulaire fermé : `oedipamaas/socle/assertions.pl`, `docs/ASSERTIONS.md`, la validation des assertions.
  - Le noyau ne compte un événement que si sa modalité est `affirme` ; il ne compte donc pas un événement `anterieur`, sans aucune modification du noyau.
  - Glose : « événement dit antérieur au moment figuré par la grammaire du texte (participe composé, plus-que-parfait, subordonnée d'antériorité) ; ni affirmé au moment figuré, ni nié ».
  - Remplaçable plus tard, sans perte, par `ancrage(V, accompli)`.
- **E2, le monde ouvert.** L'antériorité ne nie jamais : polarité `pos`, aucune assertion négative, aucun appui négatif. Statut visé : `inconnue`, jamais `ecartee`.
- **E3, aucun héritage.** La modalité `anterieur` ne se transmet pas aux dépendants : `modalite_jeton/3` ne la fait pas hériter.
- **E4, priorité.** Une modalité déjà autre qu'`affirme` est conservée ; `anterieur` ne remplace qu'`affirme`.
- **E5, E6.** Les entités et les noms gardent leurs qualificatifs ; un autre événement de même lemme, non marqué, reste présent.
- **E7.** La définition n'est pas relue par la règle : `requetes_iconclass` ignore les qualificatifs.
- **D6.** `after` / `après` + présent fini n'est pas marqué (narration continue possible). C'est une question ouverte pour la propriétaire.
- **Tous genres.** La règle s'applique aux genres `description`, `cartel`, `notice` et `savant`, avec ou sans `OEDIPAMAAS_REFONTE`.

## Défaut annexe à corriger dans le même lot

`oedipamaas/socle/mondes.pl:262` : `memberchk(V-MV, VMs), V == A` ne requalifie que le premier événement du texte. Le comportement attendu est que chaque événement soit requalifié selon sa propre entrée.

## Question laissée à la propriétaire, sans rien modifier

La référence de développement dit `ecartee` pour co-022#0 et sa-015#2 ; les cas disent `inconnue`. R-ANT donne `inconnue`, conformément à D3 du 29/11. La référence n'est pas modifiée.

## Effet attendu sur le banc de développement

Prototype, mesure indicative, sans valeur de test :
- co-022#0 et sa-015#2 passent à `inconnue` en c2 à c5 ;
- mn-012#3 passe à `inconnue` en c1, c2 et c5 ;
- aucun `ecartee` ; aucun autre changement attendu.

## Précisions de l'orchestrateur (07/12, après les tests de spécification)

1. **Événement marqué et nié.** La polarité est conservée ; la modalité `affirme` devient `anterieur` (E4 ne protège que les modalités autres qu'`affirme` ; la négation est une polarité, pas une modalité). Le noyau ne compte une négation d'événement que si sa modalité est `affirme` : rien de plus n'est conclu.
2. **`after` / `après` + prétérit ou passé simple** (« After Nicodemus drew the nail ») : marqué. Le marqueur est la subordonnée ; D6 n'exclut que le présent fini.
3. **Passif parfait sous `after` / `après`** (« after the nail had been drawn ») : marqué par la subordonnée. L'exclusion du passif parfait vaut hors de ces subordonnées.
4. **`after` + présent progressif fini** (« after she is dancing ») : présent fini, donc non marqué (D6).
5. **REFONTE, genres autres que `description`.** R-ANT ne touche pas à la portée. Une portée `histoire` déjà posée par `mondes.pl` est conservée, et les deux coexistent.
6. **`have` à l'infinitif** (« may have danced ») : la modalité existante (`possible`) est conservée (E4). Un `have` infinitif sans modalité préalable n'est pas un marqueur de D1 (a).

Vérification du point 1. Dans le noyau 0.4, `satisfaction.pl:185-186` (`qualifie/5`) exige `modalite(A, affirme)` pour les appuis positifs comme négatifs : un événement nié et `anterieur` ne fonde donc aucune négation.

En revanche, `assertions:contredit/2`, employé par `projection.pl` et par `raisonnement.pl` (T1/T2, gelé), ne regarde pas la modalité. Ce défaut est antérieur : il touche déjà `ancien`, `possible` et les autres modalités. R-ANT ne modifie pas ce chemin gelé.

Ce point est à inscrire dans le bilan. Ce n'est pas une correction de ce lot.

## E7 corrigé (décision de l'orchestrateur, 07/12, après l'escalade de l'implémentation)

La prémisse E7, selon laquelle la définition ne serait pas relue, était fausse. `requetes_iconclass.pl:281-282` (`raison/5`) écrit `construction_modale(M)` pour toute modalité autre qu'`affirme` dans la portée d'une définition. Un libellé qui contient un événement antérieur devient donc `partielle` (ou `non_prise_en_charge`).

**Décision : option (B).** On garde ce mécanisme tel quel ; on n'ajoute pas d'exception pour `anterieur`.

Raisons :
- Une condition `evenement` simple ne dit pas l'antériorité du libellé (« Chosroes II, having refused baptism, is executed ») : elle exigerait un refus *figuré*, ce que le libellé ne dit pas.
- Marquer la définition comme partielle est le mécanisme déjà prévu pour toute modalité que le langage de requête ne rend pas (`ancien`, `possible`…), et il est du côté sûr.
- L'option (A), une exception, garderait une condition plus forte que le libellé, et l'asymétrie avec le texte produirait des omissions silencieuses.

Effet estimé par l'implémentation : 326 couples (notation, langue) de `requetes_index` touchés. Il sera mesuré exactement à la reconstruction de la chaîne, avant la fusion, puis inscrit au bilan comme une perte de couverture assumée. La cible reste `ancrage/2` (D3-bis), qui rendra ces définitions exprimables.

## Après la revue ciblée (REVUE_R_ANT.md) : décisions de l'orchestrateur, 07/12

**R1. L'invariant, option (a).** L'en-tête « la règle ne fait que retirer des conclusions » est remplacé par l'invariant exact : **R-ANT ne crée aucun appui ; elle retire du moment figuré les appuis, positifs comme négatifs, des événements que le texte dit antérieurs.** Le statut peut donc changer de `contradictoire` vers un autre statut. Les deux contre-exemples de la revue sont des lectures correctes :
- CE-A, « The woman, not having danced, dances » : `etablie`. Ne pas avoir dansé avant ne contredit pas danser au moment figuré.
- CE-B, « After the woman danced, she does not dance and she sings » : `ecartee`. La négation est celle du texte au moment figuré, non celle de la règle.

L'ancien `contradictoire` confondait deux moments. E2 reste vrai : la règle ne produit aucune négation. Ces deux cas deviennent des tests, et le bilan les mentionne.

**R2. Les précisions 3 et 4 sont à appliquer telles qu'écrites :**
- le passif parfait sous `after` / `après` est marqué ;
- tout présent fini sous `after` / `après` n'est pas marqué, qu'il soit simple, progressif (« is dancing ») ou passif (« is drawn »).

**R3. Le plus-que-parfait progressif** (« had been dancing ») est marqué par `had`, sous `after` ou non ; ce n'est pas un passif.

**R4. La coordination.** Un verbe conjoint (`conj`) qui n'a ni auxiliaire propre ni sujet propre partage le groupe verbal de sa tête, donc sa marque :
- « having danced and sung », « après avoir dansé et chanté », « After Nicodemus drew the nail and lowered the body » : les deux conjoints sont marqués ;
- un conjoint qui a son propre sujet ou son propre auxiliaire est lu pour lui-même.

Ce n'est pas un héritage au sens d'E3, qui vise les dépendants (`advcl`, `obj`, `obl`, `xcomp`, `ccomp`).

**R5. Hors périmètre, au bilan.** « Salome had danced. » (proposition principale lue comme propriété) n'entre pas dans R-ANT.

**R6. L'oracle.** `anterieur` est ajouté au tuple `MODALITES` de `tests/oracle/oracle_noyau.py`, d'après la spécification du vocabulaire (D3-b), non d'après une sortie. Le changement des tirages des générateurs est noté.

`outils/graphes/valider_annotations.py` (la référence d'annotation) reste inchangé. Permettre `anterieur` aux annotateurs serait une décision sur le langage de référence, qui exprime déjà l'ancrage. Elle est notée pour le bilan.

**R7. La documentation.** `docs/ASSERTIONS.md` reprend E7 (B), avec le statut effectif `non_prise_en_charge`, et l'invariant R1.

## Précisions validées à l'implémentation (07/12)

- **R4.** Le conjoint ne partage la marque de sa tête que s'il a la même forme verbale (`VerbForm`) et le même temps (`Tense`), quand les deux sont renseignés. Sinon, une principale rattachée par `conj` à un participe antérieur (« Salome, having danced, receives ») serait marquée à tort.
- **« Après qu'il est arrivé ».** Être + participe sous `après` n'est pas marqué (D5). C'est le côté le moins sûr, et c'est assumé ; le cas est noté au bilan.
- **« After N drew the nail and Joseph lowered the body ».** Le conjoint a son propre sujet : il est lu pour lui-même (R4). Le cas n'est pas testé, faute de décision sur le rattachement de la seconde proposition.
- **Un événement nié seul, sans événement positif.** Le noyau donne `inconnue`, non `ecartee` : c'est le comportement existant, inchangé par R-ANT. Seul CE-B est fixé à `ecartee`.
