# Classe du résultat et politique de préférence après la fusion de main (c6745e4)

Rôle : architecte formel. Code examiné : worktree `/home/user/oedipamaas-pref-wt` (fusion indexée, non commitée), en lecture
seule. Aucun fichier du dépôt n'a été modifié. Les numéros de ligne renvoient à `oedipamaas/socle/satisfaction.pl` du worktree.

## 0. Réponses courtes

- **Q1.** Sous `rang_traduction_cumule`, la classe (vraie / sous hypothèses) de chaque solution certifiable, et donc le
  statut, sont **invariants** par rapport à `historique` en calcul complet. Ce n'est pas un hasard de la clé : c'est un
  théorème plus général (§ 2, théorème 1). **La classe ne dépend que de l'ordre des candidats des atomes `nom(_, _)`.**
  Toute politique qui garde L en clé primaire et dont l'ordre coïncide avec l'ordre historique sur ces atomes rend la même
  classe. L'ordre des candidats lexicaux et des rôles est indifférent. `rang_traduction_cumule` rend `r(0,0)` sur tout
  candidat de nom ; elle est dans ce cas. Le couplage par INC-4 entre un candidat lexical et un candidat de nom existe,
  mais seulement entre candidats de L > 0. Il ne peut donc pas changer la classe (lemme 3). La recherche active n'a trouvé
  aucun contre-exemple (§ 2.6) : génération aléatoire, avec un mode focalisé sur INC-5 étendue, la politique de
  production (index simulé) et deux politiques adverses à clé purement lexicale.
- **Q2.** Le parcours de main rend le minimum lexicographique de l'ensemble V des combinaisons atteignables qui passent
  INC-6. L'ordre est le produit des ordres (L, H, Appui-Atome) des atomes, pris dans l'ordre de la sélection. Ce n'est ni
  le minimum du vecteur des L, ni celui de leur somme, ni celui du nombre d'hypothèses.
  - **L'incomplétude** : le parcours rend « sous hypothèses » alors qu'il existe une combinaison de L = 0 partout.
    Cela arrive si et seulement si le parcours réduit aux seuls atomes `nom` s'engage sur un candidat de L = 0 « sans
    issue à coût nul ». Il faut au moins deux atomes `nom` couplés par INC-5 étendue ou par INC-6.
  - **Elle est sûre.** Le parcours ne rend jamais de preuve fausse (la combinaison rendue est dans V, et le vérificateur
    l'accepte). Il ne rend jamais de conclusion plus forte que justifiée : `vraie` seulement si la preuve rendue est sans
    hypothèse.
  - **Ce qui en dépend** : la classe des certifications et le statut (`etablie` contre `etablie_sous_hypotheses`), donc
    `etabli` contre `conditionnel` au codage. Sous `historique`, ce statut dépend des **identifiants du graphe**
    (contre-exemple de renommage exécuté, § 3.3).
  - **Ce qui n'en dépend pas** : la négation (valeurs de Belnap, réfutations, contradictions), l'existence des
    certifications, `NCmin` et le budget.
  - **Une phrase de la spécification est fausse depuis main** (`docs/NOYAU.md` l. 229-231) : « S'il existe une
    combinaison sans hypothèse, c'est la première ». C'est le point d'escalade (§ 3.5).
- **Q3.** Les textes de remplacement sont au § 4. Il y a deux options.
  - **Option « restreindre ».** La garantie à imposer est que la clé de politique ne soit jamais consultée pour un
    candidat d'atome `nom(_, _)` : le noyau garde l'ordre historique sur ces atomes. C'est la condition exacte du
    théorème 1.
  - **Option « changer le parcours ».** Tout critère « L = 0 d'abord » rétablit les propositions 2 et 3 pour **toute**
    politique. Le plus économe est le parcours en deux phases : la première combinaison de L = 0 partout, sinon la
    première combinaison. Il ne change `historique` que sur les cas incomplets. Le minimum lexicographique du vecteur des
    L, la somme et le nombre d'hypothèses vont plus loin et changent aussi d'autres preuves (§ 4.3).

## 1. Le modèle

Soit (σ, Sel) une sélection examinée par `vue/5` (l. 1130). Soient A₁, …, Aₙ ses atomes, dans l'ordre de Sel. Sel est
trié (`sort/2`) sur des couples Chemin-Atome, donc les atomes sont dans l'ordre des chemins, c'est-à-dire l'ordre préfixe
de la formule.

**Les candidats et les combinaisons.**
- Cᵢ est la liste des candidats de Aᵢ (`candidats_d_atome/5`, l. 1188) :
  - un candidat est c = (L, H, Ap, Ai2) ;
  - L(c) = |H(c)| ;
  - l'ordre <ᵢ est (L, H, Ap-Ai2) sous `historique`, et (L, clé, H, Ap-Ai2) sous une autre politique.
- Hc, Es et Ds sont les hypothèses des contraintes, les entités citées et les paires de classes tenues pour distinctes.
  Ils sont fixés par (σ, Sel) et indépendants de la politique.
- `compat(Acc)` désigne `compatibles/5` (l. 1228) : INC-1, INC-3, INC-5 (sur les hypothèses), INC-5 étendue (sur les
  appuis) et INC-4.
- Une combinaison γ ∈ ∏ Cᵢ est **atteignable** si `compat` vaut pour chacun de ses préfixes. Elle est **admissible**
  (γ ∈ V) si elle est atteignable et si ¬INC-6(γ) (l. 1287).
- **Lemme 0 (exécution).** `retenus_conjoints/8` (l. 1177) rend min_lex V. Le parcours `choix_conjoint` énumère par
  `member/2` dans l'ordre des listes et abandonne un préfixe incompatible. `once/1` garde la première solution qui passe
  INC-6.
- **La classe** (`certifiable/5`, l. 1148) : Cl(γ) = `vraie` ⟺ Hc = [] et L(γᵢ) = 0 pour tout i.
- Z = { γ ∈ V : L(γᵢ) = 0 pour tout i }.
- Un préfixe π de L = 0 partout est **bon** s'il se prolonge en un élément de Z.
- N = { i : Aᵢ = `nom(_, _)` }. F désigne les autres atomes : X, les atomes lexicaux (`type`, `genre`, `propriete`,
  `evenement`, `relation`), et R, les rôles.

**Les faits du code employés.**
- **(F1) Les liens.**
  - Un atome de X n'a que des liens `couverture/3` ou `chemin/2` : `appui_core` positif, par `lien_pos`.
  - Un rôle n'a que `egal`.
  - Un atome `nom` n'a que `designation/3`, `designation_chaine/2` ou `designation_par_cle/1` (`lien_de_nom`).
  - Donc INC-1 (`lien_s0/3`, l. 1237-1241) ne lit que les candidats de X. INC-5 étendue (l. 1275) et INC-6 (l. 1287) ne
    lisent que les candidats de N : le filtre est `r(nom(R, [Kq]), …)`.
- **(F2) Les candidats de L = 0.**
  - Dans X : une couverture R1 (`liens_pos_calcul`, l. 677-687) avec Extra = `none`, sans hypothèse de connaissance et
    sans négation possible de ses prémisses. Une couverture R1 donne un lien par sens S0 de Sens(W), tous avec les mêmes
    hypothèses et le même Extra. Un chemin R2 porte toujours `sens_suppose`.
  - Dans N : une `designation/3` R1 sous exhaustivité certaine, sur des chaînes certaines (`liens_nom_calcul`, l. 627).
  - Dans R : `egal`, sans négation possible de l'événement.
- **(F3) Les prémisses.** Les prémisses que lit `premisse_niee` (l. 1329) sont :
  - l'atome, en LQ ;
  - la base, en LT ;
  - le type de chaque porteur, en LT ;
  - l'événement d'un rôle, en LT.

  Ce sont exactement celles dont `hypothese_d_appui` (l. 1372 et suivantes) tire les négations possibles (`hyps_neg` :
  `negl`, `negc`). Ce sont aussi celles qu'écartent les filtres en cas de négation certaine : `\+ appui(…, neg, …)` sur
  l'atome (l. 1191) et `conteste/4` (l. 1421-1424) sur la base, les porteurs et l'événement.
- **(F4) Une négation certaine sous P existait déjà sans P.** Pour tout P : `appui_p(K, M, P, L, At, neg, …)` implique un
  appui négatif de At sous ∅, de signe `neg`, `negl` ou `negc`.
  - Pour une négation lexicale : `classe_neg_` (l. 720) vaut `certaine` sous P. Ns et Ws ne sont jamais vides (le repli
    `mot(L, W)`), et l'accessibilité certaine sous P est incluse dans l'accessibilité quelconque. Donc `couples_relies`
    n'est pas vide, et la classe sous ∅ n'est pas `aucune`.
  - Pour un nom : `nom_certain` sous P implique `nom_possible`, et la même forme d'origine ne dépend pas de P.
  - Les autres conditions des clauses négatives d'`appui_core` ne lisent pas P.
- **(M) Monotonie.** Si `compat(Acc ∪ B)`, alors `compat(Acc)`, à Hc fixé.
  - INC-1, INC-3, INC-5 et INC-5 étendue sont existentielles et croissantes.
  - INC-4 est croissante en P et en Acc. C'est le cas de `fait_certain`, de `alias_mem(cert)`, de `exh_certain` et de
    `nom_certain`, ainsi que de la classe `certaine` et de l'ensemble {`certaine`, `lecture`} de `classe_neg_`.
  - INC-6 n'est pas monotone, mais elle ne lit que N.

## 2. Q1 : la classe ne dépend que de l'ordre sur les atomes `nom`

### 2.1 Lemme 1 corrigé (re-témoignage)

Soit c un candidat de L = 0 d'un atome de X, sur l'occurrence O, de témoin s. Soit s′ ∈ Sane(O), l'ensemble des sens de
Sens(W) que `lecture_possible` admet pour O. Alors le même appui de témoin s′ est un candidat de L = 0 du même atome.

*Preuve.* (F2) : R1 donne un lien pour chaque S0 de Sens(W), avec les mêmes hypothèses. La base, les porteurs et
`lecture_possible` ne dépendent que de O, donc de son mot W, et de S0. ∎

### 2.2 Lemme 2 corrigé (factorisation)

Si Hc = [], une combinaison γ de L = 0 partout est dans V si et seulement si INC-1(γ_X) et γ_N ∈ V⁰_N, où
V⁰_N = { ν de L = 0 sur N : ¬INC-5ét(ν), ¬INC-6(ν) }.

*Preuve.*
- Il n'y a aucune hypothèse, donc P = ∅ : INC-3, INC-5 sur les hypothèses et INC-4 sont muettes (INC-4 exige P ≠ []).
- Par (F1), il reste INC-1 sur X, et INC-5 étendue et INC-6 sur N. Ce sont des conditions croissantes, sauf INC-6, qui ne
  porte que sur la combinaison entière.
- Donc la condition sur les préfixes équivaut à la condition sur le tout. ∎

Donc Z = Z_F × Z_N. Par le lemme 1, Z_F ≠ ∅ si et seulement si chaque atome de F a un candidat de L = 0.

L'ancien lemme 2 (« INC-1 seulement ») est faux depuis main : deux candidats de L = 0 de N peuvent être incompatibles par
INC-5 étendue ou par INC-6.

### 2.3 Lemme 3 (inertie des candidats de L = 0 hors `nom`)

Soit c un candidat de L = 0 d'un atome de F. Pour toute combinaison Acc :

compat(Acc ∪ {c}) ⟺ compat(Acc) ∧ INC-1(Acc ∪ {c}),

et INC-6 ne lit pas c.

*Preuve.*
- c n'apporte aucune hypothèse, donc ni fait à P ni hypothèse à INC-3 ou INC-5.
- c n'est pas un appui de nom (F1).
- `premisse_niee(P, …)` ne se déclenche sur c pour **aucun** P :
  - sinon, par (F4), une prémisse de c aurait sous ∅ un appui négatif ;
  - s'il est certain, c est filtré ;
  - s'il est possible, c porte une hypothèse (F3) ;
  - dans les deux cas, contradiction avec L(c) = 0.
- `existence_niee` et `negation_reclassee` ne lisent pas c. ∎

**Le couplage par INC-4 est traité ici.** Un candidat de nom qui porte une hypothèse de connaissance (un alias ou un
`designe` proposé, donc P ≠ ∅) ne peut rendre niée la prémisse d'un candidat lexical de L = 0, ni l'inverse. Le couplage
existe entre candidats de L > 0 : une négation non établie sur le porteur d'un nom, reclassée sous le P d'un chemin
lexical. Il ne peut agir que dans une complétion de L > 0, ce que le lemme 4 neutralise.

### 2.4 Lemme 4 (découplage)

Soit π un préfixe bon (atomes 1, …, k-1), Aₖ un atome `nom` et n ∈ Cₖ. Alors π·n se complète dans V si et seulement si
π_N·n se complète dans V_N. Ici, V_N est l'ensemble des assignations de N dont chaque préfixe, restreint à N, passe
`compat`, et qui passent INC-6.

*Preuve.*
- (⇐) Soit ν ∈ V_N qui prolonge π_N·n. Soit ζ ∈ Z qui prolonge π (π est bon). On prend ζ_F sur les atomes de F au-delà
  de k, et ν sur N. Chaque préfixe passe `compat` : par le lemme 3 itéré, cela équivaut à `compat` du préfixe de ν et à
  INC-1 sur la partie F, qui est celle de ζ. INC-6 ne lit que ν.
- (⇒) Soit γ une complétion dans V. Les préfixes de γ_N sont des sous-ensembles des préfixes de γ. Ils passent donc
  `compat` par (M), et INC-6(γ_N) = INC-6(γ). ∎

La partie π_F n'apparaît pas à droite : le choix sur un atome `nom` ne dépend pas des témoins lexicaux déjà fixés.

### 2.5 Théorème 1 (la classe ne dépend que de l'ordre sur N)

Soient deux familles d'ordres, < et <′, qui gardent toutes deux L en clé primaire et coïncident sur les listes Cᵢ, i ∈ N.
Alors Cl(min_< V) = `vraie` ⟺ Cl(min_<′ V) = `vraie`. Plus précisément :

Cl(γ) = `vraie` ⟺ Hc = [] ∧ chaque atome de F a un candidat de L = 0 ∧ min_{<_N} V_N est de L = 0 partout.

*Preuve.*
- Si Hc ≠ [] ou Z = ∅, aucune des deux classes n'est vraie.
- Sinon, on suit les deux parcours ensemble. L'invariant est : les deux préfixes sont bons, de L = 0, et ont la même
  partie N. Au pas k :
  - **Aₖ ∈ F.** Chaque parcours prend le premier candidat de L = 0 compatible par INC-1 avec son préfixe. Il existe :
    c'est le ζₖ d'un élément de Z, re-témoigné. Il est bon : on re-témoigne ζ par le lemme 1, et Z = Z_F × Z_N (lemme
    2). Un candidat de L = 0 incompatible par INC-1 n'a aucune complétion. La règle « L d'abord » fait passer les
    candidats de L = 0 en tête. L'invariant est conservé, même si les témoins diffèrent.
  - **Aₖ ∈ N.** Les deux listes et leurs ordres sont identiques. Par le lemme 4, l'ensemble des n qui se complètent ne
    dépend que de π_N, qui est commun. Les deux parcours prennent donc le même n. Si n est de L = 0 et bon, l'invariant
    est conservé. Sinon (n de L > 0, ou de L = 0 mais pas bon), aucune complétion n'est de L = 0 partout, et les deux
    classes sont `sous_hypotheses`.
- Si l'invariant tient jusqu'au bout, les deux combinaisons sont dans Z.
- La caractérisation se lit sur la même récurrence. Le pas sur N est exactement le parcours réduit à N. ∎

**Corollaire 1 (`rang_traduction_cumule`).** Sur un candidat de nom, le lien n'est pas lexical, donc la clé vaut
`r(0,0)`. Le rangement `c(L, r(0,0), H, Ap-Ai2)` a le même ordre standard que `(L-H)-(Ap-Ai2)` : c'est l'ordre
historique. Par le théorème 1, la classe de chaque solution certifiable est la même que sous `historique`. Par la
proposition 1 (inchangée : l'existence) et `statut_certifie/7` (l. 1496), qui ne lit que l'existence d'une certification
vraie et d'une certification, le statut est le même en calcul complet. Il l'est aussi sous budget seul : la proposition 5
donne les mêmes certifications avant l'épuisement, et le théorème 1 la même classe à chacune.

**Corollaire 2.** Les politiques adverses de T3 dont la clé ne varie que sur les candidats lexicaux et les rôles ne
peuvent changer ni la classe ni le statut. Celles qui varient sur les candidats de nom le peuvent (§ 3.2).

**INC-1 à INC-6, une par une (ce que la preuve emploie).**

| | lit | entre candidats de L = 0 | rôle dans la preuve |
|---|---|---|---|
| INC-1 | les témoins des liens lexicaux (X) | oui, dans X seulement | levée par le re-témoignage (lemme 1) |
| INC-2 | un candidat seul (filtre) | — | indépendante de l'ordre |
| INC-3 | les `negation_autre_sens` de la preuve | non : aucune hypothèse | monotonie (M) |
| INC-4 | P, les prémisses citées, les `negation_non_etablie` | non : P = ∅ ; jamais sur une prémisse d'un candidat de L = 0, sous aucun P (lemme 3) | monotonie (M) ; couplage X–N seulement entre candidats de L > 0 |
| INC-5 (hypothèses) | les `designation_supposee` | non | monotonie (M) |
| INC-5 étendue | les appuis de nom (N) | oui, dans N seulement | le seul couplage non trivial ; il reste dans N |
| INC-6 | les appuis de nom et Ds (N) | oui, dans N seulement | non monotone, mais confinée à N |

### 2.6 La recherche de contre-exemple (exécutée)

**Le générateur** est `scripts/gen_classe.pl`. Il tire de petits K de test en mémoire :
- un mot `w` à deux ou trois sens, des concepts t1 et t2, des `sous` attestés ou proposés ;
- un mot nié `w2` avec des `inclus` proposés ;
- un verbe et un rôle ;
- les clés AAA à DDD, les individus i1 à i3, des alias attestés ou proposés, des `distincts`.

Il tire aussi des graphes :
- deux à quatre noms sur e1 ;
- un nom nié ;
- une entité niée ;
- une seconde classe avec `distinct` et une contrainte `distincts`, pour INC-6 ;
- un événement et un rôle.

Les requêtes mêlent deux ou trois atomes `nom`, des atomes `type`, un `role`, un `evenement` et `distincts`, dans un
ordre tiré au hasard.

Pour chaque cas, sous `budget(inf)`, le générateur compare :
- six politiques : `historique`, `rang_traduction_cumule` (index simulé, rangs tirés au hasard), `lexA` et `lexB`
  (adverses, clé hachée sur les seuls candidats lexicaux), `nomA` et `nomB` (adverses, clé hachée sur les seuls
  candidats de nom) ;
- les statuts, la projection {(σ, Sel, classe)} et le verdict du vérificateur sur chaque preuve rendue.

Il calcule enfin, sous `historique`, l'existence exacte d'une combinaison de L = 0 partout et la prédiction du théorème 1.

Les résultats sont au § 6 (relevés finaux).

## 3. Q2 : le critère de main, son incomplétude

### 3.1 Le critère exact

γ_h = min_lex V : l'ordre lexicographique du produit des ordres (L, H, Ap-Ai2) des atomes, dans l'ordre de Sel.
Autrement dit, γₖ est le premier candidat de Aₖ, dans son ordre, qui a une complétion dans V.

Ce n'est pas :
- le minimum lexicographique du vecteur (L₁, …, Lₙ) : H₁ et Ap₁ départagent avant L₂ (constat 1 du document) ;
- le minimum de ΣL ;
- le minimum de |∪H|.

La référence (`choisir_candidats`, qui énumère toutes les combinaisons et prend la première compatible) et l'oracle 0.4
(`choix="premier"`) appliquent le même critère.

Exécuté : sur le cas du § 3.2, la vue du moteur est identique à celle de la référence. Il n'y a donc aucune divergence
entre le moteur et la référence ou l'oracle.

### 3.2 La classe des cas incomplets

Soit I l'ensemble des (σ, Sel) tels que Hc = [], Z ≠ ∅ et Cl(γ_h) = `sous_hypotheses`. Par le théorème 1 :

(σ, Sel) ∈ I ⟺ Hc = [] ∧ chaque atome de F a un candidat de L = 0 ∧ Z_N ≠ ∅ ∧ min_{<h} V_N n'est pas de L = 0 partout.

**Conditions nécessaires.**
- Au moins deux atomes `nom` dans Sel, couplés :
  - soit par INC-5 étendue (deux atomes de la même classe) ;
  - soit par INC-6 (deux classes de Ds).
- Un atome `nom` antérieur, k, prend un candidat n de L = 0 qui n'est pas bon : aucune complétion de L = 0 de N. Il a
  pourtant une complétion par un candidat de L > 0 d'un atome `nom` postérieur.
- Ce candidat de L > 0 échappe au conflit. Exemples :
  - `designation_par_cle` ou une désignation supposée sans individu retenu, car INC-5 étendue ignore les appuis dont Ret
    est vide (`Is \== []`, l. 1277) ;
  - une chaîne supposée par un alias.

Avec un seul atome `nom`, ou sans couplage entre atomes `nom`, I est vide.

**Exécuté** (`scripts/ce_incompletude.pl`, sortie `ce_incompletude.txt`). K de test :
- `w` a deux sens, sa et sb, exhaustifs, tous deux sous t1 ;
- les désignations sont AAA→i1, BBB→i2, CCC→i2, toutes closes ;
- DDD ne désigne rien.

Graphe : e1 de mot `w`, avec les noms n1 aaa, n2 bbb, n3 ccc et n4 ddd. Requête :
`et([type(v(x),t1), nom(v(x),['AAA','BBB']), nom(v(x),['CCC','DDD'])])`.

| parcours | statut | appuis | vérificateur |
|---|---|---|---|
| `historique` | `etablie_sous_hypotheses` | sa, n1, n4 ; `designation_supposee(n4,'DDD',['DDD'])` | accepte |
| `rang_traduction_cumule` (sb avant sa) | `etablie_sous_hypotheses` | **sb**, n1, n4 (le témoin change, pas la classe) | accepte |
| politique de test qui préfère n2 | `etablie` | sa, n2, n2, aucune hypothèse | accepte |
| « L = 0 d'abord » (simulé) | classe vraie | e1, n2, n2 | — |

### 3.3 Le statut sous `historique` dépend des identifiants du graphe

**Exécuté** (`scripts/ce_renommage.pl`, sortie `ce_renommage.txt`) : on prend le même document et on échange seulement
les identifiants n1 et n2. Sous `historique`, le statut devient `etablie`. Le rangement compare `Ap` = `appui(O, …)`,
donc l'identifiant d'occurrence en premier.

Le statut de main n'est donc pas invariant par renommage des occurrences de noms (l'ordre des mentions produit par
l'analyseur). L'ancienne remarque du constat 1, « le statut, lui, ne change pas », n'est plus vraie en tranche 2.

### 3.4 Sûreté et dépendances

**L'incomplétude est sûre.**
1. **γ_h ∈ V.** La preuve passe `compat` à chaque préfixe et INC-6. Le vérificateur l'accepte dans tous les cas exécutés.
2. **La classe se calcule sur les hypothèses réelles des appuis cités.**
   - `sous_hypotheses(Hs)` est une conclusion vraie sous Hs.
   - `vraie` n'est rendue que pour une preuve sans hypothèse.
   - Le moteur ne rend donc jamais une conclusion plus forte que sa preuve.
   - Il peut rendre une conclusion plus faible que ce qui est démontrable : un résultat vrai dans toute interprétation
     admissible, présenté comme conditionnel.
   - Sous toute politique, il n'y a ni preuve fausse ni conclusion trop forte (même argument). Aucune escalade
     « preuve fausse » n'est donc due.

**Ce qui en dépend :**
- la classe des certifications ;
- le statut `etablie` contre `etablie_sous_hypotheses` (et, sous budget, `etablie` contre `incomplet` par D32) ;
- donc `etabli` contre `conditionnel` au codage ;
- les hypothèses affichées et les preuves.

**Ce qui n'en dépend pas :**
- l'existence d'une certification (proposition 1) ;
- `NCmin`, qui ne lit que les σ des certifications ;
- `Cmin`, `Fmin`, les valeurs de Belnap, les réfutations, les contradictions et les classes de négation : les arbres,
  `valeur/5` et `classe_neg` n'appellent pas `candidats_d_atome` ;
- les statuts `contradictoire`, `non_certifiee`, `ecartee` et `inconnue`, atteints seulement sans certification ;
- le compteur du budget (proposition 5).

**La négation n'est pas touchée.**

### 3.5 La contradiction entre documents (escalade)

`docs/NOYAU.md`, § 4.3, l. 229-231, identique sur main (c6745e4), dit : « S'il existe une combinaison sans hypothèse,
c'est la première (chaque atome y prend un candidat sans hypothèse, et des lectures sans sens supposé sont conjointes dès
que chacune est possible). »

Cette phrase est **fausse** depuis INC-5 étendue et INC-6 : le cas du § 3.2 la réfute sous `historique`, sur main comme
sur la fusion. La docstring de l'oracle 0.3 (`oracle_noyau.py`, l. 861) pose la même thèse.

Le moteur, la référence et l'oracle 0.4 « premier » s'accordent entre eux. C'est la phrase qui est contredite, pas une
implémentation. Il faut une décision :
- (a) corriger la phrase et la restreindre (option « restreindre ») ;
- (b) rendre la phrase vraie en changeant le critère, dans le moteur, la référence et l'oracle (option « changer le
  parcours »).

La mesure `ecart_choix` de l'oracle (premier contre min) ne voit pas ce motif. Relancée sur 1 434 cas de tranche 2
(`oracle_premier_min_t2.json`) : 0 statut changé. Son générateur ne produit pas le couplage de deux atomes `nom` avec un
candidat qui échappe à INC-5. Le « 0 sur 2 000 » du § 8.5 n'est donc pas une preuve d'absence en tranche 2.

## 4. Q3 : les énoncés de remplacement (à ne pas appliquer sans décision)

### 4.1 Option « restreindre » : textes pour le § 6.1 de `docs/POLITIQUE_PREFERENCE.md`

> **Notations.** N : les atomes `nom(_, _)` de la sélection ; F : les autres, lexicaux (X) ou rôles. Un candidat de L = 0
> est dit *nul*. V : les combinaisons atteignables qui passent INC-6 ; Z : celles de V qui sont nulles partout.
>
> **Lemme 1 (les candidats nuls).**
> - Un candidat nul d'un atome lexical est une couverture R1, d'exhaustivité certaine et sans hypothèse de connaissance.
>   Tous les témoins S0 ∈ Sane(O) de son occurrence O donnent un candidat nul du même atome (re-témoignage).
> - Un candidat nul d'un atome `nom` est une `designation/3` R1 sous exhaustivité certaine, à chaînes certaines.
> - Un candidat nul de rôle est un `egal` sans négation possible de son événement.
> - Aucune prémisse d'un candidat nul n'est niée de façon certaine sous aucun ensemble P de faits promus. Une négation
>   certaine sous P est déjà une négation, certaine ou possible, sous ∅, qui écarterait le candidat ou lui ajouterait une
>   hypothèse.
>
> **Lemme 2 (factorisation).** Si Hc = [], une combinaison nulle est dans V si et seulement si :
> - ses candidats lexicaux satisfont INC-1 ;
> - ses candidats de nom satisfont INC-5 (étendue) et INC-6.
>
> INC-3, INC-4 et INC-5 (sur les hypothèses) sont muettes. Donc Z = Z_F × Z_N, et Z_F n'est pas vide si et seulement si
> chaque atome de F a un candidat nul.
>
> **Lemme 3 (monotonie et inertie).** INC-1 à INC-5 (étendue comprise) sont croissantes dans les appuis et les
> hypothèses de la combinaison. INC-6 ne lit que les candidats de nom. Un candidat nul hors `nom` n'ajoute aucune
> contrainte, sauf INC-1.
>
> **Lemme 4 (découplage).** Après un préfixe nul prolongeable dans Z, le fait qu'un candidat d'un atome `nom` se
> prolonge dans V ne dépend que de la partie `nom` du préfixe.
>
> **Proposition 2 (classe).** Soient deux politiques qui gardent L en clé primaire et rangent de la même façon les
> candidats de chaque atome `nom`. Alors elles rendent la même classe pour chaque solution certifiable. En particulier,
> c'est le cas de toute politique dont la clé est constante sur les candidats d'atomes `nom`, comme
> `rang_traduction_cumule`, qui y rend `r(0,0)` : elle rend la classe de `historique`. De plus, la classe est vraie si
> et seulement si les trois conditions suivantes tiennent :
> - Hc = [] ;
> - chaque atome hors `nom` a un candidat nul ;
> - le parcours réduit aux atomes `nom` rend une combinaison nulle.
>
> *Preuve* : la récurrence du théorème 1 de la note formelle (les deux parcours restent prolongeables dans Z, avec la même
> partie `nom`, tant qu'ils ne quittent pas Z ; ils en sortent ensemble).
>
> **Proposition 2 bis (limite).** Pour une politique dont la clé varie sur les candidats d'un atome `nom`, la proposition
> 2 est fausse. Contre-exemple exécutable : `ce_incompletude.pl`, où la politique « préfère n2 » rend `etablie` là où
> `historique` rend `etablie_sous_hypotheses`, toutes les preuves étant acceptées. Le parcours en profondeur rend la
> première combinaison, et pas une combinaison nulle quand il en existe une (incomplétude sûre, § 6.1 bis).
>
> **Proposition 3 (statuts en calcul complet).** Sous `budget(inf)` et sans échéance, `satisfaire/5` rend le même statut,
> et `solutions_classees/5` la même projection {(σ, classe)} et les mêmes `Cmin`, `NCmin` et `Fmin`, sous toute politique
> qui garde L en clé primaire et range les candidats des atomes `nom` dans l'ordre historique. *Preuve* : la proposition 1,
> la proposition 2 et le tableau des statuts, qui ne lit que l'existence d'une certification vraie et d'une certification.
> Sous budget seul, la proposition 5 donne le même résultat.
>
> **§ 6.1 bis (l'incomplétude de la première combinaison).** Le critère de NOYAU, § 4.3 (la première combinaison
> admissible) n'est pas complet pour la classe depuis INC-5 étendue et INC-6. Avec au moins deux atomes `nom` couplés, il
> peut rendre `sous_hypotheses` alors qu'une combinaison sans hypothèse existe. L'écart est sûr : jamais une preuve
> fausse, jamais une conclusion plus forte que sa preuve. Il dépend, sous `historique`, de l'ordre des identifiants des
> occurrences de noms (`ce_renommage.pl`).

**Les garanties du § 6.4, à réécrire.**
- **Garantie 1.** « C'est la proposition 2, pour toute politique admise. Une politique admise ne range pas les candidats
  des atomes `nom` : voir la garantie imposée ci-dessous. »
- **Garantie 6.** « Ce qui est certifiable ne change pas (proposition 1). La classe ne change pas pour toute politique
  admise (proposition 2). »
- **Proposition 4.** Ajouter que, sous `historique` même, le statut dépend de l'ordre des identifiants des occurrences
  de noms, et pas seulement les hypothèses.

**La garantie à imposer.** La condition exacte du théorème 1 est : même ordre sur les atomes `nom` que sous
`historique`. Trois options, de la plus forte à la plus faible :
- **(G1) Structurelle, dans le noyau (recommandée).** `candidats_d_atome/5` ne demande pas de clé pour un candidat dont
  l'atome de clé `Ai2` est `nom(_, _)`. Ces atomes sont toujours rangés par `msort` de `(L-H)-(Ap-Ai2)`.
  - C'est une règle déclarée, pas un repli.
  - Coût nul.
  - Elle rend la proposition 2 vraie pour **toute** politique.
  - Elle restreint l'interface du § 4.1 : une future méthode qui voudrait ranger des individus ou des noms (§ 4.4) en
    serait exclue. Ce point est à décider par l'orchestrateur, et à soumettre à la propriétaire puisqu'il touche le
    contrat de l'interface.
- **(G2) Contrôlée, dans le noyau.** Le noyau calcule les clés et lève `politique_cle_sur_nom(Pol, Ai)` si elles ne sont
  pas toutes égales sur les candidats d'un atome `nom`. Il n'y a aucun repli. Mais l'erreur n'apparaît qu'au premier
  document qui la provoque.
- **(G3) Par les tests seuls.** Pour chaque politique de production, un test vérifie que la clé est constante sur des
  candidats de nom générés : liens `designation/3`, `designation_chaine/2`, `designation_par_cle/1`, occurrences, clés
  et individus variés. Un contrôle statique dit que la clé de `rang_traduction_cumule` ne dépend que de `lien_lexical/3`.
  Cette option ne garantit rien pour une politique future non testée.

Dans tous les cas, T3 doit être scindé :
- les politiques adverses à clé lexicale ou de rôle doivent laisser statut et classe identiques : c'est une assertion ;
- avec G1, les politiques adverses à clé de nom doivent être sans effet sur les atomes `nom` (assertion) ;
- avec G2, elles doivent lever l'erreur ;
- avec G3, leur écart est une mesure, et non un échec.

Le tableau du § 8.5 doit dire qu'un changement de classe sous une politique de clé de nom n'est **pas** une preuve fausse.

### 4.2 Option « changer le parcours » : quel critère, quel coût, quelles conséquences

Tout critère qui choisit dans Z quand Z ≠ ∅ (« L = 0 d'abord ») rend la proposition 2 vraie pour **toute** politique qui
garde L en clé primaire. En effet, Cl = `vraie` ⟺ Hc = [] ∧ Z ≠ ∅, et Z ne dépend pas de l'ordre (même argument que la
proposition 1). La phrase de NOYAU, § 4.3, redevient vraie sous la forme « s'il existe une combinaison sans hypothèse, la
combinaison retenue en est une ».

Quatre critères, en coût croissant :

| critère | définition | invariants obtenus pour toute politique | coût | effet sur `historique` |
|---|---|---|---|---|
| **A. Deux phases** | min_lex Z si Z ≠ ∅, sinon min_lex V (même ordre) | classe, statut | phase 1 : un parcours sur les sous-listes nulles, qui sont des préfixes des Cᵢ ; son arbre est un sous-arbre de celui du parcours actuel. Si γ_h ∈ Z, même résultat, pour un coût inférieur ou égal. Sinon, au plus Σₖ ∏_{i≤k} \|C⁰ᵢ\| contrôles de préfixe, puis la phase 2 actuelle. Au pire, 2 × l'exhaustif actuel. | **change seulement sur I** : si γ_h ∈ Z, min_lex Z = γ_h ; si Z = ∅, la phase 2 est le parcours actuel. Ailleurs, sortie identique bit pour bit. |
| **B. Vecteur des L, lexicographique** | min_lex (L₁, …, Lₙ), puis l'ordre de la politique à vecteur égal | classe, statut **et le vecteur des L** (la proposition 4 se réduit aux H et aux témoins) | au plus Σₖ dₖ recherches d'existence (dₖ : nombre de valeurs de L distinctes dans Cₖ), puis un parcours restreint | change sur I et sur les cas du constat 1 (H₁ départage aujourd'hui avant L₂) : des preuves, pas d'autres statuts |
| **C. Somme ΣL** | min ΣL, puis l'ordre lexicographique | classe, statut, la valeur ΣL | optimisation (séparation et évaluation, borne ΣL du préfixe) ; pire cas : énumération de V | idem B, en plus de cas ; ΣL compte deux fois une hypothèse partagée |
| **D. Nombre d'hypothèses** | min \|Hc ∪ ⋃H(γᵢ)\| (le « coût » du constat 1, `choix="min"` de l'oracle) | classe, statut, le nombre d'hypothèses de la preuve | optimisation de type recouvrement, difficile en général ; borne \|∪H\| du préfixe, monotone | idem C ; c'est la notion de coût de l'oracle 0.3 |

Le « vecteur trié » (minimax, puis la suite) est aussi « L = 0 d'abord ». Il n'apporte rien de plus que B pour les
propositions et il est moins lisible ; je ne le recommande pas.

**Les conséquences communes.**
- `historique` change : main change.
  - Avec A, sur I seulement : des `etablie_sous_hypotheses` deviennent `etablie`, des `conditionnel` deviennent `etabli`.
  - Avec B, C ou D, aussi des preuves et des hypothèses hors de I.
  - C'est une décision de la propriétaire.
- T1 (« `historique` identique à main ») cesse de tenir sur I. L'écart doit être mesuré sur les bancs de développement :
  le nombre de cas de I. Il est inconnu aujourd'hui.
- La référence (`choisir_candidats`) et l'oracle (`choix`) doivent changer de la même façon. Ce sont des composants
  critiques : la modification est déléguée et reçoit une revue Opus. Pour D, l'oracle a déjà `choix="min"`.
- Le vérificateur est inchangé : il ne contrôle pas la minimalité.
- `choix_conjoint` n'appelle pas `compter/1`. La phase 1, ou l'optimisation, n'est donc pas interruptible par
  l'échéance (E1 du § 6.3 aggravé). Il faudrait instrumenter le nombre d'appels à `compatibles/5`.

**Recommandation formelle.** A est le plus petit changement qui rend la proposition 2 vraie pour toute politique, et elle
ne touche à `historique` que là où main est incomplet. G1 est le plus petit changement qui la rend vraie sans toucher à
main. Le choix entre les deux est le choix entre « main est complet pour la classe » et « main reste inchangé ». Il
revient à la propriétaire.

## 5. Ce qui reste non démontré

- (F4) et (M) sont établis par lecture du code, non par une preuve mécanisée. Le générateur les éprouve indirectement.
  Ils deviennent des invariants à tester :
  - les liens par sorte d'atome ;
  - l'égalité des ensembles de prémisses entre `premisse_niee`, `hypothese_d_appui` et les filtres ;
  - la monotonie en P de `classe_neg_` et de `nom_classe` ;
  - le filtre `Is \== []` d'INC-5 étendue.

  Un changement de l'un d'eux peut invalider le théorème 1.
- Le régime sous échéance ou délai (§ 6.3, E1 à E5) n'est pas couvert.
- T6 (le vérificateur accepte **toute** combinaison compatible) n'a pas été rejoué ici. Seules les preuves rendues sous
  six politiques ont été vérifiées.
- La fréquence de I sur les bancs de développement n'est pas mesurée. Le générateur de l'oracle ne l'atteint pas ; le
  mien rarement, sauf en mode focalisé.

## 6. Relevés finaux et fichiers

**Mode focalisé** (`GEN_FOCAL=1`, graine 77, 5 000 cas, `gen_focal_5000.txt`, ligne BILAN) :

| mesure | valeur |
|---|---|
| erreurs | 0 |
| rejets du vérificateur | 0 |
| écarts `rang_traduction_cumule` | **0** |
| écarts des politiques lexicales adverses | **0** |
| prédictions fausses du théorème 1 | **0** |
| certifications où une combinaison de L = 0 existe | 417 |
| incomplétudes de `historique` | 1 (cas 961, mixte : un `type`, deux `nom` ; prédiction juste) |
| changements de statut sous les politiques de nom (témoins) | 2 |

**Mode mixte** (graine 20261215, 12 000 cas, `gen_12000.txt`, ligne BILAN) :

| mesure | valeur |
|---|---|
| erreurs | 0 |
| rejets du vérificateur | 0 |
| écarts `rang_traduction_cumule` | **0** |
| écarts des politiques lexicales adverses | **0** |
| prédictions fausses du théorème 1 | **0** |
| certifications où une combinaison de L = 0 existe | 822 |
| incomplétudes de `historique` | 4 (toutes prédites) |
| changements de statut sous les politiques de nom (témoins) | 7 |

Total : 17 000 cas, 102 000 exécutions du noyau. Aucun contre-exemple au théorème 1 ni à son corollaire pour
`rang_traduction_cumule`. Les témoins montrent que le générateur atteint les changements de classe que le théorème
autorise (clé variable sur les candidats de nom).

Fichiers, sous ce dossier :
- `scripts/gen_classe.pl` : le générateur différentiel (`GEN_FOCAL=1` : le mode focalisé INC-5).
- `gen_12000.txt`, `gen_focal_5000.txt` : les sorties, une ligne par cas. Alertes : `ECART_LEX`, `ECART_RANG`,
  `PREDICTION_FAUSSE`, `REJET`, `ERREUR`. Mesures : `ecart_nom`, `incompletude_historique`.
- `scripts/ce_incompletude.pl` et `ce_incompletude.txt` : le cas mixte, la référence et « L = 0 d'abord » simulé.
- `scripts/ce_renommage.pl` et `ce_renommage.txt` : la dépendance du statut de `historique` aux identifiants.
- `scripts/oracle_premier_min_t2.py` et `oracle_premier_min_t2.json` : l'oracle, premier contre min, en tranche 2.
