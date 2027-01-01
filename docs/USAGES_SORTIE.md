# Les usages de la sortie : certifiés, à appui lexical direct, exploratoires (protocoles 1.2 à 1.7)

Statut : spécification approuvée le 14/12 (point 3 de la séquence du 14/12 ; étude `etude_selectivite_c5`, règle b2),
terminologie arrêtée par la propriétaire le 14/12.
Version expérimentale, non qualifiée pour la production.

## 1. Objet et invariant

La sortie du moteur range chaque code dans un **usage**. L'usage est un classement de présentation : il dit à quel
emploi un code se prête, d'après sa forme. **Il n'est jamais un statut de vérité.**

**Deux sorties** (étape 0 de la V1, 24/12). La **sortie certifiée** est l'ensemble des codes d'usage `certifie`
(⇔ `exploitable`, règle 1 du § 3) ; elle s'obtient avec l'option existante `usages: ["certifie"]` (aucune option ni aucun
champ nouveau). Les **propositions** sont tous les autres codes rendus (`appui_lexical_direct`, `exploratoire`,
`hors_usage`) : accessibles, sans garantie. Toute mesure de précision de la V1 porte sur la sortie certifiée ; une mesure
des propositions le dit. Au départ, la sortie certifiée est vide : c'est un résultat attendu.

- Le statut du code (`satisfaction.statut`), ses preuves, ses hypothèses et son exploitabilité ne changent pas. L'usage
  se lit dans ces champs ; il ne les modifie pas.
- Un code `appui_lexical_direct` reste conditionnel, avec toutes ses hypothèses. L'appui lexical direct est une propriété
  de forme de la preuve : ce n'est ni une présomption de validité sémantique, ni une pertinence en contexte. Le mot
  « plausible » est réservé à une future méthode de sélection contextuelle, évaluée indépendamment.
- La vue (c) n'est jamais le seul accès aux conclusions. Par défaut, les quatre classes sont écrites. `exploratoire`
  garde les conclusions qui reposent sur une inférence sémantique au-delà des mots du texte (inclusion, sens d'un autre
  mot), et aucun réglage par défaut ne les retire.
- Aucun usage ne promeut un code vers `exploitable: true`. Aucun ne masque une hypothèse.
- Trois raisons d'inexploitabilité s'ajoutent à celles de l'exploitabilité (arbitrages de la propriétaire du 19/12, Q-A2, Q-A4, et du 20/12, QB5-1 (a)) ;
  elles viennent après « K d'essai » et « hypothèse non attestée », dans l'ordre : **« alias réfuté »** (C_E, ci-dessous), « clôture postulée »,
  « K en mode attestees_seules… », et le code reste rendu en entier :
  - **« alias réfuté »** (C_E ; décision de la propriétaire du 20/12, registre de décisions, section XIV) : un code `etabli` **sans hypothèse** dont K porte des alias
    réfutés (un fait `alias(A, B)` non certain dont les extrémités sont certainement distinctes ; les alias certains ne sont jamais réfutés) et pour
    lequel aucune preuve rendue n'a été observée tenir sans eux. **Seule la forme 1 établit, pour les preuves rendues, une dépendance** ; les formes 2 et
    3 sont des qualifications prudentes (rejet pour un autre motif ; vérification incomplète). Le code reste accessible, entier ; il n'est pas `certifie` :
    il est inexploitable pour produire des données d'entraînement fiables. Le critère est C_E : le vérificateur accepte la preuve sous K et la rejette
    sous K⁻ (K privé de ses alias réfutés, mêmes autres connaissances) pour la seule raison `incompatibilites` (INC-5 ou INC-6). La commande rend
    donc, pour chaque preuve rendue sans hypothèse et acceptée sous K, quand K a des alias réfutés, un second verdict du vérificateur indépendant sous K⁻ (aucune quatrième écriture d'INC-5 ni d'INC-6 ;
    aucun changement du noyau) ; il n'est pas écrit dans la sortie, seule la raison l'est. Aucun champ nouveau : la raison est une chaîne libre
    (comme `postulat(P)`) ; le protocole reste 1.3. Trois formes, selon ce que la vérification sous K⁻ a observé (R : voir plus bas) :
    1. **« alias réfuté : aucune des N preuves rendues ne tient sans les alias réfutés (preuve indépendante non observée ; énumération des preuves non
       exhaustive : son absence n'est pas établie) ; alias réfutés : R »** : toutes les N preuves rendues sont rejetées sous K⁻, chacune pour la seule
       raison `incompatibilites` ;
    2. **« alias réfuté : rejet sans les alias réfutés pour un autre motif (M) ; alias réfutés : R »** : une preuve rendue est rejetée sous K⁻ pour une
       autre raison (M, les raisons du vérificateur). Ce cas n'est pas attendu (une preuve établie n'emploie un alias non certain que dans une lecture
       d'INC-5 ou d'INC-6) ; il est nommé, jamais une erreur ni un repli silencieux ;
    3. **« alias réfuté : vérification sans les alias réfutés incomplète (k sur N preuves examinées) ; alias réfutés : R »** : au moins une preuve sans
       verdict sous K⁻ (échéance passée : on ne commence plus de vérification, un appel commencé n'est jamais interrompu), ou aucun verdict sous K⁻.
    Si une preuve rendue est acceptée sous K⁻ (**preuve indépendante observée**), le code garde l'exploitabilité que donnent les autres règles. **L'unité
    est le code, non la preuve** : si une preuve rendue tient sous K⁻, le code reste exploitable même si une autre preuve rendue du même code ne tient que
    par un alias réfuté ; la sortie ne marque pas cette autre preuve (aucun champ par preuve : le protocole reste 1.3). Sur un K valide (INV-K1) sans alias réfuté, la garde
    est sans effet ni coût et la sortie est identique octet pour octet. Un K invalide (par exemple un `alias/2` sans fondement) lève son erreur
    en calculant les alias réfutés, comme pour toute K invalide : le document est en erreur, aucun code n'est rendu exploitable, aucun repli. Un
    `alias/2` (et l'interface) importé par K d'un autre module est traité comme défini dans K, comme le voient le noyau et le vérificateur ; seul
    l'héritage de `user` ou de `system` (K simulé des tests de la traduction) est exclu.
    R, la liste des alias réfutés **pertinents** : ceux dont une extrémité est dans la composante d'alias quelconques (K complet) d'un identifiant
    candidat d'une preuve rendue du code (sur-approximation des candidats d'INC-5 et d'INC-6) ; triés, **sans troncature** : la relation en cause est
    toujours visible. Si cet ensemble est vide alors que K a des alias réfutés, R est la liste de tous les alias réfutés de K
    et le texte se termine par « (liste non restreinte) ». Cela n'arrive pas pour la forme 1 (la relation en cause est toujours dans l'ensemble
    pertinent). Cela arrive pour un code sans rapport avec les alias réfutés dont les verdicts sous K⁻ manquent (échéance passée, erreur sous K⁻,
    appelant en `reglage/3` ou `/4`) : R est alors sans borne et le code est inexploitable (prudence). Chaque élément : `alias(A,B) [fondement F] réfuté par distincts(A',B',Src) [fondement F']`,
    F et F' étant les fondements de K, provenance comprise.
    **Ce que la raison n'affirme pas :** elle ne dit pas que toutes les preuves possibles sont contaminées, mais que **parmi les preuves rendues**
    aucune indépendante n'a été observée ; l'énumération des preuves n'est pas exhaustive, l'absence d'une preuve indépendante n'est pas établie (aucune
    « preuve d'absence » : elle demanderait de rejouer la satisfaction sous K⁻, hors périmètre). Elle ne couvre que les codes `etabli` sans hypothèse
    (lot 1) : les codes sous hypothèses sont déjà inexploitables et ne sont pas qualifiés (lot 2 : diagnostic seulement, pas de garantie étendue).
    **Limite (déclarée) : elle ne couvre que le déblocage par une arête réfutée.** Un chemin d'alias réfuté sans arête réfutée (p ~ m ~ q avec
    `distincts(p, q)`, K = K⁻ : forme X1) n'est pas vu, même quand il donne une conclusion à vérité vide ; ni un tel chemin resté dans K⁻ à côté d'une
    arête réfutée (forme X2, K ≠ K⁻) : la garde y observe une preuve « indépendante » et le code reste exploitable. Ces formes sont mesurées (famille F8i,
    outil `outils/diagnostic_b5`) ; leur garde en production relève d'une décision de la propriétaire (`docs/NOYAU_0_4.md`, § 6 ; registre, section XIV).
    Les garanties supposent des désignations attestées (limite G-3 : les désignations non attestées ne sont pas prises en charge par la garde).
  - **« clôture postulée »** (Q-A4 (a)) : une preuve du code emploie un `exhaustif(_)` (de désignation ou lexical) fondé par un postulat. Le code
    reste accessible mais n'est pas `certifie` : il est inexploitable pour produire des données d'entraînement fiables. Les postulats
    d'inclusion, de `distincts` et d'`alias` n'y comptent pas. Conséquence : avec l'adaptateur historique et `--k-convention d30`, dont les
    clôtures sont déclarées par le postulat `convention:d30_inventaire_clos`, **aucun code n'est exploitable** ;
  - **« K en mode attestees_seules : information incertaine masquée (vérification en mode complet requise) »** (Q-A2 (a), R2-3) : un code tiré
    d'un K en `attestees_seules` peut devoir sa force au masquage d'une information incertaine pertinente ; la vérification
    complémentaire est le calcul sur la vue `complet`. Un K sans mode déclaré (adaptateur historique) n'est pas concerné.
  Comme `certifie` ⇔ `exploitable`, un code `etabli` dans l'un de ces cas n'est jamais `certifie` ; il est classé selon
  les règles suivantes du § 3 (`appui_lexical_direct` si sa preuve est de classe `mot_egal_type` et sa requête
  `compilee`, sinon `exploratoire`).
- La précision des usages n'est pas mesurée par cette spécification. La mesure de précision du codage libre
  (`precision_codage_libre/`, strates S1 = appui lexical direct et S2 = les autres) la donnera.

## 2. Le lien lexical d'un appui, d'une preuve, d'un code

Un **appui lexical** est un jugement `j(C, A, appui(_, _, _, Lien))` d'une preuve `preuve(_, Vs, _, _, Js, _)` dont le
lien est :
- `chemin(W, Ch)`, la lecture supposée (R2), qui a pour chaîne `Ch` ;
- ou `couverture(W, S0, Chs)` (R1), qui a pour chaîne l'unique élément de `Chs` dont la tête est le sens témoin `S0`.
  S'il n'y en a pas exactement un, c'est une erreur (`domain_error`), jamais un repli.

Les autres liens (`cle/1`, `alias/2`, `egal`, `negation/6`, `contrainte/1`) ne sont pas lexicaux. Ils n'entrent pas dans
la classe.

La classe d'un appui lexical, où `T` est le type de l'atome (`type(_, T)`, `genre(T)`, `propriete(_, T)`,
`evenement(_, T)`, `relation(_, T, _)`) et `langues(LT, LQ)` sont les langues de la preuve :

| classe | condition |
|---|---|
| `mot_egal_type` | la chaîne a un seul nœud (aucun pas d'inclusion), `LT == LQ` et `W == T` (le même atome) |
| `direct` | la chaîne a un seul nœud, sans être `mot_egal_type` |
| `inclusion` | la chaîne a deux nœuds ou plus |

La classe d'une **preuve** est la pire de ses appuis lexicaux, dans l'ordre `mot_egal_type` > `direct` > `inclusion`.
Une preuve sans appui lexical est de classe `mot_egal_type`, comme dans l'étude, où la règle b2 vaut sur une liste
vide. Ce cas est compté et déclaré à la mesure. Il est aussi déclaré dans la sortie (amendement du 14/12, après revue) :
la `raison` d'un usage `appui_lexical_direct` le dit quand aucune preuve acceptée du code n'a d'appui lexical (par exemple
une preuve par la seule clé d'un nom), et le manifeste du lot compte ces codes.

La classe d'un **code** est la meilleure de ses preuves que le vérificateur a acceptées (`verificateur: "accepte"`).
Elle vaut `null` si le code n'a aucune preuve acceptée.

Remarques :
- Une homographie entre langues n'est jamais une identité : `LT \== LQ` exclut `mot_egal_type`. C'est la décision du
  06/12 : pas de polysémie par homographie interlinguale.
- Ce sont les définitions de l'étude (`etude_selectivite_c5/scripts/construire_conclusions.py` et `analyser.py`, règles
  b1 et b2). Tout écart de mesure avec l'étude s'explique ; aucune définition ne s'ajuste aux sorties.

## 3. L'usage d'un code

Les règles s'appliquent dans l'ordre ; la première qui vaut donne l'usage.

1. **`certifie`** : `exploitabilite.exploitable` est vrai.
2. **`appui_lexical_direct`** : le statut est `etabli` ou `conditionnel`, le code est complet (`complet: true`), sa classe est
   `mot_egal_type` **et sa requête est compilée** (`compilation.statut == "compilee"` ; étape 0 de la V1, 24/12 : une
   définition partielle ne certifie rien). La `raison` le dit (« définition compilée »).
3. **`exploratoire`** : le statut est `etabli`, `conditionnel`, `etablissable` ou `candidat`, et le code a au moins une
   preuve acceptée. Un code dont la requête est `partielle` ou `non_prise_en_charge` est donc au mieux `exploratoire` ; quand
   c'est la seule condition de la règle 2 qui lui manque, la `raison` le dit : « définition partielle (compilation
   partielle) » ou « compilation non_prise_en_charge ». Si, de plus, aucune preuve acceptée de ce code n'a d'appui lexical,
   la `raison` garde la mention « aucune preuve acceptée n'a d'appui lexical » (§ 2).
4. **`hors_usage`** : tous les autres codes. C'est le cas de `rejete_par_le_verificateur`, `incomplet`,
   `suffisante_ecartee`, `contradictoire`, `non_certifie`, `suffisante_mal_formee`, et des codes sans preuve acceptée.

L'application est totale. Un statut absent de ces listes, ou un statut de compilation inconnu, lève une erreur
(`domain_error`) : les listes des statuts du protocole sont fermées. Aucun statut, preuve, hypothèse ni exploitabilité ne
change, et aucun code n'est retiré.

### La règle 5 : les deux rangs (protocole 1.7, 25/12)

**Entrée venant de K.** K peut publier `rang_relation(R, 2)`, où `R` est l'identifiant atomique d'une relation, tel qu'il
apparaît sous la forme `rel(R)` dans les provenances `prov_k(Liste, _)`. Aucun autre rang n'est publié : une relation sans
ce fait est de rang 1 ; un autre rang publié, pour n'importe quelle relation, citée par une preuve ou non, est une erreur
dès le premier document (`domain_error(rang_de_relation_publie, R-Rangs)` ; tout le prédicat est lu une fois par processus
et par version de K). Un K qui ne définit pas `rang_relation/2` ne publie aucune relation de second rang, et la sortie
l'écrit : `versions.k_rangs` vaut `"publies"` si K définit le prédicat (même sans aucun fait), `"absents"` sinon.
« Définir » suit la règle de C_E : un prédicat que K définit lui-même ou qu'il importe d'un autre module est celui de K,
même si `user` l'importe depuis K ; seul l'héritage de `user` ou de `system` ne compte pas (limite : un K qui importerait
explicitement un prédicat que `user` importe aussi, du même module, est tenu pour héritier). La même règle vaut pour
`manifeste/1` et donc pour `versions.second_rang`.

**`k_rangs` ne dit pas que K est marqué.** Depuis la PR 130, le module `connaissances_k` exporte `rang_relation/2` : tout K
compilé que charge la commande publie `"publies"`, quelles que soient sa règle de pivot et sa date de construction (un K
antérieur au marquage compris). `"absents"` ne reste que pour l'adaptateur historique et l'absence de K. La règle de pivot
et le sort du rang 2 d'un K se lisent dans son manifeste (§ 3 bis).

- **Rang d'une preuve** (`rang` sur chaque preuve) : 2 si au moins une de ses hypothèses est de rang 2 ; 1 sinon. Une
  hypothèse de provenance `prov_k(L, _)` est de rang 2 si `L` cite au moins un `rel(R)` et que **tous** les `rel(R)` qu'elle
  cite sont de second rang (rang du fait, `docs/PIVOT_SENS_A_SENS.md`, § 3 bis) ; les autres éléments de `L` sont ignorés,
  et un fait sans relation citée est de rang 1. Seules comptent les hypothèses de la preuve elle-même.
- **Rang d'un code** (`usage.rang`) : 1 si au moins une preuve **acceptée par le vérificateur** est de rang 1, ou si le code
  n'a aucune preuve acceptée ; 2 si toutes ses preuves acceptées (au moins une) sont de rang 2. Cette définition vaut pour
  un passage unique ; dans un document fusionné (`versions.rangs` présent, § 3 bis), `usage.rang` est celui de la fusion.

La règle 5 s'applique après les règles 1 à 4, aux seuls codes de rang 2. Elle ne retire que les règles 1 et 2 :

5. Un code de rang 2 n'est ni `certifie` ni `appui_lexical_direct`. Il passe aux règles 3 et 4 comme les autres :
   - `exploratoire` s'il a une preuve acceptée et un statut de la règle 3 ; sa `raison` est « règle 5 : rang 2, seules des
     preuves de second rang », suivie, quand la règle 2 aurait valu, de la mention
     « ; aurait été appui_lexical_direct par la règle 2 : … » ;
   - `hors_usage` sinon, avec la raison de la règle 4.

- Un code de rang 2 avec `exploitable: true` viole `certifie` ⇔ `exploitable` : c'est une erreur, jamais une classe choisie.
- Pour un code de rang 1, les règles 1 à 4 sont inchangées, raisons comprises.
- Aucun code n'est retiré ; aucun statut, preuve, hypothèse ni exploitabilité ne change.

**Limite (D1) : en un seul passage, le rang porte sur les preuves rendues.** Le noyau ne rend pas toutes les preuves
acceptables d'un code : pour une substitution, il garde une seule combinaison d'appuis (la première : le moins d'hypothèses,
puis l'ordre standard ; `oedipamaas/socle/satisfaction.pl`, `retenus_conjoints/8`, `once(choix_conjoint(...))`, vers les
lignes 1195-1197), et pour un sens témoin un seul chemin canonique (`chemin_canon/11`, même fichier, vers la ligne 462). Ce
choix ne regarde pas le rang. En un seul passage sur un K marqué, un code de rang 2 n'établit donc **pas** qu'aucune preuve
de rang 1 n'existe : une preuve de rang 1 peut avoir été écartée au profit d'une preuve de rang 2, et le code passe à tort
du rang 1 au rang 2. C'est pourquoi le rang est établi par construction, en deux passes (§ 3 bis). Le noyau n'est pas
modifié.

**Un seul passage sur un K marqué n'est pas un mode admis pour la certification.** En passage unique, la classe d'un code de
rang 1 peut venir d'une preuve de rang 2 (point D-J) : un jugement sur une relation de rang 2 peut rendre « mixte », donc de
rang 1, un fait que seule cette relation fait voir. Seul le document fusionné vaut (§ 3 bis).

## 3 bis. Les deux modes : une passe, ou deux passes fusionnées (protocole 1.8)

**Deux modes (arbitrage de la propriétaire du 26/12).**

- **Mode opérationnel, par défaut** : la passe 1 seule, c'est-à-dire la commande sur le K au rang 2 caché
  (`pivot_rang_2(cache)` ; en production `oedipamaas/k/configs/iconclass_04.pl`). Ni passe 2 ni fusion. La sortie le déclare :
  `versions.second_rang` vaut `"non_calcule"`.
- **Mode exploratoire** : la passe 1, la passe 2 sur le K marqué et la fusion (ci-dessous). La sortie fusionnée porte les codes
  des deux rangs et `versions.second_rang` vaut `"calcule"` (`"interrompu"` pour un document resté sans rang 2).

`versions.second_rang` (obligatoire en 1.8) se lit dans le manifeste du K chargé (`connaissances_k:manifeste/1`), jamais dans
une option de la ligne de commande :

| valeur | sens |
|---|---|
| `"non_calcule"` | la commande sur un K à la règle 0.2 (`pivot_sens_a_sens_0_2` ou `pivot_sens_a_sens_0_2_2`) et au `pivot_rang_2(cache)`, ou sans terme `pivot_rang_2` (K construit avant ce terme, où le second rang était caché) ; ou une fusion sans passe 2 |
| `"passage_unique"` | la commande sur un K à la règle 0.2 et `visible_marque` : une passe 2 avant fusion ; ce n'est pas un mode de certification |
| `"sans_objet"` | une autre règle de pivot (0.1 : tous les sens sont visibles, il n'y a pas de second rang à calculer), pas de terme `regle_pivot_dbnary` au manifeste, ou pas de K compilé (adaptateur historique, référence historique) |
| `"calcule"` | un document d'une fusion avec une passe 2, qui a reçu son rang 2 |
| `"interrompu"` | un document d'une fusion avec une passe 2 resté sans rang 2 : interrompu ou en erreur dans l'une des passes (`documents_sans_rang_2`) |

La valeur se lit sur les deux termes : `regle_pivot_dbnary` et `pivot_rang_2`. Le constructeur écrit `pivot_rang_2(cache)` pour
tout K sans l'option, règle 0.1 comprise : un tel K donne `"sans_objet"`. Une valeur inconnue d'un des deux termes, ou un terme
répété, est une erreur : il n'y a pas de repli.

Le validateur refuse `"calcule"` sur un document dont `erreur` ou `interruption` est non nulle, ou `complet` faux : un tel
document fusionné dit `"interrompu"`. Il ne voit que le document fusionné : pour un document propre en passe 1 et interrompu
en passe 2 seulement, seul le rapport de la fusion (`documents_sans_rang_2`) fait foi.

**Coût mesuré** (25/12, 400 textes de l'étape 0, 4 cœurs, 3 fils, délai 30 s ; `RESULTATS_CONTROLE_RANGS_2512.md`, protocole
1.7) : mode opérationnel (passe 1) 461 s ; mode exploratoire 1 838 s (passe 1 461 s, passe 2 880 s, fusion 497 s), soit 4,0 fois
le mode opérationnel. La construction des deux K a pris 762 s et 794 s ; le mode opérationnel n'a besoin que du premier.

**Les deux passes.**

- **Passe 1** : la commande sur le K où les sens de second rang ne sont pas visibles. Tous ses codes sont de rang 1 ; elle
  fait foi.
- **Passe 2** (facultative) : la commande sur le K marqué, où ces sens sont visibles et `rang_relation(R, 2)` publié. Ses
  codes absents de la passe 1 pour le même document sont de rang 2 ; ses codes présents dans la passe 1 sont ignorés.
- **Le rang est celui de la passe** : un code propre à la passe 2 est de rang 2, qu'il ait une preuve acceptée ou non.
  Sans preuve acceptée, il est `hors_usage` (règle 4) ; la fusion écrit alors `usage.rang = 2`, et son rapport le compte à
  part (`codes_rang_2_sans_preuve_acceptee`, compris dans `codes_rang_2`).
- **Fusion** (`outils/sortie/fusion_rangs.pl`, en Prolog) :

```
swipl outils/sortie/fusion_rangs.pl --passe1 S1.jsonl --k1 K1 [--passe2 S2.jsonl --k2 K2] --sortie F.jsonl --rapport R.json
```

`K1` et `K2` sont les dossiers de sortie de `oedipamaas/k/construire.pl` des K des deux passes ; `--k2` est obligatoire si et
seulement si `--passe2` est donné. La fusion lit le `manifeste.pl` de chaque dossier comme des termes, sans charger K. Le
rapport cite les deux manifestes (`manifestes` : `passe_1` et `passe_2`, chacun avec `chemin` et `empreinte_k` ; `passe_2`
vaut `null` sans seconde passe).

Pour chaque document, dans l'ordre de la passe 1 : les codes de la passe 1 dans leur ordre, puis les codes de rang 2 dans
l'ordre de la passe 2. Aucun code de la passe 1 n'est retiré ni modifié. Dans `versions.rangs`, `passe_1` et `passe_2` donnent la
version de K (empreinte comprise) de chaque passe, `passe_2` valant `null` sans seconde passe ; les autres champs de
`versions` (dont `k`, `k_mode`, `k_rangs`), `couts_ms`, `ecartes` et `diagnostic` sont ceux de la passe 1, hors
`versions.second_rang` : avec `--passe2`, `"calcule"` ou, pour un document resté sans rang 2, `"interrompu"` ;
`"non_calcule"` sans. Sans `--passe2`, la sortie est la passe 1, tous les codes de rang 1. La fusion n'écrit pas de manifeste.

**Deux comptes de nécessaires interrompues.** `interruption_diagnostique.necessaires_interrompues` reste celui de la passe 1
(codes non écrits compris). Les codes ajoutés au rang 2 dont la nécessaire est interrompue (`complet_diagnostic: false`)
sont comptés à part, dans `versions.rangs.necessaires_interrompues_rang_2` (0 quand il n'y en a pas, et sans passe 2).
`complet_diagnostic` et `interruption_diagnostique` du document suivent la somme des deux : quand seule la passe 2 en
apporte, `complet_diagnostic` vaut `false` et `interruption_diagnostique` a `necessaires_interrompues: 0` ; la `cause` est
celle de la passe 1 si elle en a une (`delai` l'emporte), celle de la passe 2 sinon. C'est la seule exception à « les autres
champs restent ceux de la passe 1 ». Une notation de `sans_suffisante` de la passe 1 ajoutée au rang 2 peut donc figurer dans
les deux comptes : leur somme n'est pas un nombre de codes distincts.

**Condition d'emploi.** La passe 1 est le K de règle 0.2 sans les sens de second rang ; la passe 2 est le même K marqué
(mêmes configuration, graines et commit, hors l'option de marquage). En production, les configurations des deux passes sont
`oedipamaas/k/configs/iconclass_04.pl` (règle 0.2, `cache`) pour la passe 1 et `oedipamaas/k/configs/iconclass_04_marque.pl`
(règle 0.2, `visible_marque`, même K nommé) pour la passe 2 ; elles sont apportées par la PR 133. Les manifestes contrôlent la
règle de pivot, le sort du rang 2, les entrées des deux K (ci-dessous), la cohérence de chaque manifeste avec son
`empreinte_k` et l'appartenance de chaque ligne à son K. **Ne sont pas contrôlés** : une différence entre les deux
configurations qui ne lit aucun fichier et ne change aucun terme comparé (`empreinte_configuration` diffère nécessairement et
le manifeste ne garde qu'elle) ; une falsification recalculée (les empreintes ne sont pas une authentification : un manifeste
réécrit avec sa nouvelle `empreinte_k`, accompagné de sorties dont `versions.k` est réécrit, ou sur lequel la commande a été
exécutée, est accepté) ; `k.pl`, que la fusion ne relit pas (la commande a contrôlé sa somme contre le manifeste au
chargement) ; le commit, au-delà de `empreinte_code`.

Contrôles, sans repli : une erreur nommée `fusion_rangs(…)`, code de sortie 1, rien n'est écrit (code 2 pour une erreur
d'usage ou un fichier illisible).

- Chaque ligne d'entrée est conforme au validateur, en 1.8, du noyau, et pas déjà fusionnée. Une passe n'est pas vide, ne
  répète pas un identifiant de document, et n'emploie qu'un K.
- Chaque ligne de la passe 1 a `versions.second_rang = "non_calcule"`, chaque ligne de la passe 2 `"passage_unique"` ; sinon
  erreur `second_rang_inattendu`. Ce contrôle vient après les autres, pour que chacun garde son erreur propre. Une passe 1 qui
  porte un rang 2 sous `"non_calcule"` est déjà refusée par le validateur (`ligne_non_conforme`).
- Le manifeste de chaque passe déclare, une seule fois chacun, `regle_pivot_dbnary(R)` avec R = `pivot_sens_a_sens_0_2` ou
  `pivot_sens_a_sens_0_2_2` (précision 0.2.2 de `PIVOT_SENS_A_SENS.md`, la même dans les deux passes, sinon
  `entrees_de_k_differentes`), le
  `pivot_rang_2` de sa passe (`cache` en passe 1, `visible_marque` en passe 2), `empreinte_k`, `k_nomme`, `mode` et `usage`.
  `versions.k` de chaque ligne de la passe est égal à la version de K recalculée de ces quatre derniers termes comme la
  commande la calcule (`version_de_k/6` : nom et périmètre du K nommé, mode, usage, `empreinte_k`), et non plus seulement
  porteur de « `empreinte(H)` ». Un terme absent (K antérieur aux rangs) ou répété, une autre valeur, une autre version, un
  manifeste absent ou mal formé : erreur nommée.
- `empreinte_k` est le dernier terme du manifeste et l'empreinte de tous les termes qui le précèdent (règle de pivot, sort du
  rang 2 et somme de `k.pl` compris). La fusion la recalcule par la fonction du chargeur
  (`connaissances_k:verifier_manifeste/1`, sans charger K) ; sinon erreur `manifeste_incoherent` : un manifeste de règle 0.1
  réécrit à la main en 0.2 est refusé. S'il est réécrit avec une empreinte recalculée, la version de K change, et les lignes
  produites avant ne la portent pas.
- Avec une passe 2, **les deux K ont les mêmes entrées** : les termes suivants des deux manifestes sont égaux, comparés comme
  des ensembles (ordre indifférent) : `empreinte_code`, `version_constructeur`, `version_specification`, `k_nomme`,
  `empreinte_jugements`, `mode`, `usage`, `ressource`, `licence`, `regle_passage`, `regle_statut`, `regle_exhaustivite`,
  `regle_pivot_dbnary`, `index`, `obligation`, `historique_aucun` et tous les `fichier` sauf celui de la configuration. Sinon
  `entrees_de_k_differentes(passe_1(Termes), passe_2(Termes))`, qui donne les termes propres à chaque passe pour le premier
  foncteur différent. Ne sont pas comparés : `comptes`, `anomalie`, `signalement`, `violations`, `sortie`,
  `hors_extraction`, `empreinte_k`, `empreinte_configuration`, `pivot_rang_2`.
  Le manifeste ne désigne pas le fichier de la configuration (la configuration et les jugements y sont deux `fichier` de la
  ressource `redaction`). Les deux configurations diffèrent nécessairement, leur `pivot_rang_2` étant différent : la
  configuration est le fichier de rédaction propre à sa passe. Il est admis au plus un fichier de rédaction propre à chaque
  passe, et autant des deux côtés ; au-delà, un autre fichier (les jugements) diffère et la fusion s'arrête.
- Chaque passe a `versions.k_rangs = "publies"`, la passe 1 comprise quand elle est seule. Ce contrôle ne refuse que
  l'adaptateur historique (§ 3 : tout K compilé publie) ; ce sont les manifestes qui distinguent les passes.
- Avec une passe 2 : le même `versions.k_mode` dans les deux passes, et deux K de versions (empreinte comprise)
  différentes.
- Mêmes code, base et réglages hors K : `protocole`, `raisonneur`, `qualification` et `versions` hors `k`, `k_mode`,
  `k_rangs`, `second_rang`, `langues`. Le commit n'est pas écrit dans la sortie : `versions.moteur`, `noyau` et `regles` (l'empreinte des
  sources exécutées) en tiennent lieu.
- Même corpus : mêmes identifiants de document ; pour un document sans erreur des deux côtés, mêmes langue, genre, ancrage,
  mode strict, déclaration et figure.
- Avec une passe 2, aucune des deux sorties n'est filtrée par l'option `usages` (un code omis de la passe 1 passerait pour
  absent).
- Tout code de la passe 1 est de rang 1, et toute preuve de la passe 1, acceptée ou non, est de rang 1 : preuves des codes
  et `diagnostic.preuves_avant_interruption`. Une seule preuve de rang 2 montre qu'une relation de second rang y est visible.
- Tout code ajouté depuis la passe 2 qui a au moins une preuve acceptée y a `usage.rang = 2` ; sinon erreur
  `code_absent_de_la_passe_1_sans_usage_rang_2`.
- Chaque document fusionné passe le validateur 1.8.

Un document interrompu (`interruption` non nulle) ou en erreur dans l'une des passes garde les seuls codes de la passe 1 ;
le rapport le liste (`documents_sans_rang_2`, avec la passe et le motif). Une nécessaire interrompue
(`complet_diagnostic: false`) n'est pas une interruption : les codes ajoutés la gardent, et le document fusionné la compte
(second compte, ci-dessus).

**Limites.**

- **`diagnostic.sans_suffisante`, `ecartes` et les autres champs du document restent ceux de la passe 1** : une notation de
  `sans_suffisante` peut figurer parmi les codes de rang 2.
- Une sortie réelle pèse quelques mégaoctets par document : la fusion lit les deux passes deux fois (les contrôles, puis
  un document à la fois) et ne garde pas les sorties en mémoire. Les entrées sont donc des fichiers (pas un tube).

## 3 ter. Les trois catégories de codes (protocole 1.10, 31/12)

Chaque code porte `categorie: {classe, raison, strate}`. C'est un calcul de présentation (`oedipamaas/socle/categories.pl`) : il ne
modifie aucun autre champ. Règles, dans l'ordre :

1. `etabli` : usage `certifie` **et** fidélité des versions linguistiques établie (VER-26). `strate: null`.
2. `conditionnel_qualifie` : statut `conditionnel` ; code et document complets ; rang 1 ; compilation `compilee` sans note renforcée ;
   famille justifiée (régime d'identité compris) ; K hors usage « tests », sans clôture postulée ni masquage ; fidélité établie ; au
   moins une preuve acceptée, **de rang 1 elle-même**, dont l'ensemble des natures d'hypothèse est **exactement** celui d'une strate
   qualifiée et qui est dans le régime d'identité. `strate` : son identifiant (le plus petit s'il y en a plusieurs).
3. `exploratoire_non_qualifie` : tout autre code qui propose quelque chose ; `raison` dit la première condition manquante de la règle 2
   (ou de la règle 1 pour un statut `etabli`).
4. `hors_categorie` : usage `hors_usage`, aucune proposition.

Seule la classe `etabli` compte pour J1, J2 et V1. Un `conditionnel_qualifie` n'est jamais `exploitable` ni `certifie`.

Sous une approbation `classes_distinctes`, un code n'est `etabli`, exploitable ou `certifie` que s'il le serait à la fois sur toutes ses
preuves et sur ses seules preuves du régime d'identité : une preuve hors régime ne rachète rien (`docs/INTEGRATION_NOYAU.md`, « Protocole 1.10 »). Une famille dont la signature porte deux
événements dans une même sélection n'est pas approuvable.

**Fidélité des versions.** Une seule source : la règle du statut (`codage:versions_bloquantes/3`, `docs/VERSIONS_LIBELLE.md`).
Elle n'est lue que pour un code dont la famille est justifiée (sinon la famille manque d'abord). Si une version bloque, la raison est
« fidélité des versions linguistiques non établie (VER-26) : version_non_etablie(de), … ». Un code `certifie` dont les versions
bloquent serait une incohérence : une erreur, jamais une catégorie. Aucune famille n'est justifiée à ce jour : aucun code `etabli` ni
`conditionnel_qualifie`.

**Natures d'hypothèse d'une preuve** : `inventaire_mot_egal`, `designation`, `lien_non_atteste_mot_partage` (strate distincte, jamais
dite attestée) ; tout le reste est non admis et exclut la preuve de la règle 2.

**Strates qualifiées** (`categories:strates_qualifiees/1`, vide en production) : `strate(Id, Langue, Signature, Natures, Niveau,
Mesure, versions(K, Base, Regles))`, Niveau `'A'` ou `'B'`, Natures un ensemble trié non vide de natures admises. Une strate mesurée
sur d'autres versions que les courantes ne s'applique pas. Une entrée non conforme ou un `Id` en double est une erreur.

## 4. Le protocole 1.2

**Version 1.11 (l'hypothèse de même sens, 1/1/2027 ; `docs/HYPOTHESE_MEME_SENS.md`).** Chaque preuve porte `meme_sens_suppose` : qui
publie ou présente un code le lit avec `hypotheses`. Une sortie `attestees_seules` ne sert jamais seule (§ 4 de la spécification) : un
code n'est proposé que si le calcul `complet` (même texte, base, K, options et code du moteur), complet pour lui, le rend aussi avec
`usage.classe` autre que `hors_usage` ; le statut et les hypothèses présentés sont ceux de `complet`. La fusion accepte des passes 1.8 à 1.11 ; l'entrée, `protocole` de « 1.0 » à « 1.11 ».

**Version 1.10 (l'identité des entités et les trois catégories, 31/12).** La commande écrivait `"protocole": "1.10"` : la 1.9 et
`versions.politique.familles[].regime_identite`, `versions.politique.strates`, `versions.politique.versions_attestees`,
`preuves[].identites`, `codes[].categorie` (§ 3 ter), `codes[].versions_libelle` et `codes_par_categorie` au manifeste (détail : `docs/INTEGRATION_NOYAU.md`, « Protocole 1.10 »). La règle des usages ne change pas.
La fusion accepte des passes 1.8 à 1.10 (le même protocole pour les deux). L'entrée accepte `protocole` de « 1.0 » à « 1.10 ».

**Version 1.9 (la politique d'approbation et le témoin, 26/12).** La commande écrit `"protocole": "1.9"` : la 1.8 et `versions.politique`,
les champs `temoins`, `type_preuve` et `sans_lien_lexical` de chaque preuve et `usage.sans_lien_lexical` (détail :
`docs/INTEGRATION_NOYAU.md`, « Protocole 1.9 »). La règle des usages ne change pas. La fusion accepte des passes 1.8 ou 1.9 (le même
protocole pour les deux). L'entrée accepte `protocole` de « 1.0 » à « 1.9 ».

**Version 1.8 (les deux modes, 26/12).** La commande écrivait `"protocole": "1.8"`. La forme est celle de la 1.7 plus
`versions.second_rang`, obligatoire sur chaque ligne (les lignes en erreur et la référence historique comprises) et au
manifeste : `"non_calcule"`, `"passage_unique"`, `"sans_objet"`, `"calcule"` ou `"interrompu"` (§ 3 bis). Le validateur contrôle
en 1.8, en plus des règles de la 1.7 : `"calcule"` ou `"interrompu"` si et seulement si `versions.rangs` est présent avec
`passe_2` non nulle ; un document fusionné sans passe 2 (`passe_2` nulle) vaut `"non_calcule"` ; `"non_calcule"`, `"sans_objet"`
ou `"interrompu"` : aucun code ni aucune preuve (preuves avant interruption comprises) n'est de rang 2. Les règles 1 à 5 et le rang ne changent pas. Il accepte 1.0 à 1.7 avec
leurs règles, inchangées (`second_rang` y est refusé). L'entrée accepte `protocole` de « 1.0 » à « 1.8 ».

**Version 1.7 (les deux rangs, 25/12).** La commande écrivait `"protocole": "1.7"`. À la forme de la 1.6 s'ajoutent, tous
obligatoires : `usage.rang` (1 ou 2) sur chaque code, `rang` (1 ou 2) sur chaque preuve, `versions.k_rangs` (`"publies"` ou
`"absents"` ; `null` avec la référence historique, et sur une ligne en erreur). Facultatif, écrit par la seule fusion des deux
passes (§ 3 bis) : `versions.rangs` = `{passe_1, passe_2, necessaires_interrompues_rang_2}` (`passe_2` : chaîne ou `null` ;
le dernier, un entier positif ou nul, obligatoire dès que `versions.rangs` est présent : absent ou mal typé, le document est
refusé, sans valeur par défaut). Dans la liste `codes` d'un document, les
codes de rang 1 précèdent ceux de rang 2 ; à l'intérieur d'un rang, l'ordre est celui d'avant. Le validateur contrôle en
1.7 : rang 2 ⇒ classe `exploratoire` ou `hors_usage` ; rang 2 sans preuve acceptée ⇒ `hors_usage` ; rang 2 avec des
preuves acceptées ⇒ toutes de rang 2 ; rang 1 ⇒ au moins une preuve acceptée de rang 1, ou aucune preuve acceptée.
Dans un document fusionné, `necessaires_interrompues_rang_2` est le nombre des codes de rang 2 écrits dont la nécessaire est
interrompue, et les règles de la 1.3 sur `necessaires_interrompues` portent sur la somme des deux comptes. Il accepte 1.0 à 1.6 avec leurs règles, inchangées.

**Version 1.6 (étape 0 de la V1, 24/12).** La commande écrit `"protocole": "1.6"`. La forme est celle de la 1.5, sans
champ ajouté ni retiré ; seule une règle de cohérence du validateur change :
`appui_lexical_direct` ⇒ `compilation.statut == "compilee"`. Le validateur accepte 1.0 à 1.5 avec leurs règles, inchangées :
un document écrit avant reste valide sous sa version. L'entrée accepte `protocole` de « 1.0 » à « 1.6 ».

C'est un ajout de champs : un lecteur 1.1 qui ignore les champs inconnus n'est pas cassé. Le validateur garde le schéma
fermé : il accepte 1.0, 1.1 et 1.2, chacun avec sa forme.

- Par code, `usage: {classe, appui_lexical, raison, nature}` :
  - `classe` vaut `"certifie"`, `"appui_lexical_direct"`, `"exploratoire"` ou `"hors_usage"` ;
  - `appui_lexical` vaut `"mot_egal_type"`, `"direct"`, `"inclusion"` ou `null` ;
  - `raison` est la règle du § 3 qui s'applique, en clair ;
  - `nature` vaut toujours `"presentation"`.
- Par preuve, `appui_lexical`, la classe de la preuve (§ 2).
- L'option d'entrée `usages` est une liste non vide de classes, par défaut les quatre. Les codes d'une classe absente de
  la liste ne sont pas écrits, mais le document le dit dans le champ `usages_filtres: {retenus: [...], omis: {classe: n}}`,
  présent dans tout document écrit avec ses codes dès que l'option est donnée (une ligne en erreur n'a pas de codes,
  donc rien d'omis, et ne le porte pas). Il n'y a pas de filtrage silencieux. Une classe inconnue, une liste vide ou une
  classe répétée rend `champ_invalide` (`options.usages`) (amendement du 14/12 : pas de dédoublonnage implicite).
  `retenus` suit l'ordre fixe `certifie`, `appui_lexical_direct`, `exploratoire`, `hors_usage`.
- Le manifeste du lot dit aussi les omissions (amendement du 14/12) : ses comptes de statuts restent ceux des codes
  écrits, et il ajoute `codes_omis_par_usage: {classe: n}`, la somme des `omis` des documents du lot, ainsi que
  `codes_appui_lexical_direct_sans_appui_lexical: n`. Précisions (14/12, après les tests de spécification) : les deux
  champs sont toujours présents ; `codes_omis_par_usage` a une clé par classe non retenue dans au moins un document du
  lot (valeur possiblement 0) et vaut `{}` si aucun document n'a l'option ; `codes_appui_lexical_direct_sans_appui_lexical`
  compte, comme les statuts, les codes écrits seulement. Une ligne en erreur a `codes: null`.
  **Ce compteur reste défini sur `appui_lexical_direct`** (étape 0 de la V1) : un code rétrogradé en `exploratoire` parce que
  sa requête n'est pas compilée n'y entre pas, même si sa `raison` dit qu'aucune preuve acceptée n'a d'appui lexical.
- Le validateur contrôle les règles de cohérence :
  - `certifie` ⇔ `exploitable` ;
  - `appui_lexical_direct` ⇒ statut `etabli` ou `conditionnel`, `complet`, classe `mot_egal_type` ;
  - à partir de la 1.6, `appui_lexical_direct` ⇒ `compilation.statut == "compilee"` ;
  - la classe d'un code est la meilleure des classes de ses preuves acceptées ;
  - `omis` a exactement une entrée par classe non retenue, un entier positif ou nul ; aucun code écrit n'est d'une
    classe non retenue. Que la somme des `omis` soit le nombre de codes non écrits ne se décide pas d'après le seul
    document : le moteur le garantit et ses tests le contrôlent (amendement du 14/12, après revue).
- L'ordre des codes ne change pas, hors la partition par rang de la 1.7. Le classement (b) n'en fait pas partie (§ 5).

## 5. Ce qui n'en fait pas partie

- **Le classement (b) par rang de traduction cumulé.** Il relève de la politique de préférence entre preuves admissibles
  (décision du 14/12, option 1 ; `docs/POLITIQUE_PREFERENCE.md`), qui est indépendante des usages. Historique : l'étude (`etude_hypotheses_kic`, q4d) montre que réordonner les
  preuves que le moteur émet ne donne aucune première preuve aux sens tous plausibles (0/19 en français). Le gain mesuré
  (16/19) ne vient que de preuves non émises, avec d'autres sens témoins. Le classement (b) demande donc de choisir le
  sens témoin, dans le noyau.
- **Aucun filtrage par usage dans le noyau, le vérificateur ou K.**
