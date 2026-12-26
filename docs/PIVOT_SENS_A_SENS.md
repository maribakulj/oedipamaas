# Le pivot de traduction : un sens vers un sens (règle `pivot_sens_a_sens_0_2`, 25/12)

Statut : spécification 0.2 (précisions 0.2.1), écrite avant l'implémentation et avant la mesure ; adoptée le 25/12 avec la sortie à deux rangs (§ 4). Elle répond à la première correction de
l'analyse des 160 codes faux de l'étape 0 (`docs/mesures/CAUSES_FAUX_ETAPE0_2512.md` de la PR 127, § 3 et § 4). Elle est employée en production
avec la sortie à deux rangs (§ 4).

## 1. Le défaut de la règle 0.1

La règle `pivot_traduction_anglaise_0_1` (`oedipamaas/k/transformer.pl`, `alignements_dbnary/4`) aligne une entrée
nominale française de DBnary sur **chaque** synset nominal de WordNet dont un lemme a la clé d'**une quelconque** de ses
traductions anglaises. Elle ne lit ni le sens français auquel la traduction est attachée (`dbnary:isTranslationOf` vers
un `ws_`, lien que l'importeur garde déjà dans l'attribut `sens` de la traduction), ni le choix entre les synsets d'une
traduction polysémique. Un mot français reçoit ainsi tous les sens de la forme anglaise : sur le K du 19/12, 61 427
couples (entrée, synset), pour 12 619 entrées.

Deux pas sont confondus (même constat que `docs/ATTESTATION_ACCORD.md`, § 2.3) :
1. l'équivalence de traduction entre un **sens** français et une forme anglaise W, que le Wiktionnaire écrit quand la
   traduction est attachée à un sens ;
2. le rattachement de W à **un** synset, que la forme seule ne fixe pas quand W est polysémique.

## 2. La règle 0.2

Principe : **une traduction relie un sens à un sens, pas une forme à toutes les formes.** Un synset n'est donné au
premier rang à une entrée française que s'il est déterminé, sans choix, pour un de ses sens.

Pour chaque entrée nominale française E de DBnary et chaque sens S de E (`ws_`), soit Ks l'ensemble des clés des formes
anglaises des traductions de E attachées à S. Le résultat est `accord:determination(Ks, Inventaire, R)`, la même
détermination que la règle d'accord (`oedipamaas/k/accord.pl`), sur l'inventaire nominal de WordNet que la règle 0.1
emploie déjà :

- `determine(C, J)` : W n'a qu'un synset (`mono(W)`), ou deux formes distinctes n'ont qu'un synset commun
  (`convergence(A, B)`). Le couple (E, C) est au **rang 1**.
- `divergence(D)` ou `indetermine` : aucun synset n'est au rang 1 pour S.

Tout couple (E, C) de la règle 0.1 qui n'est au rang 1 pour aucun sens de E est au **rang 2**. Les traductions sans
sens attaché ne donnent jamais de rang 1.

**Précision 0.2.2 (26/12, avant l'implémentation) : l'inventaire de référence de la détermination.** Sous 0.2 et 0.2.1,
l'inventaire passé à `accord:determination/3` est celui des synsets nominaux **présents dans K**. Quand K est un extrait
(`perimetre_restreint`, par graines), un lemme W peut n'y avoir qu'un synset alors que WordNet lui en donne plusieurs :
`mono(W)` repose alors sur une clôture tacite de l'inventaire anglais, que la décision Q-C (A) interdit (319 des 3 533
couples nominaux de rang 1 du K de production sont dans ce cas ; `/mnt/project-files/rattachement_2612/`,
`resultats/controle_perimetre.json`). La règle `pivot_sens_a_sens_0_2_2` précise :

- **L'inventaire de référence** est l'inventaire nominal **complet** de la ressource WordNet déclarée par la
  configuration (le fichier lu, toutes ses entrées nominales, sans la sélection par graines ni aucun autre filtre de
  périmètre) : pour chaque clé de lemme, l'ensemble de tous ses synsets nominaux. `mono(W)` et `convergence(A, B)` se
  calculent sur cet inventaire.
- **Un synset déterminé hors de K** ne donne aucun couple : le rang ne porte que sur les couples de la règle 0.1, qui
  sont dans K.
- **Rien n'est effacé.** Un couple que 0.2.1 mettait au rang 1 et que 0.2.2 n'y met plus passe au rang 2 (statut
  `rang_inferieur` en `cache`, marqué `rang_relation(R, 2)` en `visible_marque`), comme tout couple de rang 2.
- **Ce qui change, exactement (I8 bis, corrigé le 26/12 avant l'implémentation).** La première rédaction affirmait
  rang 1 (0.2.2) ⊆ rang 1 (0.2.1). C'est faux, et deux agents l'ont montré séparément d'après la seule définition :
  retirer l'une de deux déterminations divergentes en laisse une, unique. Exemple : un sens traduit par w1 et w2 ;
  l'extrait donne mono(w1) = C1 et mono(w2) = C3, donc `divergence([C1, C3])` ; WordNet complet donne à w1 un second
  synset, donc `determine(C3, mono(w2))`. **On garde la définition** (décision d'orchestration : aucune clôture tacite de
  l'anglais, dans un sens comme dans l'autre ; le couple gagné n'était au rang 2 qu'à cause d'une détermination que
  l'inventaire complet réfute). La propriété vérifiée est donc, sens par sens :
  - un couple (E, C) qui **quitte** le rang 1 : pour chaque sens S qui le déterminait sous 0.2.1, ou bien C n'est plus
    déterminé pour S (sa justification est réfutée sur l'inventaire complet), ou bien l'inventaire complet apporte pour S
    une autre détermination, nécessairement hors de K, qui crée une divergence (exemple réel : « adjudant », où
    mono(warrant officer) reste vrai mais deux autres traductions désignent des synsets hors de K ; corrigé le 26/12,
    seconde fois, avant l'implémentation finale ; la première phrase, « toutes ses justifications réfutées », était
    fausse) ;
  - un couple qui **entre** au rang 1 avait, sous 0.2.1, `divergence(D)` avec C ∈ D, et **toutes** les déterminations
    de D ∖ {C} sont réfutées sur l'inventaire complet ;
  - toute justification d'un couple de rang 1 est retrouvée par `accord:determination/3` sur l'inventaire complet.
  Sur le K Iconclass de passe 1 construit avec la règle (mêmes entrées que la référence 0.2, 61 427 couples) : 315
  couples quittent le rang 1, 31 y entrent, 302 déterminations tombent hors de K (3 572 → 3 288). Un premier
  diagnostic, sur un autre K reconstruit (61 174 couples), donnait 319, 30 et 325 (3 533 → 3 244).
- **La sortie.** `sortie_noyau.pl` et `outils/sortie/fusion_rangs.pl` reconnaissent `pivot_sens_a_sens_0_2_2` comme
  une règle à deux rangs, exactement comme `pivot_sens_a_sens_0_2` (même méthode de rang 2, `pivot_forme_seule_0_2`) ;
  la fusion exige la même règle dans les deux passes. Les méthodes des relations ne changent pas de nom
  (`pivot_sens_a_sens_0_2`, `pivot_forme_seule_0_2`) : seule la valeur de `regle_pivot_dbnary` change.
- **Manifeste.** Le manifeste nomme la règle et l'empreinte du fichier WordNet dont l'inventaire de référence est tiré
  (déjà présente dans `fichier/5`). Avec un K non restreint, 0.2.2 et 0.2.1 donnent le même K, au nom de règle près.
- **Hors de cette précision.** La règle d'accord (`outils/k/attester_accord.pl`) emploie aussi `determination/3` sur
  l'inventaire de K : le même défaut y est probable ; il est noté, non corrigé ici.

## 3. Qualifier sans retirer

- **Rang 1.** L'alignement porte `alignement_automatique(pivot_sens_a_sens_0_2)`, le statut `proposee`, et dans sa
  liste `Via` les seules traductions attachées à un sens qui le détermine, suivies du terme `determination(S, J)` de
  chacun de ces sens (précision 0.2.1, ci-dessous). Il donne une relation de
  lexicalisation et entre dans les votes, comme un alignement de la règle 0.1 aujourd'hui.
- **Rang 2.** L'alignement est **gardé dans K** comme fait `alignement/10`, avec la méthode
  `alignement_automatique(pivot_forme_seule_0_2)`, le statut `rang_inferieur`, et dans `Via` ses traductions. Il ne donne
  **ni relation de lexicalisation ni vote** : le noyau ne le voit pas par `sens/4`. Rien n'est effacé, la provenance
  reste, et le K que construit la règle 0.1 sur les mêmes entrées donne la vue où les couples de rang 2 sont visibles.
- **Aucune clôture.** Retirer un sens de la vue ne déclare rien d'exhaustif : l'inventaire français reste non clos
  (Q-C, option A du 25/12), et le noyau ne peut rien exclure de l'absence d'un sens de rang 2.
- **Rien n'est certifié par cette règle.** Un sens de rang 1 reste une relation `proposee`, qui ne fonde qu'une
  hypothèse `connaissance_non_attestee`. La mesure du 25/12 (`docs/mesures/MESURE_ACCORD_2512.md`) montre que
  `mono(W)` donne encore 6,5 % d'inclusions et 12,5 % de non-équivalences, puisque WordNet n'est pas clos.

**Précisions 0.2.1 (25/12, avant toute mesure de codes, sur les questions de l'implémentation).**
- `Via` au rang 1 ne cite pas les traductions d'un sens qui ne détermine pas le synset. Le compilateur tient pour couverts
  les sens des traductions citées : citer toutes les traductions du couple ferait passer pour couvert par ce synset un
  sens qui ne le désigne pas (593 sens sur le K du 19/12). Ces sens restent ouverts (`ouvert(ws)`), ce qui ne clôt rien.
  Limite déclarée : une traduction attachée à la fois à un sens qui détermine le synset et à un sens qui ne le détermine
  pas reste citée, sinon la justification du premier ne se retrouverait plus (I3). Sur le K du 19/12, 529 des 593 sens
  redeviennent ouverts, et 64 restent comptés comme couverts sans déterminer le synset (39 traductions, 29 couples). Ne
  les rouvrir demanderait que le compilateur ne couvre que les sens nommés par `determination/2`, ce qui n'est pas fait.
- Un jugement qui désigne une lexicalisation DBnary de rang 2 ne trouve pas de relation : la violation `INV-J1`
  existante est gardée, sans repli. *(Remplacé par la précision 0.3.2 : c'est désormais une erreur de configuration.)* Les configurations Iconclass n'ont aucun jugement. Rétablir une relation par un
  jugement serait une décision distincte, non prise ici.
- Les outils qui lisent `alignement/10` pour d'autres fins ignorent le statut `rang_inferieur` et ne prennent dans `Via`
  que des traductions.
- Une traduction monosémique d'un sens détermine son synset même si une autre traduction du même sens, polysémique, n'a
  pas ce synset : c'est la lecture de `accord:determination/3`. Deux déterminations différentes pour un même sens donnent
  une divergence, et aucun rang 1.

## 3 bis. Rang 2 visible et marqué (précision 0.3, 25/12, avant l'implémentation)

Pour que la sortie rende les codes de rang 2 sans les mêler au rang 1 (`docs/mesures/MESURE_PIVOT_2512.md`, « Ce que
deviennent les codes de rang 2 »), une seconde option, valable seulement avec la règle 0.2 :
`config(pivot_rang_2, R2)`, R2 ∈ {`cache` (défaut : le comportement du § 3), `visible_marque`}. Toute autre valeur, ou
`visible_marque` avec la règle 0.1, est une erreur de configuration.

Avec `visible_marque` :
- **Les alignements de rang 2** gardent la méthode `alignement_automatique(pivot_forme_seule_0_2)`, mais reçoivent le
  statut `proposee`, une relation de lexicalisation et des votes, comme un alignement de la règle 0.1. Le noyau les voit
  donc, avec l'hypothèse ordinaire `connaissance_non_attestee`.
- **Le marquage.** K contient un fait `rang_relation(IdRelation, 2)` pour chaque relation de lexicalisation de rang 2,
  et pour elles seules. Une relation sans ce fait est de rang 1. Le module de connaissances l'expose par
  `connaissances_k:rang_relation/2`. Le noyau et le vérificateur ne le lisent pas : seule la sortie le lit.
- **Le rang d'un fait.** Un fait visible (un sens) est de rang 2 si et seulement si **toutes** les relations que cite
  la provenance de son fondement (`prov_k(Items, _)`) sont de rang 2. Un sens que porte aussi WOLF, ou une entrée de
  rang 1, est de rang 1. La sortie doit appliquer ce rang par fait, pas « dès qu'une relation de rang 2 est citée ».

Invariants supplémentaires :
- **I8, vue de la règle 0.1.** Les faits visibles du noyau (`sens/4`, avec la nature de leur fondement) sont les mêmes
  qu'avec la règle 0.1 sur les mêmes entrées. Seuls changent l'identité et la méthode des relations de rang 2.
- **I9, vue de l'état B.** Les faits de rang 1 (au sens ci-dessus) sont exactement les faits visibles avec
  `pivot_rang_2 = cache`.
- **I10, marquage exact.** `rang_relation(R, 2)` existe si et seulement si R est la relation d'un alignement
  `pivot_forme_seule_0_2`.

**Précision 0.3.1 (25/12, après l'implémentation, avant toute mesure de codes).** I8 et I9 portent sur les **sens de
concept**. Pris aussi sur les sens ouverts (`ouvert(ws)`), ils seraient incompatibles entre eux. En `cache`, un sens
couvert seulement par des couples de rang 2 est ouvert, alors qu'il est couvert avec la règle 0.1 et en
`visible_marque`. Inversement, 0.2.1 rouvre des sens que la 0.1 couvrait. Sur le K du 19/12, 4 sens ouverts sont en
`visible_marque` sans l'être avec la 0.1 (I8), et 7 049 sont en `cache` sans l'être en `visible_marque` (I9). Un sens
ouvert ne cite aucune relation et n'a aucun pas d'inclusion, donc il ne porte aucun code par inclusion. **Il est de rang
1 par convention** : « toutes ses relations sont de rang 2 » serait vrai à vide, et la règle de rang ne s'applique qu'aux
faits dont la provenance cite au moins une relation. Le contrôle décisif reste celui de la sortie : les codes de rang 1
marqués sont égaux aux codes de l'état B.

Résultats sur le K du 19/12 (`visible_marque`) : 57 855 relations de rang 2 ; 200 639 sens de concept visibles, dont
164 783 de rang 1, exactement ceux de `cache` (I9), et 35 856 de rang 2 ; 21 103 sens portés à la fois par une relation
de rang 1 et par une de rang 2, donc de rang 1. Les sens de concept sont ceux de la 0.1 (I8).

**Précision 0.3.2 (25/12, avant l'implémentation).** Avec la règle 0.2, dans les deux modes, un jugement de la
configuration qui désigne une lexicalisation DBnary dont le couple est de rang 2 est une **erreur de configuration**
(code 2, avant l’écriture de tout K, après les importations, avec le couple et le jugement nommés). Elle remplace l'`INV-J1` de `cache` et
l'attestation silencieuse de `visible_marque`. La raison : un jugement peut rendre un fait contesté, et un fait contesté
cite aussi la relation rejetée qui le contredit. Un fait pourrait alors être de rang 1 dans la vue marquée tout en
étant invisible dans l'état B (revue du fil du banc, `/mnt/project-files/revues_2512/rangs/REVUE_REVISION5.md`). Juger
un couple de rang 2 demande d'abord de décider ce que ce jugement change au rang, ce qui n'est pas fait ici. Aucune
configuration Iconclass n'a de jugement.
Lectures fixées avec l'implémentation : l'erreur vaut pour tout jugement de la configuration, quel que soit son statut
ou son périmètre, et pour les sélecteurs `lexicalisation(dbnary_fr, E, C)` et `rel(Id)` qui portent l'identifiant de la
relation de rang 2 (y compris en `cache`). Aucun `k.pl`, manifeste ni rapport de violations n'est écrit. Un `rel(Id)` qui
porte l'identifiant que la règle 0.1 donnerait au couple ne désigne aucune relation d'un K 0.2 : il reste une `INV-J1`.

## 4. Choix de la règle

`config(regle_pivot_dbnary, R)` dans la configuration de K, avec R = `pivot_traduction_anglaise_0_1` (défaut, le
comportement actuel, octet pour octet) ou `pivot_sens_a_sens_0_2`, ou `pivot_sens_a_sens_0_2_2` (précision 0.2.2, inventaire de référence complet ; à
mesurer avant tout changement de production). Le manifeste de K nomme la règle employée.

**Adoption (25/12).** La mesure (`docs/mesures/MESURE_PIVOT_2512.md`) satisfait le critère figé. Le contrôle réel des
deux rangs (fil du banc, `/mnt/project-files/rangs_2512/controle_reel/RESULTATS_CONTROLE_RANGS_2512.md`) donne un rang 1
égal à l'état B sur 399 documents sur 400 (le seul écart vient d'un document interrompu par le délai dans la mesure de
B) et un rang 2 égal à A − B (39 688 codes). La production emploie donc deux configurations :
`oedipamaas/k/configs/iconclass_04.pl` (règle 0.2, `cache` : passe 1) et `iconclass_04_marque.pl` (règle 0.2,
`visible_marque` : passe 2), fusionnées par la sortie à deux rangs (protocole de sortie 1.8). **Ces configurations ne
s'emploient qu'avec cette sortie** : la passe 1 seule ferait disparaître les codes de rang 2. Pour revenir à l'état
antérieur, on remet `pivot_traduction_anglaise_0_1` dans `iconclass_04.pl` et on n'emploie pas la passe 2. Le défaut du
code reste la règle 0.1. Coût : environ 4,4 fois l'état B seul, ou 2,2 fois l'état A.

**Adoption de 0.2.2 (26/12).** Les deux configurations de production passent à `pivot_sens_a_sens_0_2_2`. Le motif est
de principe : retirer une clôture tacite de l'inventaire anglais (décision Q-C (A)), non un gain mesuré. La mesure du
fil du banc (`/mnt/project-files/pivot_022_2612/mesure_banc_2612/MESURE_PIVOT_022_2612.md`, plan fixé avant, sans
critère d'adoption) ne montre qu'un code faux évité et aucun code juste perdu ; l'échantillon français est petit, et
l'effet n'est pas borné au-delà des textes mesurés. Pour revenir à 0.2, on remet `pivot_sens_a_sens_0_2` dans les deux
configurations ; la fusion exige la même règle dans les deux passes.

## 5. Invariants (contrôlés par les tests)

- **I1, inclusion.** L'ensemble des couples (E, C) de rang 1 est inclus dans celui de la règle 0.1 sur les mêmes
  entrées.
- **I2, partition.** Rang 1 ∪ rang 2 = règle 0.1, et rang 1 ∩ rang 2 = ∅, couple par couple.
- **I3, détermination.** Chaque couple de rang 1 a au moins une justification `mono` ou `convergence`, que
  `accord:determination/3` retrouve sur les traductions citées. Une traduction sans sens n'en justifie aucun.
- **I4, défaut inchangé.** Sans l'option, ou avec la règle 0.1, la sortie de `transformer/3` est identique, terme pour
  terme, à celle d'avant la modification.
- **I5, autres ressources.** WOLF, WordNet, AAT et les autres langues ne changent pas. L'anglais du noyau ne change pas.
- **I6, aucune exhaustivité** n'est produite par la règle.
- **I7, déterminisme.** Deux constructions sur les mêmes entrées donnent les mêmes octets.

## 6. Ordre de grandeur (diagnostic sur le K du 19/12, avant toute mesure de codes)

Sur les 61 427 couples de la règle 0.1, la règle 0.2 en met **3 572** au rang 1 (3 117 entrées sur 12 619). À titre de
comparaison, la seule attache au sens, sans détermination, en garderait 37 758 : elle ne règle pas la polysémie de la
forme anglaise. Des 51 193 traductions anglaises lues, 22 481 n'ont pas de sens attaché. Le script de ce diagnostic est
archivé avec le protocole.

## 7. Limites

- La détermination dépend de l'inventaire de WordNet, qui n'est pas clos : `mono(W)` peut manquer un sens de W.
- Les sens français que WOLF n'a pas et que seule une traduction polysémique donnait passent au rang 2. La mesure dit
  combien de codes justes passent ainsi au rang 2.
- Le Wiktionnaire attache imparfaitement les traductions aux sens. Une attache fausse au bon mot reste possible.
