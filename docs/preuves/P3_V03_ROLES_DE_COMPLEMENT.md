# Sûreté des rôles des compléments (noyau 0.5, spécification P3 v0.3, § 5)

Preuve écrite d'après la spécification et le code de la branche. Elle suppose le calcul complet (budget infini).
Elle n'est pas une preuve mécanisée : les tests (contre-modèles, mutations, différentiel) la contrôlent par ailleurs.
niv vaut 2 pour `etablie`, 1 pour `etablie_sous_hypotheses`, 0 sinon.

## 0. Notations

(G₀, Λ) est un graphe (NOYAU § 1). Les contrôles de `assertions:valider/2` donnent : les sites sont indépendants (un
`exclu` ne cite qu'un site, aucun site n'est ouvert sous condition), chaque domaine dom(S) est non vide, chaque valeur
`role(R)` d'un site a exactement un fait sous `[S = role(R)]`, les faits d'un site portent le même (V, L, E), et ce
complément est dans G₀. I(Λ), les lectures admissibles, est donc le produit des dom(S).

RôlesCert(X) : les rôles de G₀ de X et les faits décidés de X. ReqTous(N) : les rôles de G₀ de N, les faits décidés de N
**et** les `(R, E)` pour chaque `role(R)` dans dom(S), S un site de N.

Écart avec la spécification : la formule de ReqTous du § 3.3 ne nomme pas les faits décidés sans choix
(`fait_en([], …)`) de N. La définition de T_i, la direction (⇐) du lemme N et le contre-modèle R10 les exigent. Ils sont
inclus, ici et dans le code.

## 1. R0 : la décision locale est la vérité dans toute lecture

**Proposition.** f est décidé si et seulement si f est dans les faits de toute lecture admissible.

**Preuve.** Un fait sans contexte est dans toute lecture. Un fait sous `[S = role(R)]` est dans la lecture i si et
seulement si i(S) = role(R) ; les sites étant indépendants et dom(S) non vide, il est dans toute lecture si et
seulement si dom(S) = {role(R)}. Si un même fait apparaît sous plusieurs sites (deux sites d'un même complément), la
disjonction des contextes n'est une tautologie que si l'un d'eux l'est (sites indépendants) : la règle reste exacte. ∎

## 2. T1 : un rôle par un complément vaut dans toute lecture

**Théorème.** Un appui positif de `role(E, R, X)` qui passe par un complément vaut dans toute lecture admissible ; un
complément sans rôle décidé n'appuie aucun rôle.

**Preuve.** Les seules clauses d'appui positif de `role` sont (ρ1), qui ne lit que les `role/3` de G₀, et (ρ2), qui
exige un fait décidé et le complément. Par R0, ce fait est dans toute lecture. Ni `complement/3` ni un fait non décidé
n'ont de clause d'appui de `role`. Le vérificateur recalcule la décision et refuse un appui dont le fait n'est pas
décidé. ∎

La réciproque est fausse, et c'est voulu : une requête vraie dans toute lecture par des rôles différents selon la lecture
(preuve par cas) n'est pas certifiée.

## 3. T2 : conservativité

**Proposition.** Sur un graphe sans Λ, le noyau 0.5 rend les mêmes valeurs, appuis, prémisses, hypothèses et statuts que
le noyau avec `complement` (v0.2) ; sur un graphe sans Λ ni `complement`, ceux du noyau 0.4.

**Preuve.** Sans Λ, aucun fait n'est décidé et aucun site n'existe : (ρ2) est vide ; ReqTous(N) = les rôles de N et
RôlesCert(V) = les rôles de V, donc N1 certaine est la règle d'avant ; N1 possible demande un site, elle est vide. Seule
la version écrite dans la preuve change. ∎

## 4. Lemme N et la négation

**Lemme N.** V est un témoin de N dans toute lecture si et seulement si chaque requis de ReqTous(N) est satisfait par
RôlesCert(V), les compléments de N étant satisfaits par ceux de V.

**Preuve.** (⇐) Les requis de N dans la lecture i sont dans ReqTous(N) (la valeur `bot` n'impose rien), et
RôlesCert(V) est inclus dans les rôles de V sous i (R0). (⇒) Soit (R, E) de ReqTous(N) non satisfait par RôlesCert(V).
Si (R, E) vient d'un site S de N, choisir i(S) = role(R). Pour chaque site non décidé T de V, choisir une valeur autre
que role(R) vers la classe de E : elle existe, sinon dom(T) = {role(R)} et le fait serait dans RôlesCert(V). Les sites de
N et de V sont distincts et indépendants : i est admissible, et V n'y est pas un témoin. Les compléments ne dépendent
pas de la lecture. ∎

**Corollaire (l'affectation citée).** Le lemme vaut pour toute restriction des domaines à des parties non vides. Le noyau
construit A en prenant, site après site (ordre standard), la première valeur qui garde « non certain » sur les domaines
restreints : à chaque pas, une telle valeur existe (la non-certitude donne une lecture sans témoin, qui fournit la
valeur). A est donc la plus petite affectation, sans développer le produit des domaines.

**Négation possible.** Le noyau emploie la sur-approximation N1-poss′ : non certaine, et chaque requis certain de N
satisfait par un rôle possible de V. Elle n'ajoute que des hypothèses, jamais un appui ni une conclusion.

## 5. T3 : monotonie en la requête

**Théorème.** Soit A un atome `role` jumeau ou `complement`, et Q′ = `et([Q, A])`. Alors niv(Q′) ≤ niv(Q).

**Preuve.** Les appuis (ρ1) et (ρ2) sont de lien `egal`, sans lecture lexicale : ils n'entrent pas dans les lectures
conjointes (INC-1 à INC-6). Les appuis négatifs et les négations possibles de N1 ne dépendent que du graphe et de
l'événement, non de la requête : ceux d'une sélection restreinte sont un sous-ensemble de ceux de la sélection entière.
Les hypothèses `lecture_sans_negation` de Q sont donc parmi celles de Q′. ∎

**Corollaire.** Ajouter à une suffisante des jumeaux et des compléments, dans ses conjonctions, ne certifie jamais plus
qu'avant, sur aucun graphe (appliqué sous chaque branche de `ou`).

## 6. T4 : effet de Λ, et inclusion

**Proposition (effet).** Si Λ⁺ contient Λ, les effets sur une requête fixe sont : des appuis de `role` en plus (ρ2) ;
des appuis négatifs en plus quand un fait nouvellement décidé de V satisfait un requis de N ; des appuis négatifs ou des
négations possibles en moins ou en plus quand un site de N élargit ou restreint ReqTous(N). Λ n'est lu que par (ρ2) et
par N1. Un graphe plus informé peut donc rendre visible une contradiction (contre-modèle R7) : l'ajout au graphe
n'est pas monotone pour les seuls appuis négatifs, comme c'était le cas pour `complement` seul.

**Proposition (inclusion).** Si l'inclusion de Q1 dans Q2 est `oui` (NOYAU § 8), alors niv(Q1) ≤ niv(Q2) sur tout graphe
(G₀, Λ). L'homomorphisme du graphe canonique porte chaque atome `role` sur une structure qui l'appuie (ρ1 ou ρ2), que
Q2 évalue par la même relation ; prémisses, négations de N1 et lectures conjointes des images sont celles de Q1. Le
graphe canonique n'a pas de Λ : `inclusion.pl` n'a pas changé au-delà de `complement`. ∎

## 7. T5 et T6

**T5.** `portee`, `saillance`, `modalite`, `polarite`, `enonciateur` et les sorties de `normalisation.pl`, `scene.pl`
et `projection.pl` lisent G₀ seul ; G₀ ne dépend pas de Λ.

**T6.** La suffisante de la v0.3 est celle d'avant l'étage des rôles augmentée des jumeaux ; les détecteurs et les
corrections d'ensemble sont calculés avant cet étage ; la seule raison que l'étage ajoute est `role_non_decide(Site)`,
qui ne fait que retirer. « Avant l'étage » inclut la correction de la couverture du § 4.5 : par rapport à `main`, une
ligne peut perdre un mot couvert par un nom de rôle ou une préposition (effet de retrait seulement, mesuré à part). ∎

## 8. Ce qui n'est pas prouvé ici

- La diathèse (le producteur de Λ) n'est pas écrite : les propositions portent sur tout Λ conforme, non sur la
  correction d'une attribution de rôle.
- L'équivalence avec le moteur de référence et l'oracle reste à établir par le différentiel (spécification, § 8.2),
  écrit par d'autres.
