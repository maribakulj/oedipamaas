# Une architecture multilingue symétrique pour la confrontation aux notations (proposition 0.2, 26/12)

Statut : **proposition de spécification**, écrite par l'architecte formel avant toute implémentation. Elle répond à
l'arbitrage Q-F du 25/12 (option B, avec les réserves de MUL-25 : `docs/REGISTRE_DECISIONS.md`) et en donne la lecture
retenue par l'orchestrateur : **(B) sans la phrase « le libellé français ne sert plus qu'au diagnostic »**, remplacée
par la présente architecture. Cette lecture attend la confirmation de la propriétaire (`docs/ETAPE2_SENS_LIBELLES.md`,
§ 10.2). **Q-H est décidée le 26/12** (§ 9) : (A) à titre conservatoire, (C) comme orientation de fond. Elle ne modifie
ni le noyau, ni le vérificateur, ni l'oracle, ni l'interpréteur de référence.

*Révision 0.2 (26/12).* La fidélité binaire (fidèle, infidèle) de la 0.1 est remplacée par une **relation typée entre
une version et le concept de la notation** (§ 3). La 0.1 contenait une faute du côté négatif : elle joignait le F d'une
version « fidèle », c'est-à-dire seulement suffisante, ce qui permettait d'écarter à tort un code (contre-modèle au
§ 3.3). La 0.2 la corrige.

Elle s'appuie sur : `docs/ETAPE2_SENS_LIBELLES.md` (points, domaines, ⊥, cas : §§ 2, 4.9, 5) ;
`docs/INTERPRETATIONS_ADMISSIBLES.md` (supervaluation, définition 10, propositions 1 à 3) ; `docs/NOYAU_0_4.md`
(langues LT et LQ, lien R1 : § 3.1-3.3) ; `docs/ATTESTATION_ACCORD.md` et `docs/mesures/MESURE_ACCORD_2512.md` (la
PR #126) ; `docs/PRINCIPES_INTERPRETATION.md` 1.2 (P6 `autre_langue`).

## 0. En bref

1. **La notation est un objet conceptuel.** Chaque version linguistique de son libellé est une **source** qui la
   décrit, avec sa provenance. Aucune version n'est la notation, et aucune n'est la référence.
2. **Chaque version a une relation typée au concept** : équivalente, incomplète, plus générale, plus spécifique,
   erronée, ou absente (§ 3). Le type dit quelles preuves la version peut porter : positives, négatives, les deux ou
   aucune. Il est attesté, ou bien il reste une hypothèse, sur laquelle on supervalue.
3. **Une description de langue L est confrontée à chaque version.** Le noyau est appelé avec LT = L et LQ = la langue de
   la version. Les atomes sont des nœuds de concept, si bien que LQ ne compte plus que pour les atomes résiduels.
4. **Le statut d'un code** est une supervaluation sur les lectures de la description, les cas des versions (⊥ compris)
   et les **mondes de relation**, qui donnent un type à chaque version. Dans un monde, chaque version contribue la part
   de sa valeur que son type autorise, et les contributions se joignent par la jointure de Belnap (⊕). La définition 10
   s'applique ensuite sans changement.
5. **L'absence d'information n'est jamais une réfutation** (§ 3.4). Une version absente contribue N, le neutre de ⊕.
   Une divergence véritable demande un contenu qui dit autre chose.
6. **Symétrie (T6).** La règle est invariante par permutation des langues. Une asymétrie ne peut venir que des données
   attestées (inventaires, clôtures, types, provenance), et elle reste alors visible.
7. **⊥ n'est couvert que par une clôture (T4, T5).** Sans clôture d'un inventaire français, aucun code n'est `etabli`
   pour une description française, quelle que soit la version employée.

## 1. Les exigences, tirées des orientations

Les orientations de la propriétaire (§ 3 et § 4 de son message du 25/12 ; MUL-25, ATT-25 ; arbitrage du 26/12) donnent
sept exigences :
- **E1 (concepts).** On confronte des concepts, non des mots : les atomes de requête sont des nœuds de concept.
- **E2 (confrontation croisée).** Une description française peut être confrontée à la formalisation d'un libellé
  anglais, et réciproquement.
- **E3 (pas de langue de référence implicite).** Aucune règle ne nomme une langue. La richesse d'une ressource lexicale
  ne fonde aucune priorité. Une asymétrie, s'il y en a une, est déclarée par une provenance.
- **E4 (sources).** Chaque version est une source de connaissance, avec sa provenance. Sa fidélité, ses divergences et
  ses lacunes sont représentables.
- **E5 (divergence).** Une divergence entre versions est représentable. Une traduction n'est pas une équivalence :
  aucune correspondance n'est une identité de concept (Q-A).
- **E6 (désigner, désigné).** On distingue l'attestation qu'un mot **peut** désigner un concept (un lien lexical) de
  la détermination du concept **désigné** dans un contexte (un point et ses cas).
- **E7 (absence, divergence).** Une version peut être incomplète, plus générale, plus spécifique ou erronée, et ces cas
  se distinguent. Une absence d'information se distingue d'une divergence, et elle ne réfute rien.

## 2. Les objets

- **La notation N** est un concept c_N de K (`concept(icn(N))`). Son contenu n'est donné que par ses sources. Aucune
  relation de c_N à un synset n'est posée par la seule lecture d'un libellé.
- **Une version** est un couple (N, L) qui porte un libellé : `version_libelle(N, L, Texte, Provenance)`. La provenance
  dit l'édition d'Iconclass, le fichier et la lignée du texte : traducteur connu, ou dépendance possible à WOLF et au
  Wiktionnaire, comme dans `lignees_0_2` (`docs/ATTESTATION_ACCORD.md`, § 3). Λ_N est l'ensemble des langues
  considérées pour N, versions absentes comprises.
- **La formalisation d'une version** est Φ_N^L = (Q_N^L, P_N^L, R) : la suffisante compilée dans la langue L ; ses
  points de Δ (D1 de l'étape 2), chacun avec son domaine restant R(p), qui contient ⊥ si l'inventaire est ouvert ; et
  le certificat de la ressource de typage. Un **cas** de la version est une affectation ι^L ∈ ∏ R(p).
- **Les relations entre versions** R_N sont de trois espèces, jamais une identité :
  - `correspondance(N, P_u, P_v, Espece, Preuve, Fondement)` entre deux occurrences de deux versions. L'espèce est
    l'appariement vital du § 4.9.4 de l'étape 2, avec la contrainte de voisinage P_trad~ (une compatibilité, de fondement
    `hypothese`), ou un lien lexical typé (§ 7). Q-G diffère tout retrait : en V1, une correspondance ne restreint aucun
    domaine, et l'espace joint des cas est le produit ∏_L ∏ R(p).
  - `divergence_versions(N, L1, L2, Nature, Temoins)`, où **chaque côté a un contenu**. Nature vaut
    `lexicale(P_u, P_v, Type)` (une correspondance dont le lien lexical n'est pas une équivalence) ;
    `concepts(P_u, P_v)` (aucune valeur restante de l'une n'est voisine d'une valeur restante de l'autre) ;
    `ecart_versions(…)` (le relevé de `docs/ATTESTATION_ACCORD.md`, § 2.6) ; ou `non_inclusion(L1, L2)` (les deux
    suffisantes ne s'incluent pas au sens de NOYAU § 8, cas par cas).
  - `lacune_version(N, L, Objet)` : une **absence d'information**. Objet vaut `version` (aucun libellé dans L) ou
    `sans_correspondant(P)` (une occurrence pleine d'une autre version n'a pas de correspondance vitale dans L). La 0.1
    rangeait ce dernier cas parmi les divergences ; c'est une lacune.
- **La requête de N** est Q_N = ⟨Λ_N, (Φ_N^L)_L, R_N, T_N⟩, où T_N donne les types admissibles de chaque version (§ 3).

Une divergence et une lacune se **rapportent**. Elles n'excluent aucune valeur, ne choisissent aucune version et ne
donnent à aucune version un type : seule une attestation le peut (§ 3.2).

## 3. La relation d'une version au concept de la notation

### 3.1 Les six cas

On note ext(X) l'ensemble des œuvres admissibles qui satisfont X : ext(c_N) les œuvres qui représentent N,
ext(Q^L) celles qui satisfont Q_N^L(ι^L) dans le cas ι^L. Deux propriétés décident de tout :
- **(suf)** ext(Q^L) ⊆ ext(c_N) : la version est une condition suffisante de N ;
- **(néc)** ext(c_N) ⊆ ext(Q^L) : la version est une condition nécessaire de N.

La **portée** d'un type est l'ensemble des directions de preuve qu'il soutient : + si (suf), − si (néc). La
**contribution** d'une version à un monde garde, de sa valeur v_L = (t, f) (t : appui positif, f : appui négatif), la
part que sa portée autorise : π_ρ(t, f) = (t si + ∈ portée, sinon 0 ; f si − ∈ portée, sinon 0). La certification de
chaque part reste celle que le noyau a donnée à la version : la contribution d'un B filtré en V n'est pas certifiée.

| cas | condition | portée | contribution | exemple (46C1316141 sauf mention ; illustrations, non attestées) |
|---|---|---|---|---|
| **E** équivalente | (suf) et (néc) | +, − | (t, f) | pt « howdah (palanque no dorso de um elefante) », si c_N est le siège d'éléphant |
| **I** incomplète | omet une part du contenu de c_N ; voir ci-dessous | − (I∧) ou + (I∨) | selon la forme | fr « palanquin », au sens de litière portée à bras ou à dos d'animal : il omet la monture (I∧) |
| **G** plus générale | (néc), non (suf) | − | (0, f) | de « gedeckter Sattel oder Sitz auf dem Rücken eines Reittieres » (selle couverte ou siège sur le dos d'une monture) |
| **S** plus spécifique | (suf), non (néc) | + | (t, 0) | it « palanchino (sul dorso di un elefante) », si c_N admet aussi le chameau (WordNet : *a seat for riding on the back of a camel or elephant*) |
| **X** erronée | ni (suf) ni (néc), et un contenu qui dit autre chose | aucune | (0, 0) | fr « palanquin » au sens de WordNet (*a closed litter carried on the shoulders of four bearers*) ; le mot-clé cz « Jak se vede? » (« comment allez-vous ? ») de la même notation, hors des libellés formalisés |
| **A** absence d'information | aucun contenu | aucune | (0, 0) | aucun libellé es, nl ni fi pour 46C1316141 (des mots-clés seulement) ; le libellé fr ne dit rien de la monture |

**L'incomplétude a deux formes**, qui n'ont pas la même portée. I∧ omet une composante nécessaire (un participant, un
attribut, un lieu) : la version dit moins, donc ext(c_N) ⊆ ext(Q^L), et sa portée est −, comme G. I∨ omet une
alternative du concept (une tête « X et Y » qui vaut « X ou Y », comme 46C13161 « selle et bride (sellerie) », si une
version ne disait que « selle ») : ext(Q^L) ⊆ ext(c_N), et sa portée est +, comme S. Si elle omet les deux, sa portée est
vide. I se distingue de G et de S par le diagnostic : la version ne nomme pas un autre concept, elle en tait une part,
et cette part peut être donnée par une autre source citée (une autre version, l'en-tête 46C131614 « selle »). La
version complétée reçoit alors son propre type.

**Le type est relatif au cas.** Le même libellé fr « palanquin » est I∧ dans un cas et X dans l'autre. Le type est donc
attribué au couple (version, cas) : ρ(L, ι^L). Les exemples E et S montrent de plus que le type dépend de ce qu'est c_N :
pt et it sont équivalentes si c_N est le siège d'éléphant, plus spécifiques s'il admet le chameau. Le type ne se lit
pas dans le texte : il s'atteste (§ 3.2).

**Les liens lexicaux de la PR #126 sont du même ordre, un niveau plus bas.** Leurs 13 inclusions (`docs/mesures/
MESURE_ACCORD_2512.md`, § 2) relient un mot à un concept de WordNet, non une version à c_N : « chaire » → *pulpit* (G),
« hangar » → *hangar* d'aviation (S). Une version dont le seul mot est « hangar », pour une notation du hangar
d'aviation, serait G si la clôture du mot était connue. Ces cas illustrent les types ; ils n'attestent aucune relation de
version.

### 3.2 Les types admissibles, et les mondes de relation

- **T_N(L, ι^L)** est l'ensemble des types admissibles de la version L dans le cas ι^L.
  - A, si L n'a aucun libellé pour N, ou un libellé vide. C'est un fait, constaté mécaniquement, jamais une hypothèse.
  - Sinon, par défaut, {E, I∧, I∨, G, S, X} : le type est une hypothèse (option A de Q-H, § 9).
  - Une attestation (option C, § 9) le restreint : `relation_version(Portee_N, L, Cas, Types, Fondement)`, où Portee_N
    est une notation ou une branche, Cas un critère sur ι^L, et Types une partie non vide de {E, I∧, I∨, G, S, X}.
    Deux attestations qui se contredisent donnent l'union de leurs types, rapportée : aucune n'est choisie.
- **Le postulat F± (précision du postulat F∨ de la 0.1).** Dans tout monde de relation, au moins une version a la portée
  + et au moins une a la portée − ; une version E suffit aux deux. C'est la définition de la tâche : un code est le sujet
  que décrivent ses libellés. F∨ (« au moins une version est fidèle », fidèle voulant dire suffisante) ne demandait que la
  portée + ; la 0.1 joignait pourtant les F, ce qui supposait la portée − sans la poser. F± est son propre dual (S ↔ G),
  ce que demande la proposition 3. Il ne change aucune conclusion positive de (A) (§ 4). Sans la partie −, aucun code
  ne serait `ecartee` par ses libellés. **Point à confirmer (O2)** : la propriétaire a validé (A), c'est-à-dire F∨ seul ;
  F± en est la lecture qui rend les réfutations sûres.
- **Un monde de relation** τ donne à chaque version L un type τ(L) ∈ T_N(L, ι^L) et satisfait F±. Si aucun τ n'existe
  (toutes les versions attestées X, par exemple), le statut est `aucune_interpretation`.

### 3.3 La direction des preuves : vérification des deux énoncés

**Lemme R.** Dans un monde w, si la version L a un appui positif certifié et + ∈ portée(τ(L)), l'œuvre représente N.
Si elle a un appui négatif certifié et − ∈ portée(τ(L)), l'œuvre ne représente pas N.
*Preuve.* Un appui certifié de Q^L est vrai de l'œuvre sous les prémisses des propositions 1 (sûreté positive) et 2
(sûreté négative) d'INTERPRETATIONS. L'œuvre est donc dans ext(Q^L), ou hors de cet ensemble. (suf) ou (néc) conclut. □

**« Une version plus générale soutient seulement les preuves négatives » : vrai**, avec trois précisions. (1) G est
strict : il existe une œuvre admissible dans ext(Q^L) hors de ext(c_N), donc le V de Q^L ne dit rien de N.
(2) L'énoncé vaut pour un cas ι^L, non pour un libellé (« palanquin »). (3) Le F n'est sûr que sous les prémisses de
la proposition 2. **« Une version plus spécifique soutient seulement les preuves positives » : vrai**, par dualité.
**Une précision sur X :** une version erronée ne soutient rien, même si son concept est disjoint de c_N. Les requêtes sont
existentielles, et une même œuvre peut montrer un palanquin et un howdah : la disjonction des concepts ne donne pas
celle des œuvres.

**Le contre-modèle de la 0.1.** N = 46C1316141, c_N le howdah de WordNet (éléphant ou chameau). Une seule version, it
« palanchino (sul dorso di un elefante) », déclarée fidèle (options B ou C de la 0.1). Description : « un howdah sur un
chameau », avec l'incompatibilité certaine de chameau et d'éléphant. Q^it vaut F, donc v(w) = F dans l'unique monde, et
le code est `ecartee` alors que l'œuvre représente N. Dans la 0.2, it est S : sa contribution est (0, 0), et rien n'est
écarté.

### 3.4 L'absence n'est pas une réfutation ; une divergence n'est pas une absence

**Proposition A1 (une version absente ne fait rien).** Si τ(L) = A, la contribution de L est N dans tout monde. Comme N
est le neutre de ⊕, retirer L ne change ni la valeur ni la certification d'aucun monde. Une version absente ne produit
donc jamais F, ni B, ni ?. De plus, si τ(L) = A dans un monde, il vaut A dans tous (c'est un fait), et F± ne peut pas
reposer sur L.

**Proposition A2 (un aspect tu ne fait rien).** Si une composante a de c_N n'est représentée par aucun atome de Q^L, aucun
appui négatif de Q^L ne repose sur a. *Preuve.* Le noyau construit l'appui négatif d'une requête à partir des appuis
négatifs de ses atomes (NOYAU § 4) ; a n'en a aucun. C'est une prémisse sur le noyau, testée par la propriété P-A2
(§ 10). L'omission rend la version I∧ : son V n'est plus utilisable, parce qu'il n'est plus suffisant, et non parce que
le silence réfuterait a. Ses F restent valides, puisque (néc) tient. □

**Proposition A3 (aucune réfutation par les données).** Aucune règle ne donne le type X, ni une `divergence_versions`, à
partir d'une absence. X demande une attestation qui cite un contenu de la version disant autre chose ; une divergence
demande un témoin de contenu de chaque côté. Le chargeur refuse les deux sans ce témoin. Une absence donne une
`lacune_version`, et rien d'autre.

**Conséquence : l'absence ne produit jamais de F.** Par A1, A2 et A3, aucune part négative d'un monde ne vient d'une
version absente ni d'un aspect tu. Un F vient toujours d'un atome nié d'une version qui a la portée − dans ce monde.

**Une divergence véritable se distingue de l'absence, à deux niveaux.** (a) Entre une version et c_N : le type X, attesté
sur un contenu. (b) Entre deux versions, pour une description : un monde où l'une contribue t = 1 et l'autre f = 1, ce
qui donne B. Par A1, une absence ne contribue jamais ni t ni f : elle ne donne jamais B, et elle n'entre dans aucune
`divergence_versions`. Les deux n'ont pas non plus le même effet sur la révision : une lacune disparaît quand un libellé
apparaît ; un X ne change que par une nouvelle attestation.

**Le concept, encadré.** Dans un monde τ, ⋃_{L : + ∈ portée} ext(Q^L) ⊆ ext(c_N) ⊆ ⋂_{L : − ∈ portée} ext(Q^L). C'est ce
que les versions disent de c_N, sans qu'aucune fasse autorité. Formaliser le concept, c'est resserrer cet encadrement
par des types attestés. Une version E le ferme.

## 4. La confrontation, et le statut d'un code

Soit D une description de langue L_D, avec ses lectures I_D, et N une notation.

**Un monde** est w = (i, ι, τ), avec i ∈ I_D, ι = (ι^L)_{L∈Λ_N} un cas joint admissible, et τ un monde de relation
(§ 3.2). Le type ne dépend que de la version et de son cas, jamais de la lecture de D.

**La valeur d'une version dans un monde.** v_L(w) ∈ {V, F, B, N} est la valeur de Belnap de Q_N^L(ι^L) sur G_i :
- si un atome ancré (§ 5.2) de Q_N^L a la valeur ⊥ en ι^L, la requête n'a aucun appui positif, sans appel au noyau
  (étape 2, § 5.2). Sa partie négative n'est pas nulle en général : un autre atome peut être nié avec certitude.
  **Point ouvert O1** : la calculer, par exemple par l'appel du noyau sur la requête privée de ses atomes de valeur ⊥,
  après une preuve que ce calcul sur-approche les appuis négatifs. En attendant, elle est **inconnue**, notée ?. Ce ?
  ne compte que si − ∈ portée(τ(L)) : sinon la contribution est (0, 0), connue. Un monde qui contient un ? qui compte
  n'est pas calculé, et le statut est `incomplet` (ligne 2 de la définition 10), jamais `etabli` ;
- sinon, c'est la valeur que donne le noyau, appelé par `satisfaire(K_D, G, Q_N^L(ι^L), [langue_requete(L) | Opts], R)`.
  La langue du texte est LT = L_D. K_D est le K nommé de la description (§ 8).

**La valeur d'un monde** est la jointure des contributions : v(w) = ⊕_{L∈Λ_N} π_{τ(L)}(v_L(w)). ⊕ est la jointure de
Belnap dans l'ordre de l'information, composante par composante : N est le neutre, V ⊕ F = B. Deux versions qui se
contredisent, l'une de portée +, l'autre de portée −, donnent B : c'est la divergence au niveau d'une description (E5).

**Le profil et le statut.** Le profil de N pour D est Π = (v(w), certification de w) sur l'ensemble des mondes. Un monde
est positif certifié (dans I^E) si v(w) = V et qu'une contribution positive y est certifiée sans hypothèse ; de même,
négatif certifié. **Le statut du code est Syn(Π), par la définition 10** (INTERPRETATIONS § 3.5), sans changement.

**Sous (A), la règle se lit simplement.** Si aucun type n'est attesté, le code est `etabli` si et seulement si chaque
version non absente est `etablie` dans tous ses cas, sans hypothèse, et qu'aucune n'a d'appui négatif ni de valeur ?.
*Preuve.* (⇐) Dans tout monde, F± donne une version de portée +, dont la contribution est un V certifié ; aucune ne
contribue f ni ?. (⇒) Pour chaque version L, le monde où τ(L) = E et où les autres sont X satisfait F± ; il demande que
v_L soit un V certifié, sans F ni ?. □ Dualement, le code est `ecartee` si et seulement si chaque version non absente
l'écarte dans tous ses cas, avec certitude, sans appui positif. Sous (A), la règle exacte et l'approximation par version
de la 0.1 coïncident. Elles diffèrent dès que des types sont attestés : le statut rendu dit alors laquelle a été calculée.

**Ce qui ne change pas.** INV-NEC : la condition nécessaire ne fonde aucune réfutation. D7 : aucune contrainte ne relie
D et Δ. INV-Δ1, INV-Δ4 : ⊥ n'est jamais exclu. La préférence n'est pas appelée. L'ordre des mondes est l'ordre standard,
sans classement.

## 5. Clôture, ⊥, et le verdict sur « un code français `etabli` sans clôture »

### 5.1 La clôture dans un périmètre explicite (Q-C, 25/12)

Une **clôture** est la déclaration cloture(L, Cat, Lemmes, Usage, Justification, Mesure, Fondement), compilée en
`exhaustif(sens(L, Cat, W))` pour W dans Lemmes, et seulement dans un K nommé dont l'usage est dans Usage (§ 8). Hors de
son périmètre, elle est une `hypothese(inventaire_non_atteste, …)`, citée, jamais certaine. Elle sert à cinq endroits :
le domaine d'un point de Δ (⊥ retiré) ; le lien R1 côté D (NOYAU_0_4 § 3.2) ; la certitude d'une négation (§ 3.3) ; la
détermination `mono(W)` (§ 7) ; le filtrage T2~ de C-trad (étape 2, § 4.9.3). Au 26/12, aucune clôture n'est
justifiée, ni anglaise ni française.

**La règle des clôtures** (périmètre, justification, méthode de qualification, limites, révisabilité ; refus de toute
clôture arbitraire : message de la propriétaire du 26/12, § 3) **est traitée dans un autre fil.** Elle n'est pas
spécifiée ici. Ce document n'en suppose que la forme ci-dessus.

### 5.2 Les deux théorèmes

Un atome de requête est **ancré** si tout appui positif qu'il peut recevoir est un lien depuis une occurrence de D :
`type`, `evenement` et `propriete` par R1 ou R2, un nom par une désignation `designe`. Un **point de D** est une
occurrence pleine, un nom propre ou une préposition. Son domaine contient ⊥ sauf clôture : d'un inventaire de sens,
d'une désignation (`exhaustif(designe(LT, C))`), ou par construction (la table finie des relations, décision 35).

**Lemme 0 (⊥ côté D).** Supposons I_D ≠ ∅, tous les points lexicaux et de désignation de D ouverts, et les
contraintes d'identité de D posées entre points d'une même dimension (c'est le cas de la coréférence et de l'identité
dite, INTERPRETATIONS § 3.3). Alors l'interprétation i_⊥, qui donne ⊥ à ces points et garde ailleurs les valeurs d'une
interprétation admissible, est admissible. *Preuve.* Une contrainte de compatibilité n'interdit aucun tuple qui
contient ⊥, puisqu'on ne sait rien de ⊥ : c'est D3 de l'étape 2, lu côté D, et INTERPRETATIONS § 3.2. Une contrainte
d'identité entre deux points ouverts admet (⊥, ⊥). Aucune contrainte ne relie un point de D à un point de Δ (D7). □

**Théorème T4 (pas d'établissement sans clôture côté description).** Supposons que tout point de D qui ancre un appui
positif possible ait un domaine ouvert, et que toute suffisante de N ait au moins un atome ancré. Alors N n'est pas
`etabli` pour D, quels que soient les versions, leurs clôtures et leurs types.
*Preuve.* Prenons i_⊥ (lemme 0), un cas joint et un monde de relation quelconques. Sous ⊥, aucun lien positif : chaque
v_L a t = 0. Le filtre π_ρ ne crée aucun t, donc v(w) a t = 0 : il n'est ni V ni B. Ce monde n'est pas positif, et la
ligne 4 de la définition 10 ne vaut pas. □
Le noyau le dit déjà à sa manière : R1 porte `sens_inventorie(O, W)` tant que `exhaustif(sens(LT, Cat, W))` n'est pas
certain, ce qui donne au mieux `etablie_sous_hypotheses`. Cette hypothèse est la trace du monde i_⊥.

**Théorème T5 (⊥ côté libellé).** N n'est `etabli` pour D que si, dans tout monde de relation τ, une version de portée +
a tous les points de ses atomes ancrés clos par une clôture certaine. Sous (A), cela veut dire : **toutes** les versions
non absentes, et non attestées X.
*Preuve.* ⊥ n'est jamais exclu (INV-Δ4), et une correspondance P_trad~ n'interdit aucun couple qui contient ⊥ (étape 2,
§ 4.9.3). On choisit un cas joint qui donne ⊥ à un point ouvert de chaque version qui en a un. Dans un monde τ où toutes
les versions de portée + ont un point ouvert, toutes les contributions ont t = 0. Sous (A), pour une version L ouverte,
le monde où τ(L) = E et où les autres sont X est un tel monde. Une clôture qui n'est pas certaine retire ⊥ du calcul,
mais le certificat du cas la cite (étape 2, § 5.3) : le cas n'est pas dans I^E. □

### 5.3 Le verdict

**Non : sans clôture d'inventaire, un code français ne peut pas être `etabli`.** Précisément :
1. **Il y a deux clôtures en jeu, et non une.** Côté D, il faut la clôture de l'inventaire français du mot de la
   description (T4). Aucune version, anglaise ou autre, ne la remplace. Côté Δ, il faut la clôture des points d'une
   version (T5).
2. **Côté Δ, la clôture peut être celle d'une autre version**, mais seulement dans les mondes où c'est elle qui porte la
   preuve positive, donc si les types sont attestés (option C). Il faut de plus, si la version française garde la portée
   −, que la partie négative de son cas ⊥ soit calculée (O1, § 4).
3. **Conséquence pour Q-F et Q-H.** Sous (A) et sous la lecture stricte de Q-C (Q-C' (a)), aucun code n'est `etabli`
   pour une description française en V1, ni aucun code d'une notation qui a un libellé français, même pour une
   description anglaise.

**Les contre-exemples cherchés, et pourquoi ils n'en sont pas :**
- *Une autre version couvre le cas.* Elle ne couvre que le ⊥ de Δ (point 2 ci-dessus). Le ⊥ de D reste (T4).
- *Le repli D20, `mot(L, W)`.* Le noyau relie sans hypothèse `mot(fr, W)` à un atome `type(X, W)` de même langue et de
  même mot, quand W n'a aucun sens dans K (NOYAU_0_4 § 3.1-3.2). Il est bloqué de deux façons : les atomes de requête
  sont des nœuds de concept, et un repli n'atteint aucun nœud ; un point de libellé sans sens a pour domaine {⊥}
  (INV-Δ1 ; étape 2, § 5.2, `point_non_ferme`). Le même repli ne relie jamais deux langues : `mot(fr, W)` ≠
  `mot(en, W)`, même pour une graphie commune (N3, § 10).
- *Une désignation.* Un nom propre est un point de D dont le domaine est ouvert sans `exhaustif(designe(LT, C))`
  certain. C'est une clôture d'un autre inventaire, non une exception.
- *Un atome de relation.* La table de la décision 35 est finie et déclarée : c'est une clôture par construction. Une
  suffisante faite des seules relations serait un contre-exemple formel à « sans aucune clôture ». Qu'il n'en existe pas
  dans l'index est à **contrôler mécaniquement**, et ce contrôle est délégable.
- *Une autre occurrence de D qui type la même entité* (« un oiseau, un pinson »). Elle ne couvre i_⊥ que si son propre
  inventaire est clos.
- *Un sens fixé par le lecteur* (`au_sens/3`, la sélection contextuelle B2-Lesk). Une sélection est une préférence, et
  ne retire pas ⊥. Fixer un sens sans exclusion viole (S_I) (INTERPRETATIONS § 2.6).

## 6. La symétrie : aucune langue n'est privilégiée

Une **permutation des langues** π renomme les langues dans toutes les données : les libellés, les faits `sens(L, …)`,
les clôtures et leurs périmètres, les fondements, les provenances, les attestations de type, les correspondances, les
lacunes et la langue de la description. On note π·X l'image d'une donnée X.

**Conditions de la règle.**
- (C1) Chaque définition est paramétrée par la langue et n'en nomme aucune : compilation, ressource de typage, noyau
  (LT et LQ sont des paramètres, NOYAU_0_4 § 3.1), vérificateurs.
- (C2) Les relations entre versions sont symétriques. La vitalité d'une arête d'un graphe biparti ne dépend pas du côté
  de chaque sommet. N est symétrique (étape 2, § 4.9.2). La contrainte P_trad~ est la même dans les deux sens.
- (C3) T_N se calcule à partir de faits (l'absence d'un libellé) et d'attestations attachées à des couples (N, L) ou
  (branche, L), transportés par π. Le défaut ne dépend pas de la langue. Le filtre π_ρ ne dépend que du type. F± ne
  nomme aucune langue.
- (C4) ⊕ est commutative et associative. La définition 10 ne nomme aucune langue.

**Théorème T6 (invariance).** Sous (C1) à (C4), pour toute permutation π, Syn(Π(π·N, π·D)) = Syn(Π(N, D)).
*Preuve.* L'application w = (i, ι, τ) ↦ π·w = (π·i, π·ι, τ ∘ π⁻¹) est une bijection des mondes de (N, D) sur ceux de
(π·N, π·D). Pour les lectures et les cas, c'est (C1) et (C2). Pour les mondes de relation, c'est (C3) :
τ(L) ∈ T_N(L, ι^L) si et seulement si (τ ∘ π⁻¹)(π(L)) ∈ T_{π·N}(π(L), π·ι^L), et F± est préservé. Par (C1),
v_{π(L)}(π·w) = v_L(w), la certification se transporte, et le filtre est le même puisque le type l'est. Par (C4), la
jointure des contributions est la même. Le profil de (π·N, π·D) est l'image de celui de (N, D) par une bijection qui
garde valeurs et certifications : Syn est le même. □

**Ce que T6 dit, et ce qu'il ne dit pas.** La règle ne privilégie aucune langue. Les **données** peuvent le faire : une
clôture anglaise peut être justifiée avant une française, et une version d'origine peut être documentée. Cette
asymétrie se lit alors dans les fondements cités, non dans la règle (E3). Ce qui romprait T6 : une constante de langue
dans une règle ; un type par défaut pour une langue nommée ; une attestation fondée sur la richesse d'une ressource
lexicale (§ 9, C3) ; un ordre des versions qui changerait un statut ; une borne de cas comptée pour une seule langue.

## 7. Les liens lexicaux de la PR #126 : des liens typés entre mots

- **Ce qu'ils sont.** `lien_lexical(L1:Mot1[:SensSource], L2:Mot2, Type, Temoins, Statut)`, où Type vaut
  `equivalence_traduction`, `generalisation`, `specialisation` ou `compatibilite`. Le type vient d'un jugement, et le
  statut est `proposee` tant qu'aucune attestation ne le change. Ils relient des **mots**, ou des sens de dictionnaire,
  de deux langues. C'est le pas (1) de `docs/ATTESTATION_ACCORD.md` § 2.3. Leurs types sont, au niveau des mots, ceux
  du § 3.1 ; ils ne donnent pourtant aucun type de version.
- **Ce qu'ils ne sont jamais.** Une identité de concept (`meme_concept`) ; un fait `sens(L, Cat, W, C)` certain ; une
  clôture ; une prémisse d'exclusion ; une attestation de `relation_version`. Le rattachement de W à un concept (le pas
  (2), `mono(W)`) est une assertion distincte. La mesure de la PR #126 la réfute comme détermination d'une équivalence
  sur son périmètre : 25 non-équivalences sûres sur 200, dont 13 inclusions, et 0 faux.
- **Leur place.**
  - Dans les correspondances entre versions, ils sont une source d'arête de plus pour l'appariement. Comme la vitalité
    n'est pas monotone (étape 2, § 4.9.4), le graphe qui les contient est une lecture de plus, et une arête n'est
    appariée que si elle est vitale dans toutes les lectures. Ajouter cette source ne crée donc aucun retrait seule.
  - Dans les divergences : une correspondance dont le lien n'est pas une équivalence donne
    `divergence_versions(…, lexicale(P_u, P_v, Type), …)`.
  - Dans les préférences : l'ordre des propositions, jamais le statut.
  - Jamais côté D pour choisir un sens dans un texte (E6) : « peut désigner » n'est pas « désigne ici ».

## 8. Ce que l'architecture demande au noyau, et à K

**Au noyau : rien de nouveau.** Une revue ciblée de la langue de requête suffit. Elle porte sur des propriétés
existantes, à tester d'après cette spécification :
- (N1) LT ≠ LQ est admis : l'option `langue_requete(LQ)` est obligatoire, et le vérificateur reçoit LQ en argument
  (V2, `langues(LT, LQ)`).
- (N2) **Invariance en LQ.** Pour une requête dont tous les atomes sont des nœuds de concept, le statut et la preuve
  ne dépendent de LQ que par le terme `langues(LT, LQ)`, puisque `Noeuds(LQ, Cat, T) = {T}` quand `K:concept(T)`.
- (N3) Un atome résiduel à lemme se lit dans LQ. Il ne certifie jamais (étape 2, § 5.2). Un repli `mot(LT, W)` ne
  relie jamais deux langues (§ 5.3).
- (N4) Une clé de nom se lit dans LQ (`designe(LQ, Kq, J)`). La rencontre avec la description passe par l'identifiant
  de l'individu, qui ne dépend d'aucune langue.
- (N5) R1 lit `exhaustif(sens(LT, Cat, W))` dans le K nommé de l'appel. C'est par ce K que passe le périmètre d'usage
  des clôtures côté D.
- (N6) L'appui négatif d'une requête est construit à partir des appuis négatifs de ses atomes (prémisse de A2).

**À K :**
- (K-a) les versions et leur provenance, `version_libelle/4`, avec la lignée de chaque traduction quand elle est connue ;
- (K-b) les attestations de type, `relation_version/5` (§ 3.2), avec leur fondement daté et leur périmètre ; le type A
  n'est jamais déclaré, il se constate. Les faits `fidelite/3` et `infidelite/3` de la 0.1 sont retirés ;
- (K-c) les clôtures dans un périmètre, `cloture/7` (§ 5.1), dans la forme que fixera le fil des clôtures. Elle demande
  un K nommé par usage : le K des libellés pour la ressource de typage, celui des descriptions pour le noyau ;
- (K-d) les liens lexicaux typés (§ 7), séparés des faits `sens/4` ;
- (K-e) des nœuds de concept indépendants des langues. Le concept d'une notation, `icn(N)`, est un nœud ; K **peut**
  accueillir des concepts qui ne sont pas des synsets (ceux de l'AAT, par exemple), avec leur provenance. C'est permis,
  non requis en V1 ;
- (K-f) aucune règle de K ne nomme une langue. Un fondement dépend d'une ressource ou d'une attestation, non d'une langue.

**À la couche Iconclass** (l'adaptateur) : construire Q_N à partir des versions ; énumérer les mondes (au plus 4 portées
par version : {+, −}, {+}, {−}, ∅), ou appliquer la lecture simple de (A) au § 4 en la déclarant ; et sortir, pour
chaque code, les valeurs et contributions par version et par monde, les types supposés ou attestés, les divergences,
les lacunes et les attestations citées. Une borne B s'applique au produit des cas et des mondes ; au-delà, le statut est
`incomplet`, raison `borne_des_cas(B)`.

## 9. Garanties, et la décision Q-H

**Ce qui est gardé.**
- La sûreté positive (proposition 1) et la sûreté négative (proposition 2), sous leurs prémisses et sous F± (lemme R).
- ⊥ n'est jamais retiré ; D7, INV-Δ1, INV-NEC tiennent.
- L'absence de priorité de signe (proposition 3) : ⊕, la définition 10 et F± sont invariants par la dualité V ↔ F,
  S ↔ G, I∧ ↔ I∨.
- La symétrie des langues (T6).
- **La prudence, sous deux formes.** (P1) Ajouter une version dont T contient X ne crée jamais un `etabli` ni un
  `ecartee` : chaque ancien monde, prolongé par X, est un nouveau monde de même valeur, et un statut certifié doit
  valoir dans tous les mondes. Ajouter une version absente ne change rien (A1). (P2) Élargir un T_N, en retirant ou en
  affaiblissant une attestation, ajoute des mondes et ne crée donc jamais un `etabli` ni un `ecartee`. P1 et P2
  supposent que l'ancien ensemble de mondes n'est pas vide : depuis `aucune_interpretation`, tout statut peut naître. Une révision par
  retrait est toujours sûre. Une révision qui restreint un T_N peut créer un statut certifié : elle est citée.
- Une divergence est représentée à trois niveaux : le lien lexical, le type X, la valeur B dans un monde. Une lacune
  l'est à part.

**Ce qui est perdu.**
- Le raccourci « libellé anglais = définition ». Sous (A), un code anglais exige aussi que la version française
  l'établisse. En V1, avec ⊥ français, aucun code d'une notation qui a un libellé français n'est `etabli`.
- Une partie de l'exactitude, si l'on calcule l'approximation par version quand des types sont attestés (§ 4).
- Du temps de calcul : |Λ_N| fois plus d'appels au noyau, au plus ; l'énumération des mondes est hors du noyau.

**Q-H. La fidélité des versions : décidée par la propriétaire le 26/12.** Texte de la décision, verbatim :

> « Je valide l'option A comme solution conservatoire, puis l'option C comme orientation de fond. Je ne souhaite pas que
> l'anglais devienne implicitement la langue de référence au seul motif que les ressources lexicales anglaises sont plus
> riches. Les différentes versions linguistiques doivent être considérées comme des sources de connaissances, dont la
> fidélité, la provenance et les éventuelles divergences sont représentables. Une version linguistique peut être
> incomplète, plus générale, plus spécifique ou erronée. Il faut distinguer ces différents cas. L'objectif doit être de
> formaliser le concept associé à la notation, et non de choisir arbitrairement une traduction qui ferait autorité. Il
> faut également distinguer une divergence véritable d'une simple absence d'information dans une version linguistique.
> L'absence d'une information ne constitue pas sa réfutation. »

- **(A), à titre conservatoire, s'applique dès maintenant.** Aucun type n'est attesté : T_N(L, ι^L) vaut
  {E, I∧, I∨, G, S, X} pour toute version non absente. Sous F± (O2), un code n'est `etabli` que si chaque version
  l'établit, et `ecartee` que si chaque version l'écarte (§ 4).
- **(C), comme orientation de fond.** Une version reçoit un type par une attestation. Pour s'appliquer, (C) demande :
  - (C1) **une provenance vérifiable, par notation ou par branche.** Le fondement d'une `relation_version` est une
    documentation de l'éditeur (la version d'origine d'une notation, quand Iconclass la documente) ou une relecture
    humaine, nommée et datée. Pour une branche, la liste des notations couvertes est figée à la déclaration, et la
    relecture est qualifiée sur un tirage de la branche, avec un critère fixé avant la mesure ;
  - (C2) **la révisabilité.** Une attestation est datée et identifiée ; une révision en ajoute une nouvelle, qui la
    remplace, sans effacer l'ancienne. Le statut d'un code cite les attestations qu'il emploie, et une révision le fait
    recalculer, l'ancien résultat restant au journal. Un retrait est toujours sûr (P2) ;
  - (C3) **des fondements interdits** : une sortie du moteur ; une divergence ou une lacune calculée ; la richesse ou la
    couverture d'une ressource lexicale (c'est le refus de la propriétaire : l'anglais ne devient pas la référence parce
    que ses ressources sont plus riches) ; un nom de langue ;
  - (C4) **un type, non une fidélité globale** : l'attestation dit E, I∧, I∨, G, S ou X, cas par cas. X demande un
    contenu cité. A ne s'atteste jamais.
- *Caduc.* L'option (B) ; les ensembles Fid_N et Infid_N de la 0.1 ; la fidélité binaire.
- **Point à confirmer (O2).** F± comme lecture de « F∨ seul » (§ 3.2).
- **La règle des clôtures** relève d'un autre fil (§ 5.1).

**Q-C' (rappel, étape 2 § 10.2).** La lettre de Q-C (« jamais en V1 » pour le français) et son commentaire (« toute
clôture justifiée dans un périmètre explicite ») ne disent pas la même chose. Tant que la lecture stricte s'applique, T4
ferme toute certification française en V1, quelle que soit l'application de (C).

## 10. Propriétés à tester (sur des K et des notations construits d'après cette spécification)

Ces tests sont délégués. Celui qui implémente ne les écrit pas, et aucun attendu n'est tiré d'une sortie du moteur.

**Un test par cas** (une notation construite à deux versions, L1 attestée E, L2 de type attesté ρ ; des descriptions
qui rendent Q^{L2} vrai, faux, puis contradictoire) :
- **E.** Le V et le F de L2 passent dans la jointure ; un F de L2 contre un V de L1 donne B.
- **I∧.** Comme G ; de plus, une description qui ne dit rien de la composante omise ne reçoit aucun F de L2 (P-A2).
- **I∨.** Comme S.
- **G.** Le V de L2 ne contribue rien ; son F contribue : si L1 vaut N et que le F de L2 est certifié, le code est
  `ecartee`.
- **S.** Le F de L2 ne contribue rien ; son V contribue. Le contre-modèle du § 3.3 (« un howdah sur un chameau ») n'est
  pas `ecartee`.
- **X.** Ni le V ni le F de L2 ne contribuent ; une `divergence_versions` est rapportée, avec un témoin de contenu.
- **A.** Le profil, avec et sans la version absente, est le même, valeur par valeur et certificat par certificat, à la
  liste des lacunes près ; aucune `divergence_versions` ne la cite.

**Mutants à refuser :**
- **M-abs (l'absence comme réfutation).** Une version absente, ou un aspect tu, contribue f = 1 (ou reçoit le type X).
  Il doit être tué par le test A et par P-A2.
- **M-0.1 (la faute de la 0.1).** Le F d'une version de portée + seule passe dans la jointure. Il doit être tué par le
  test S.
- **M-sign.** Une règle qui ne garde que F∨ (portée + seule) : aucun `ecartee` n'est alors possible. Il doit être tué
  par le test de dualité.

**Les propriétés de l'architecture :**
- **T6, échange des langues.** Permuter en et fr dans toutes les données, attestations de type comprises, donne le même
  statut, et des valeurs par version permutées.
- **Dualité (proposition 3).** Échanger V et F dans les valeurs, et S ↔ G, I∧ ↔ I∨ dans les types, donne le statut dual.
- **T4.** Une description dont aucun point n'est clos n'a aucun code `etabli`, sur des requêtes de toutes formes,
  quels que soient les types. Mutant à refuser : un `etabli` dont un lien R1 porte `sens_inventorie`.
- **T5.** Sous (A), une version qui a un point ouvert empêche `etabli`. Si L1 seule est attestée de portée +, elle doit
  être close.
- **Prudence (P1, P2).** Sur des cas aléatoires, à graine fixe écrite dans le test, avec au moins 1 000 essais :
  ajouter une version dont T contient X, ou élargir un T_N, ne fait jamais apparaître un `etabli` ni un `ecartee`.
- **Lecture simple de (A).** Sur les mêmes essais, sans attestation, l'énumération des mondes et la règle par version
  du § 4 donnent le même statut.
- **N2.** Une même requête à nœuds, appelée avec LQ = en et LQ = fr, donne la même preuve au terme `langues/2` près.
- **N3.** `mot(fr, W)` n'atteint jamais `mot(en, W)`.
- **Chargeur.** Il refuse un `lien_lexical` qui produirait `meme_point/3` ou un fait `sens/4` certain ; une
  `relation_version` de type X sans contenu cité ; une `relation_version` de type A ; une `divergence_versions` dont un
  côté n'a pas de contenu.

## 11. Premier cas réalisable

- **Notation.** 46C1316141 (howdah), sous 46C131614 « selle ». Versions formalisées : en « howdah » et fr « palanquin »,
  les deux langues du moteur. Les autres versions (de, it, pt, jp, cz) restent des illustrations.
- **Données.** Le K courant, pour les deux libellés et leurs sens ; dix descriptions écrites à la main avant tout
  calcul, cinq en français et leurs cinq traductions anglaises : un howdah sur un éléphant ; un palanquin porté par
  quatre porteurs ; un siège couvert sur un chameau ; un éléphant sans siège ; une selle de cheval. Trois configurations
  de types : (A), sans attestation ; (C-essai), avec en : {E} et fr : {I∧} ou {X} selon le cas de « palanquin »,
  déclarées comme données d'essai et jamais comme attestations ; et la permutation de (C-essai).
- **Mesure.** Pour chaque description et chaque configuration : le statut de 46C1316141, les valeurs et contributions
  par version et par monde, les lacunes et divergences rapportées, le nombre de mondes. Les deux mutants M-abs et M-0.1
  sont exécutés sur les mêmes entrées.
- **Critère, fixé avant la première exécution.** Les attendus sont calculés à la main d'après ce document par l'auteur
  des tests, qui n'implémente pas, puis archivés avec leur somme avant tout calcul. Le critère est : 30 statuts sur 30
  conformes ; sous (A), aucun `etabli` (T4, T5) ; les statuts permutés égaux ; chaque mutant tué par au moins une
  entrée. Un écart est un défaut, de la spécification ou du code, qui remonte à l'orchestrateur. On ne change pas un
  attendu.
