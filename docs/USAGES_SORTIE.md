# Les usages de la sortie : certifiés, à appui lexical direct, exploratoires (protocole 1.2)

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

## 4. Le protocole 1.2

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
- L'ordre des codes ne change pas. Le classement (b) n'en fait pas partie (§ 5).

## 5. Ce qui n'en fait pas partie

- **Le classement (b) par rang de traduction cumulé.** Il relève de la politique de préférence entre preuves admissibles
  (décision du 14/12, option 1 ; `docs/POLITIQUE_PREFERENCE.md`), qui est indépendante des usages. Historique : l'étude (`etude_hypotheses_kic`, q4d) montre que réordonner les
  preuves que le moteur émet ne donne aucune première preuve aux sens tous plausibles (0/19 en français). Le gain mesuré
  (16/19) ne vient que de preuves non émises, avec d'autres sens témoins. Le classement (b) demande donc de choisir le
  sens témoin, dans le noyau.
- **Aucun filtrage par usage dans le noyau, le vérificateur ou K.**
