# Une architecture multilingue symétrique pour la confrontation aux notations (proposition 0.4, 31/12)

Statut : **proposition de spécification**, écrite par l'architecte formel avant toute implémentation. Elle répond à
l'arbitrage Q-F du 25/12 (option B, avec les réserves de MUL-25 : `docs/REGISTRE_DECISIONS.md`) et en donne la lecture
retenue par l'orchestrateur : **(B) sans la phrase « le libellé français ne sert plus qu'au diagnostic »**, remplacée
par la présente architecture. Cette lecture attend la confirmation de la propriétaire (`docs/ETAPE2_SENS_LIBELLES.md`,
§ 10.2). **Q-H est décidée le 26/12** (VER-26 au registre, § 9) : (A) à titre conservatoire, (C) comme orientation de
fond. **Les clôtures sont arbitrées le 26/12** (CLO-26, § 5.1). Elle ne modifie ni le noyau, ni le vérificateur, ni
l'oracle, ni l'interpréteur de référence, et elle ne demande au noyau aucune propriété qu'il n'a pas déjà (§ 8).

*Révision 0.4 (31/12).* La propriétaire a confirmé la lecture de CLO-26 pour Q-C' (§ 5.1) et demandé de poursuivre vers
l'option (C) de VER-26. La règle appliquée par le moteur, sa condition C1 amendée et la première mesure sont dans
`docs/VERSIONS_LIBELLE.md`.

*Révision 0.2 (26/12).* La fidélité binaire (fidèle, infidèle) de la 0.1 est remplacée par une **relation typée entre
une version et le concept de la notation** (§ 3). La 0.1 contenait une faute du côté négatif : elle joignait le F d'une
version « fidèle », c'est-à-dire seulement suffisante, ce qui permettait d'écarter à tort un code (contre-modèle au
§ 3.3). La 0.2 la corrige.

*Révision 0.3 (26/12), après la revue indépendante de la PR #138.* Trois fautes de la 0.2 sont corrigées.
(1) **Les libellés n'écartent aucun code.** La 0.2 appliquait le postulat F± (au moins une version de portée −), que la
propriétaire n'a pas validé. La 0.3 applique F∨ seul, du côté positif : aucune part négative d'une version n'entre dans
un statut (§ 3.2). F± devient une proposition déclarée, non appliquée, avec ses conséquences (§ 3.5). (2) **Le lemme R
était faux du côté négatif** avec le noyau actuel : le noyau réfute pour des référents, et une réfutation locale n'est
jamais globale (D1). Le lemme est réduit à sa moitié positive, la moitié négative est réfutée par un contre-modèle, et
tout ce qui en dépendait est retiré (§ 3.3, § 4, § 9, § 10). (3) **CLO-26 est reportée** (§ 5.1, § 7) : une clôture
déclarée dans un périmètre explicite et évalué indépendamment est recevable dans toute langue, et un lien lexical peut
entrer dans une preuve qui tolère une inclusion, quand les garanties formelles le permettent. Sont aussi corrigés : le
chiffre de la PR #126 (§ 7), la définition de Λ_N (§ 2), le traitement de ⊥ dans une requête à `ou` (§ 4, T4, T5), la
place des règles entre les couches (§ 8) et la citation de VER-26 (§ 9).

Elle s'appuie sur : `docs/ETAPE2_SENS_LIBELLES.md` (points, domaines, ⊥, cas : §§ 2, 4.9, 5) ;
`docs/INTERPRETATIONS_ADMISSIBLES.md` (supervaluation, définition 10, propositions 1 à 3) ; `docs/NOYAU_0_4.md`
(langues LT et LQ, lien R1 : § 3.1-3.3) ; `docs/ATTESTATION_ACCORD.md` et `docs/mesures/MESURE_ACCORD_2512.md` (la
PR #126) ; `docs/PRINCIPES_INTERPRETATION.md` 1.2 (P6 `autre_langue`).

## 0. En bref

1. **La notation est un objet conceptuel.** Chaque version linguistique de son libellé est une **source** qui la
   décrit, avec sa provenance. Aucune version n'est la notation, et aucune n'est la référence.
2. **Chaque version a une relation typée au concept** : équivalente, incomplète, plus générale, plus spécifique,
   erronée, ou absente (§ 3). Le type dit quelles directions de preuve la version pourrait porter. Il est attesté, ou
   bien il reste une hypothèse, sur laquelle on supervalue. **Seule la direction positive est employée** : une version
   suffisante peut établir le code ; aucune version ne l'écarte (§ 3.2, § 3.3).
3. **Une description de langue L est confrontée à chaque version.** Le noyau est appelé avec LT = L et LQ = la langue de
   la version. Les atomes sont des nœuds de concept, si bien que LQ ne compte plus que pour les atomes résiduels.
4. **Le statut d'un code** est une supervaluation sur les lectures de la description, les cas des versions (⊥ compris)
   et les **mondes de relation**, qui donnent un type à chaque version. Dans un monde, chaque version de portée +
   contribue sa part positive, et les contributions se joignent par la jointure de Belnap (⊕). La définition 10
   s'applique ensuite sans changement. Les réfutations de chaque version sont rapportées comme des réfutations locales,
   jamais jointes.
5. **L'absence d'information n'est jamais une réfutation** (§ 3.4). Une version absente contribue N, le neutre de ⊕.
   Une divergence véritable demande un contenu qui dit autre chose. Λ_N comprend **toutes** les versions présentes ; une
   version présente sans formalisation ne contribue rien, mais elle reste un support possible de F∨ (§ 2).
6. **Symétrie (T6).** La règle est invariante par permutation des langues. Une asymétrie ne peut venir que des données
   attestées (inventaires, clôtures, types, provenance), et elle reste alors visible.
7. **⊥ n'est couvert que par une clôture (T4, T5).** Sans clôture d'un inventaire français, aucun code n'est `etabli`
   pour une description française, quelle que soit la version employée. Une clôture est recevable dans toute langue si
   elle est déclarée dans un périmètre explicite et évalué indépendamment (CLO-26, § 5.1). Aucune ne l'est au 26/12.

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
  Wiktionnaire, comme dans `lignees_0_2` (`docs/ATTESTATION_ACCORD.md`, § 3).
- **Les versions considérées.** Λ_N est l'ensemble des langues L pour lesquelles **l'édition d'Iconclass chargée** a un
  libellé non vide de N : **toutes les versions présentes**, sans exception (VER-26 : « toutes les versions doivent
  établir le code »). Λ_N se fixe d'après les fichiers de l'édition, et K enregistre chaque version présente
  (`version_libelle/4`), formalisée ou non, si bien qu'il se relit dans K sans perte. Λ_N ne se choisit pas et ne nomme aucune langue (E3, T6). Prendre pour Λ_N les
  seules langues du moteur (en, fr), parce que ce sont les seules chargées ou formalisées, est un repli silencieux,
  interdit, et le mutant M-Λ du § 10. Une langue sans libellé de N n'est pas dans Λ_N : elle serait de type A, et une
  version de type A ne change rien (proposition A1, § 3.4).
- **Λ_N^Φ ⊆ Λ_N** est l'ensemble des versions formalisées (Φ_N^L existe). Une version de Λ_N \ Λ_N^Φ (par exemple de,
  it, pt pour 46C1316141, faute de ressources lexicales dans ces langues) a pour valeur N dans tout cas et toute lecture,
  avec la raison `version_non_formalisee(N, L)` citée dans le statut. **Elle n'est pas de type A** : elle a un libellé,
  donc un contenu, que le moteur ne sait pas lire. Ses types admissibles sont ceux de toute version présente (§ 3.2). Elle
  ne contribue donc jamais rien, mais elle peut être, dans un monde, la seule version de portée +, et ce monde vaut
  alors N. C'est ce qui garde « toutes les versions » (§ 4, « une version non formalisée »).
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
- **La requête de N** est Q_N = ⟨Λ_N, (Φ_N^L)_{L∈Λ_N^Φ}, R_N, T_N⟩, où T_N donne les types admissibles de chaque
  version (§ 3).

Une divergence et une lacune se **rapportent**. Elles n'excluent aucune valeur, ne choisissent aucune version et ne
donnent à aucune version un type : seule une attestation le peut (§ 3.2).

## 3. La relation d'une version au concept de la notation

### 3.1 Les six cas

On note ext(X) l'ensemble des œuvres admissibles qui satisfont X : ext(c_N) les œuvres qui représentent N,
ext(Q^L) celles qui satisfont Q_N^L(ι^L) dans le cas ι^L. Deux propriétés décident de tout :
- **(suf)** ext(Q^L) ⊆ ext(c_N) : la version est une condition suffisante de N ;
- **(néc)** ext(c_N) ⊆ ext(Q^L) : la version est une condition nécessaire de N.

La **portée** d'un type est l'ensemble des directions de preuve qu'il soutiendrait **au niveau des œuvres** : + si
(suf), − si (néc). La **contribution** d'une version à un monde ne garde, de sa valeur v_L = (t, f) (t : appui positif,
f : appui négatif), que la part positive, et seulement si la portée la contient : π⁺_ρ(t, f) = (t si + ∈ portée(ρ),
sinon 0 ; 0). La part f n'est jointe dans aucun monde, quel que soit le type : c'est F∨ seul (§ 3.2), et le noyau ne
donne de f que pour des référents (§ 3.3). La certification de la part positive reste celle que le noyau a donnée à la
version : la contribution d'un B filtré en V n'est pas certifiée.

| cas | condition | portée (œuvres) | contribution π⁺ | exemple (46C1316141 sauf mention ; illustrations, non attestées) |
|---|---|---|---|---|
| **E** équivalente | (suf) et (néc) | +, − | (t, 0) | pt « howdah (palanque no dorso de um elefante) », si c_N est le siège d'éléphant |
| **I** incomplète | omet une part du contenu de c_N ; voir ci-dessous | − (I∧) ou + (I∨) | (0, 0) (I∧), (t, 0) (I∨) | fr « palanquin », au sens de litière portée à bras ou à dos d'animal : il omet la monture (I∧) |
| **G** plus générale | (néc), non (suf) | − | (0, 0) | de « gedeckter Sattel oder Sitz auf dem Rücken eines Reittieres » (selle couverte ou siège sur le dos d'une monture) |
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
- **Le postulat F∨, seul, du côté positif (appliqué).** Dans tout monde de relation, au moins une version a la portée +
  (E, I∨ ou S) : au moins une version est une condition suffisante de N. C'est la lecture formelle de l'option (A) de
  VER-26 (« toutes les versions doivent établir le code » : c'est la règle simple qui en découle, § 4), et rien de plus. **Les libellés ne permettent d'écarter aucun code** : aucune part négative
  d'une version n'est jointe (§ 3.1), et aucun monde n'est négatif. Le postulat F± de la 0.2, qui demandait en plus une
  version de portée −, n'est pas appliqué : c'est une proposition déclarée, avec ses conséquences, au § 3.5.
- **Un monde de relation** τ donne à chaque version L ∈ Λ_N un type τ(L) ∈ T_N(L, ι^L) et satisfait F∨. Si aucun τ
  n'existe (aucune version présente, ou toutes attestées de portée sans +, X ou G par exemple), I est vide et le statut
  est `aucune_interpretation` (ligne 1 de la définition 10).

### 3.3 La direction des preuves : vérification des deux énoncés

**Lemme R⁺ (la direction positive).** Dans un monde w, si la version L a un appui positif certifié et
+ ∈ portée(τ(L)), l'œuvre représente N.
*Preuve.* Les requêtes sont existentielles positives (NOYAU § 3). Un appui positif certifié de Q^L pour une substitution σ
est vrai de l'œuvre sous les prémisses de la proposition 1 (sûreté positive) d'INTERPRETATIONS : l'œuvre a des référents
qui satisfont Q^L, elle est donc dans ext(Q^L). (suf) conclut. □

**La moitié négative de la 0.2 est fausse avec le noyau actuel.** La 0.2 ajoutait : « si L a un appui négatif certifié
et − ∈ portée(τ(L)), l'œuvre ne représente pas N », par la proposition 2. Or le noyau ne réfute que **pour des
référents** : `ecartee` porte `refutation(Sigma, substitution, Fondements)`, et sa portée est la substitution partielle,
« jamais la notation, ni le document » (NOYAU § 4.4 ; NOYAU_0_4, N2). La propriétaire a décidé qu'une réfutation locale
n'est jamais une réfutation globale (`docs/LANGAGE_REFERENCE.md`, § 3.13, D1), et la proposition 2 elle-même ne vaut que
par substitution (« une réfutation du système pour σ ne porte sur Q_i que si σ se factorise par h⁻ »). Un appui négatif
certifié de Q^L dit « Q^L est faux pour ces référents » ; il ne dit pas que l'œuvre est hors de ext(Q^L), et (néc) n'en
tire rien.
- *Contre-modèle (exécuté par la revue sur le noyau actuel).* Description : « cet homme n'est pas un roi », et un second
  homme dont rien n'est dit. Q^L = ∃x (homme(x) ∧ roi(x)), de type E ou G. Le noyau rend
  `resultat(ecartee, [refutation([v(x)-e1], substitution, [auteur])], complet)` : x = e1 est réfuté. Pour x = e2,
  `homme` est appuyé et `roi` n'a aucun appui : la substitution n'est ni vraie ni fausse, et la ligne `ecartee` du
  tableau de NOYAU § 4.4 s'applique, pour e1 seulement. Le second homme peut être un roi : la conclusion « l'œuvre ne
  représente pas N » est fausse.
- *Ce qu'il faudrait pour la rétablir.* Une réfutation **globale** : une réfutation de σ vide (D1 (a)), ou une fermeture
  énoncée du domaine des variables, chaque élément réfuté (D1 (b)). Le noyau n'en rend pas pour une requête à variable
  (NOYAU_0_4, N2), et les rapprocher serait un changement de contrat du noyau, non décidé. Cette architecture ne le
  demande pas.

**Ce qui reste de la portée négative de G et de I∧ sous le noyau actuel.**
- **Rien pour le statut.** Au niveau des œuvres, (néc) ne s'applique pas à une réfutation locale (ci-dessus). Au niveau
  des référents, une conclusion « N n'est pas représentée par ces référents » demanderait que (néc) vaille **par
  substitution**, c'est-à-dire une correspondance des variables de Q^L avec celles d'une formalisation de c_N, comme le h⁻
  de la proposition 2. Or c_N n'a pas de formalisation propre : son contenu n'est donné que par ses sources (§ 2). Cette
  conclusion n'est donc pas calculable, et elle ne serait de toute façon pas globale (D1).
- **Une trace, rapportée.** Les réfutations locales de chaque version, avec leur σ, leurs fondements et le type supposé
  ou attesté de la version, sont sorties comme `refutations_locales` par version, à la manière de D1 : le profil, les
  traces et la sortie les montrent ; elles n'entrent dans aucun statut.
- **Une donnée de type.** Une attestation G ou I∧ (option C) reste représentable et utile : elle dit que la version ne
  peut pas établir le code (portée sans +), et elle resserre l'encadrement du concept (§ 3.4). Elle ne fonde aucune
  réfutation.

**« Une version plus générale soutient seulement les preuves négatives » : vrai au niveau des œuvres, sans effet avec
le noyau actuel.** Trois précisions. (1) G est strict : il existe une œuvre admissible dans ext(Q^L) hors de ext(c_N),
donc le V de Q^L ne dit rien de N. (2) L'énoncé vaut pour un cas ι^L, non pour un libellé (« palanquin »). (3) Le F
dont il parle est une réfutation de l'œuvre entière, que le noyau ne rend pas : une version G ne soutient donc, ici,
aucune preuve du statut. **« Une version plus spécifique soutient seulement les preuves positives » : vrai**, et c'est
la seule direction employée (lemme R⁺).
**Une précision sur X :** une version erronée ne soutient rien, même si son concept est disjoint de c_N. Les requêtes sont
existentielles, et une même œuvre peut montrer un palanquin et un howdah : la disjonction des concepts ne donne pas
celle des œuvres.

**Le contre-modèle de la 0.1.** N = 46C1316141, c_N le howdah de WordNet (éléphant ou chameau). Une seule version, it
« palanchino (sul dorso di un elefante) », déclarée fidèle (options B ou C de la 0.1). Description : « un howdah sur un
chameau », avec l'incompatibilité certaine de chameau et d'éléphant. Q^it vaut F, donc v(w) = F dans l'unique monde, et
le code est `ecartee` alors que l'œuvre représente N. Dans la 0.3, la contribution de it est (0, 0) quel que soit son
type, sous (A) comme attestée S : le code est `inconnue`, avec la réfutation locale de it rapportée, et rien n'est
écarté. *La 0.2 ne corrigeait pas cette faute sous (A)* : avec une seule version, F± imposait τ(it) = E, et le code
restait `ecartee` (§ 3.5) ; attestée S, la version ne laissait aucun monde, et le statut était `aucune_interpretation`,
non « rien n'est écarté ».

### 3.4 L'absence n'est pas une réfutation ; une divergence n'est pas une absence

**Proposition A1 (une version absente ne fait rien).** Si τ(L) = A, la contribution de L est N dans tout monde. Comme N
est le neutre de ⊕, retirer L ne change ni la valeur ni la certification d'aucun monde. Une version absente ne produit
donc jamais F, ni B, ni ?. De plus, si τ(L) = A dans un monde, il vaut A dans tous (c'est un fait), et F∨ ne peut pas
reposer sur L. C'est pourquoi une langue sans libellé peut rester hors de Λ_N (§ 2) ; une version présente non formalisée,
elle, n'est pas de type A.

**Proposition A2 (un aspect tu ne fait rien).** Si une composante a de c_N n'est représentée par aucun atome de Q^L, aucun
appui négatif de Q^L ne repose sur a. *Preuve.* Le noyau construit l'appui négatif d'une requête à partir des appuis
négatifs de ses atomes (NOYAU § 4) ; a n'en a aucun. C'est une prémisse sur le noyau, testée par la propriété P-A2
(§ 10). L'omission rend la version I∧ : son V n'est plus utilisable, parce qu'il n'est plus suffisant, et non parce que
le silence réfuterait a. Ses réfutations locales restent des réfutations valides de Q^L pour leurs référents ; elles
sont rapportées, et ne fondent rien sur N (§ 3.3). □

**Proposition A3 (aucune réfutation par les données).** Aucune règle ne donne le type X, ni une `divergence_versions`, à
partir d'une absence. X demande une attestation qui cite un contenu de la version disant autre chose ; une divergence
demande un témoin de contenu de chaque côté. Le chargeur refuse les deux sans ce témoin. Une absence donne une
`lacune_version`, et rien d'autre.

**Conséquence : l'absence ne produit jamais de F.** Dans la 0.3, aucun monde n'a de part négative (§ 3.1), et c'est
vrai a fortiori. Par A1, A2 et A3, de plus, aucune réfutation locale **rapportée** ne vient d'une version absente ni
d'un aspect tu : une réfutation rapportée vient toujours d'un atome nié d'une version présente et formalisée.

**Une divergence véritable se distingue de l'absence, à deux niveaux.** (a) Entre une version et c_N : le type X, attesté
sur un contenu. (b) Entre deux versions, pour une description : l'une établit le code et l'autre a une réfutation
locale. C'est **rapporté**, avec les référents de chaque côté, et ce n'est pas une valeur B : les deux peuvent porter
sur des référents différents, et les deux être vraies de l'œuvre (§ 3.3). La 0.2 en faisait un B dans le monde ; la 0.3
ne joint plus les parts négatives. Par A1, une absence ne contribue jamais ni t ni f, elle n'a aucune réfutation
rapportée, et elle n'entre dans aucune `divergence_versions`. Les deux n'ont pas non plus le même effet sur la
révision : une lacune disparaît quand un libellé apparaît ; un X ne change que par une nouvelle attestation.

**Le concept, encadré.** Dans un monde τ, ⋃_{L : + ∈ portée} ext(Q^L) ⊆ ext(c_N) ⊆ ⋂_{L : − ∈ portée} ext(Q^L). C'est ce
que les versions disent de c_N, sans qu'aucune fasse autorité. Formaliser le concept, c'est resserrer cet encadrement
par des types attestés. Une version E le ferme. Seule la borne inférieure sert au calcul (lemme R⁺) ; la borne
supérieure décrit le concept, et ne fonde aucune réfutation avec le noyau actuel (§ 3.3).

### 3.5 La proposition F± (déclarée, non appliquée)

**L'énoncé.** Dans tout monde de relation, au moins une version a la portée + **et** au moins une a la portée − ; une
version E suffit aux deux. Les parts négatives des versions de portée − seraient jointes (π_ρ de la 0.2), et un code
pourrait être `ecartee` par ses libellés. F± est son propre dual (S ↔ G), si bien que la combinaison des versions
vérifierait la proposition 3.

**Ce qu'elle n'est pas.** Une lecture de ce que la propriétaire a validé : (A) de VER-26 ne pose que F∨ (§ 3.2). F± est
une garantie nouvelle, du côté négatif, qui demanderait sa validation.

**Ses conséquences, dont celles que la revue de la PR #138 a exécutées** (énumération des mondes d'après la 0.2) :
1. *Une seule version, sous (A).* F± impose τ = E : un seul monde, et Q = F donne `ecartee`. Les types I, G, S et X,
   qui sont les hypothèses par défaut de (A), disparaissent. Le contre-modèle du § 3.3 (« un howdah sur un chameau »)
   reste `ecartee` : la faute que la 0.2 disait corriger ne l'était pas sous (A).
2. *La même version, attestée S.* Aucun monde ne satisfait F±, et le statut est `aucune_interpretation`.
3. *Deux versions, en fausse.* fr présente mais muette : `ecartee_sous_hypotheses`. fr absente : `ecartee`, certaine.
   L'absence d'une information renforcerait la réfutation, contre VER-26 (« l'absence d'une information ne constitue
   pas sa réfutation »).
4. *Le côté positif.* Sous (A), la lecture simple concorde avec l'énumération des mondes sous F± (contrôle de la
   revue, 84 cas, 0 écart) comme sous F∨ (cette révision, 2 555 cas, 0 écart, § 4). Les deux lectures simples donnent
   les mêmes codes `etabli` : une version `etablie` n'a pas de valeur F, et une version qui a un point ⊥ dans chaque
   sélection n'est pas `etablie`. La phrase de la 0.2 « ne certifie rien de plus que (A) » n'était vraie que de ce côté.
5. *Avec le noyau actuel, F± serait faux.* Ses réfutations reposent sur la moitié négative du lemme R, réfutée au § 3.3 :
   une réfutation de version est locale. F± ferait donc écarter un code par des réfutations pour certains référents
   (mutant M-R du § 10). Il ne deviendrait correct qu'avec une réfutation globale (D1 (a) ou (b)), c'est-à-dire un
   changement du contrat du noyau (NOYAU_0_4, N2), non décidé.

**Son état.** F± n'est pas appliqué et n'est pas posé comme question à la propriétaire : il ne se pose qu'une fois une
réfutation globale disponible et un lemme R⁻ démontré pour elle. Le point O2 de la 0.2 est retiré.

## 4. La confrontation, et le statut d'un code

Soit D une description de langue L_D, avec ses lectures I_D, et N une notation.

**Un monde** est w = (i, ι, τ), avec i ∈ I_D, ι = (ι^L)_{L∈Λ_N} un cas joint admissible, et τ un monde de relation
(§ 3.2). Le type ne dépend que de la version et de son cas, jamais de la lecture de D.

**La valeur d'une version dans un monde.** v_L(w) ∈ {V, F, B, N} est la valeur de Belnap de Q_N^L(ι^L) sur G_i. Seule
sa part positive, et sa certification, servent au statut (§ 3.1).
- **Un atome de valeur ⊥.** Sous ⊥, l'atome n'a aucun lien et aucune négation (étape 2, § 3.2). La requête est
  existentielle positive (∃, ∧, ∨ : NOYAU § 3) : on retire chaque **sélection** (chaque conjonction d'un disjoint) qui
  contient un atome ancré (§ 5.2) de valeur ⊥, et l'on note Q⁺ la requête qui reste, une branche unique d'un `ou`
  remplaçant ce `ou`. Si aucune sélection ne reste, la requête n'a aucun appui positif, sans appel au noyau. Sinon, sa
  part positive est celle de Q⁺, que le noyau calcule. *Correction de la 0.2*, qui écrivait « un atome ancré vaut ⊥,
  donc aucun appui positif » : c'est faux pour une requête à `ou`, dont un autre disjoint reste prouvable. *Pourquoi
  c'est sûr.* Une sélection retirée a t = 0 ; t de la requête est donc celui de Q⁺. Une substitution certifiée de Q⁺
  (t = 1, f = 0) l'est de la requête, puisque f d'un `ou` est la conjonction des f de ses branches, et f de Q⁺ majore
  celui de la requête. La réciproque est fausse (Q⁺ peut être B quand la requête ne l'est pas) : c'est une
  sous-approximation de la certification, du côté prudent. Une sélection retirée peut contenir une contrainte : elle est
  retirée avec elle, et Q⁺ reste bien formée (NOYAU § 3 : les variables d'une contrainte sont liées dans sa sélection) ;
- **sinon**, c'est la valeur que donne le noyau, appelé par
  `satisfaire(K_D, G, Q_N^L(ι^L), [langue_requete(L) | Opts], R)`. La langue du texte est LT = L_D. K_D est le K nommé
  de la description (§ 8) ;
- **une version non formalisée** (L ∈ Λ_N \ Λ_N^Φ, § 2) vaut N, sans appel, avec la raison `version_non_formalisee(N, L)`.
- **La partie négative n'est pas calculée pour le statut.** Elle n'est jointe dans aucun monde. Le point ouvert O1 de la
  0.2 (calculer la partie négative d'un cas qui contient ⊥) est donc **sans objet** ; il ne reviendrait qu'avec une
  règle qui emploierait les réfutations (§ 3.5). Les réfutations locales que le noyau rend sur un cas sans ⊥ sont
  rapportées (§ 3.3).

**La valeur d'un monde** est la jointure des contributions positives : v(w) = ⊕_{L∈Λ_N} π⁺_{τ(L)}(v_L(w)). ⊕ est la
jointure de Belnap dans l'ordre de l'information ; N en est le neutre. Comme aucune contribution n'a de part f, v(w)
vaut V ou N : un monde n'est jamais F ni B. Deux versions qui divergent sur une description ne donnent pas un B : la
divergence est rapportée (§ 3.4 (b)).

**Le profil et le statut.** Le profil de N pour D est Π = (v(w), certification de w) sur l'ensemble des mondes. Un monde
est positif certifié (dans I^E) si v(w) = V et qu'une contribution positive y est certifiée sans hypothèse ; dans I^{E_H}
si une contribution l'est sous hypothèses et aucune sans ; NC si v(w) = V et qu'aucune ne l'est ; ? si une contribution qui pourrait être V n'est pas
calculée (budget, borne). **Le statut du code est Syn(Π), par la définition 10** (INTERPRETATIONS § 3.5), sans
changement. Aucun monde n'étant négatif ni B, les lignes 3 et 7 à 10 ne s'appliquent jamais : **un code n'est jamais
`ecartee`, `ecartee_sous_hypotheses`, `divergent` ni `contradictoire` par ses libellés.** Ses réfutations locales, par
version, sont dans les attributs du résultat.

**Sous (A), la règle se lit simplement.** Si aucun type n'est attesté **et que Λ_N n'est pas vide**, le code est
`etabli` si et seulement si chaque version présente (chaque L ∈ Λ_N) est `etablie` dans tous ses cas, sans hypothèse.
*Preuve.* (⇐) Dans tout monde, F∨ donne une version de portée +, dont la contribution est un V certifié. (⇒) Pour chaque
L ∈ Λ_N, le monde où τ(L) = S et où les autres versions présentes sont X satisfait F∨ (S et X sont admissibles sous
(A)) ; sa valeur est la contribution de L seule, qui doit être un V certifié, dans chaque cas de L, les cas des
versions étant indépendants (Q-G). □ Une réfutation d'une version n'y entre pas : le noyau rend `etablie` pour une
substitution certifiée, quelles que soient les réfutations d'autres référents (NOYAU § 4.4). Sous (A), la règle exacte
et l'approximation par version de la 0.1 coïncident. Elles diffèrent dès que des types sont attestés : le statut rendu
dit alors laquelle a été calculée. *Vérification de brouillon* (énumération des mondes sous (A), une à trois versions,
sept valeurs par version, toutes les absences) : 2 555 cas, 0 écart entre la règle simple et l'énumération, 0 statut
négatif, divergent ou contradictoire.

**Une version non formalisée garde « toutes les versions ».** Soit Λ_N = {en, it}, it non formalisée, en `etablie`.
- *Comptée comme absence de contribution* (valeur N, types par défaut, § 2) : le monde (en : X, it : S) satisfait F∨ et
  vaut N. Le code n'est pas `etabli` ; il est au mieux `etablie_sous_hypotheses`, couverture h (ligne 6), où h exclut
  les mondes dans lesquels it serait la seule version suffisante. C'est conforme à (A) : la version italienne n'a pas
  établi le code. Si une attestation (C) donne à en la portée +, tout monde contient la contribution de en, et le code
  est `etabli` : la version non formalisée ne bloque que sous l'hypothèse par défaut.
- *Comptée comme une version de type A* (le mutant M-Λ, § 10) : le seul monde est (en : E, I∨ ou S), et le code est
  `etabli`. C'est la restriction implicite de Λ_N aux langues formalisées, contraire à VER-26 (toutes les versions) et à
  E3 (une asymétrie fondée sur la disponibilité d'une ressource lexicale).
- *Conséquence à connaître.* Sous (A), aucun code d'une notation qui a une version présente non formalisée n'est
  `etabli`. Pour toute notation qui, comme 46C1316141 d'après les exemples du § 3.1, a des libellés dans d'autres langues
  que le français et l'anglais (leur nombre est à relever dans l'édition, mécaniquement), la voie vers un code `etabli`
  passe donc par (C), des types attestés, ou par la formalisation de toutes les versions présentes, en plus des clôtures
  (§ 5). C'est sans coût aujourd'hui : sans clôture, rien n'est `etabli` (T4, T5). C'est une conséquence de (A), non un
  choix de ce document ; elle est à porter à la connaissance de la propriétaire avec le premier ensemble de codes visé
  (PRI-26).

**Ce qui ne change pas.** INV-NEC : la condition nécessaire ne fonde aucune réfutation. D7 : aucune contrainte ne relie
D et Δ. INV-Δ1, INV-Δ4 : ⊥ n'est jamais exclu. La préférence n'est pas appelée. L'ordre des mondes est l'ordre standard,
sans classement.

## 5. Clôture, ⊥, et le verdict sur « un code français `etabli` sans clôture »

### 5.1 La clôture dans un périmètre explicite (Q-C, 25/12 ; CLO-26, 26/12)

**Ce qui est décidé** (registre : E2-25, Q-C ; CLO-26).
- *Q-C (25/12).* Toute clôture d'un inventaire, « y compris anglais », doit être justifiée dans un périmètre explicite.
  L'accord de WOLF et de DBnary ne démontre ni l'indépendance des ressources ni l'exhaustivité de leurs inventaires.
- *CLO-26 (26/12).* L'option A est validée **dans des périmètres explicitement définis et indépendamment évalués** ;
  l'option B (des liens employés seulement dans les preuves qui tolèrent une inclusion), **lorsque les garanties
  formelles permettent de l'appliquer** (§ 7). Aucune déclaration de clôture arbitraire, visant simplement à débloquer
  la certification : le périmètre, la justification, la méthode de qualification et les limites sont explicites. Les
  clôtures admises restent **révisables** quand de nouvelles connaissances apparaissent. L'exhaustivité absolue des
  connaissances lexicales ne lui paraît pas un objectif réaliste ; la validité formelle d'une conclusion relativement à
  une base et la fiabilité empirique des connaissances se distinguent.
  La relecture humaine peut valider en plus, sans devenir une condition systématique.
- *Ce qui reste ouvert.* CLO-1 (raisonner relativement au périmètre d'une clôture, sans supposer son extension globale),
  que CLO-26 ne tranche pas (glose du registre).

Le texte de la décision a été transmis par le coordinateur le 26/12, à consigner au registre. En substance, la
propriétaire valide l'option A dans des périmètres explicitement définis et indépendamment évalués, et l'option B
lorsque les garanties formelles permettent de l'appliquer ; elle refuse toute déclaration de clôture arbitraire visant à débloquer la certification ; elle demande que le périmètre, la justification, la méthode de
qualification et les limites soient explicites, et que les clôtures admises restent révisables.

**Aucune exception de langue.** CLO-26 ne nomme aucune langue. Une clôture française déclarée dans un périmètre qualifié
est donc recevable, côté Δ comme côté D, au même titre qu'une clôture anglaise. La question Q-C' de la 0.2 (étape 2,
§ 10.2) est **tranchée par CLO-26 selon une lecture du registre**, dans le sens de sa lecture (b), renforcée par
l'évaluation indépendante : **lecture confirmée par la propriétaire le 31/12**. Elle assouplit en effet la lettre d'une option
que la propriétaire a choisie (Q-C, option A, « jamais en V1 »), et le registre ne la porte pas. Deux raisons la
portent : CLO-26 est postérieure à Q-C et générale ; le commentaire même de Q-C pose la règle du périmètre pour toute
langue. Une troisième est plus fragile : une règle qui fermerait le français seul nommerait une langue, ce que MUL-25
et VER-26 refusent (E3, T6), alors qu'E2-25 dit lui-même « option A pour le français ». Ce
que l'option (A) de Q-C exclut toujours : une clôture française tirée du seul accord de WOLF et de DBnary, ou d'aucune
justification. *C'est une lecture du registre, déclarée comme telle* ; elle ne crée aucun `etabli` aujourd'hui, puisque
aucune clôture n'est déclarée.

**La forme d'une clôture.** Une clôture est une déclaration
`cloture(Id, Perimetre, Justification, Qualification, Limites, Date, Remplace)` :
- **Perimetre** = (L, Cat, Lemmes ou un critère fermé qui les donne, Usage) : une langue, une catégorie, des lemmes, un
  usage (les libellés d'une branche d'Iconclass, ou les descriptions d'un corpus). Le périmètre est fixé avant toute
  mesure de codes, et il ne se choisit pas d'après les codes qu'il débloquerait ;
- **Justification** : une relecture humaine par mot, nommée et datée ; une source qui affirme la complétude pour cet
  usage ; ou une règle de clôture. L'accord de deux ressources n'en est jamais une à lui seul (Q-C) ; la richesse d'une
  ressource, une sortie du moteur ou le besoin de certifier n'en sont jamais une ;
- **Qualification** : la méthode d'évaluation **indépendante** (un évaluateur qui n'a pas déclaré la clôture, un tirage
  du périmètre, un critère et son niveau fixés avant la mesure, le résultat publié, même défavorable). Le niveau du
  critère est fixé avant la première déclaration, et ne s'ajuste jamais d'après un résultat ;
- **Limites** : ce que le périmètre ne couvre pas, et l'erreur mesurée, avec sa borne ;
- **Date, Remplace** : la révisabilité. Un sens nouveau trouvé hors de l'inventaire réfute la clôture sur son périmètre.
  Une révision est une nouvelle déclaration qui remplace l'ancienne, sans l'effacer ; les statuts qui citent la clôture
  sont recalculés, l'ancien résultat restant au journal. Retirer une clôture rend ⊥ à ses points : cela ne crée jamais
  un `etabli` (T4, T5), c'est donc toujours sûr.

**Sa compilation.** Une clôture qualifiée est compilée en `exhaustif(sens(L, Cat, W))`, certaine, pour W dans ses
lemmes, et seulement dans un K nommé dont l'usage est dans son périmètre (§ 8). Hors de son périmètre, ou tant que sa
qualification n'a pas passé son critère, elle est une `hypothese(inventaire_non_atteste, …)`, citée, jamais certaine.
Cette forme ne demande pas CLO-1 : dans son K nommé, la clôture est un fait ordinaire de K, que le noyau lit déjà (N5).
Un raisonnement plus fin, relatif à une partie du périmètre à l'intérieur d'un même appel, attend CLO-1.

**Ses usages.** Le domaine d'un point de Δ (⊥ retiré) ; le lien R1 côté D (NOYAU_0_4 § 3.2) ; la certitude d'une
négation (NOYAU_0_4 § 3.3), qui ne sert ici qu'aux réfutations rapportées ; la détermination `mono(W)` (§ 7) ; le
filtrage T2~ de C-trad (étape 2, § 4.9.3), dont les retraits restent différés (Q-G). **Au 26/12, aucune clôture n'est
déclarée**, ni anglaise ni française. Le protocole de qualification détaillé (taille du tirage, niveau, évaluateur)
reste à écrire avant la première déclaration ; il ne change rien aux principes de CLO-26 ci-dessus (« Ce qui est
décidé »).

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
positif possible ait un domaine ouvert, et que **chaque sélection** (chaque conjonction d'un disjoint) de toute
suffisante de N ait au moins un atome ancré. Alors N n'est pas `etabli` pour D, quels que soient les versions, leurs
clôtures et leurs types.
*Preuve.* Prenons i_⊥ (lemme 0), un cas joint et un monde de relation quelconques. Sous ⊥, aucun lien positif depuis D :
chaque sélection de chaque Q^L a un atome sans appui positif, donc chaque v_L a t = 0. Le filtre π⁺ ne crée aucun t, donc
v(w) a t = 0 : il n'est pas V. Ce monde n'est pas positif, et la ligne 4 de la définition 10 ne vaut pas. □
*Correction de la 0.2*, qui demandait « au moins un atome ancré » par suffisante : une suffisante à `ou` dont un disjoint
n'a aucun atome ancré (des relations seules, par exemple) pourrait être établie par ce disjoint.
Le noyau le dit déjà à sa manière : R1 porte `sens_inventorie(O, W)` tant que `exhaustif(sens(LT, Cat, W))` n'est pas
certain, ce qui donne au mieux `etablie_sous_hypotheses`. Cette hypothèse est la trace du monde i_⊥.

**Théorème T5 (⊥ côté libellé).** N n'est `etabli` pour D que si, dans tout monde de relation τ, une version de portée +
a **une sélection** dont tous les atomes ancrés ont des points clos par une clôture certaine. Sous (A), cela veut dire :
**toutes** les versions présentes, formalisées, chacune avec une telle sélection.
*Preuve.* ⊥ n'est jamais exclu (INV-Δ4), et une correspondance P_trad~ n'interdit aucun couple qui contient ⊥ (étape 2,
§ 4.9.3). On choisit le cas joint qui donne ⊥ à **tous** les points ouverts de toutes les versions ; il est admissible,
puisque `meme_point` identifie des points qui reçoivent alors la même valeur ⊥, et qu'aucune correspondance ne restreint
de domaine en V1 (Q-G). Une version dont chaque sélection a un point ouvert a alors t = 0 (§ 4). Dans un monde τ où
toutes les versions de portée + sont de cette sorte, toutes les contributions ont t = 0. Sous (A), pour une telle version
L, le monde où τ(L) = S et où les autres sont X en est un. Une version non formalisée a t = 0 par définition (§ 4). Une
clôture qui n'est pas certaine retire ⊥ du calcul, mais le certificat du cas la cite (étape 2, § 5.3) : le cas n'est pas
dans I^E. □

### 5.3 Le verdict

**Non : sans clôture d'inventaire, un code français ne peut pas être `etabli`.** Une clôture recevable est celle de
CLO-26 (§ 5.1). Précisément :
1. **Il y a deux clôtures en jeu, et non une.** Côté D, il faut la clôture de l'inventaire français du mot de la
   description (T4). Aucune version, anglaise ou autre, ne la remplace. Côté Δ, il faut la clôture des points d'une
   version (T5).
2. **Côté Δ, la clôture peut être celle d'une autre version**, mais seulement dans les mondes où c'est elle qui porte la
   preuve positive, donc si les types sont attestés (option C). La partie négative de la version française n'a pas à
   être calculée : aucune n'entre dans un statut (§ 4).
3. **Conséquence pour Q-F et Q-H.** Sous (A), un code n'est `etabli` pour une description française que si une clôture
   française qualifiée (CLO-26) couvre les points de D (T4), et, pour toute notation, que si chaque version présente
   l'établit, avec ses propres points clos (T5) et sa formalisation (§ 4). Aucune clôture n'étant déclarée au 26/12,
   aucun code n'est `etabli` aujourd'hui, ni pour une description française, ni pour une notation qui a un libellé
   français. Ce n'est plus une impossibilité de principe en V1 : la lecture stricte de Q-C' est retirée (§ 5.1), selon une lecture du registre confirmée par la propriétaire le 31/12.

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
  suffisante dont **une sélection** est faite des seules relations serait un contre-exemple formel à « sans aucune
  clôture » (T4). Qu'il n'en existe pas dans l'index est à **contrôler mécaniquement**, et ce contrôle est délégable.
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
  (branche, L), transportés par π. Le défaut ne dépend pas de la langue. Le filtre π⁺ ne dépend que du type. F∨ ne
  nomme aucune langue. Λ_N se lit dans l'édition, et une version non formalisée l'est par un fait sur les ressources,
  cité dans le statut, non par une règle qui nomme sa langue.
- (C4) ⊕ est commutative et associative. La définition 10 ne nomme aucune langue.

**Théorème T6 (invariance).** Sous (C1) à (C4), pour toute permutation π, Syn(Π(π·N, π·D)) = Syn(Π(N, D)).
*Preuve.* L'application w = (i, ι, τ) ↦ π·w = (π·i, π·ι, τ ∘ π⁻¹) est une bijection des mondes de (N, D) sur ceux de
(π·N, π·D). Pour les lectures et les cas, c'est (C1) et (C2). Pour les mondes de relation, c'est (C3) :
τ(L) ∈ T_N(L, ι^L) si et seulement si (τ ∘ π⁻¹)(π(L)) ∈ T_{π·N}(π(L), π·ι^L), et F∨ est préservé. Par (C1),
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
  clôture, à eux seuls ; une prémisse d'exclusion ; une attestation de `relation_version`. Le rattachement de W à un
  concept (le pas (2), `mono(W)`) est une assertion distincte. La mesure de la PR #126 (`docs/mesures/
  MESURE_ACCORD_2512.md`) la réfute comme détermination d'une équivalence sur son périmètre : **175 équivalences sûres
  sur 200**, donc 25 assertions qui ne sont pas des équivalences sûres, pour un seuil de 4. Ces 25 sont 10 équivalences
  douteuses, 13 inclusions (4 généralisations, sûres ; 9 spécialisations, dont 3 sûres et 6 douteuses) et
  2 compatibilités (douteuses). Les **non-équivalences sûres** sont 7 (G 4, S 3) ; 15 avec celles qui sont cotées
  douteuses (6 inclusions, 2 compatibilités). Aucun faux (X = 0). *Rectification (26/12)* : la 0.2 écrivait
  « 25 non-équivalences sûres », trois fois trop.
- **Leur place.**
  - Dans les correspondances entre versions, ils sont une source d'arête de plus pour l'appariement. Comme la vitalité
    n'est pas monotone (étape 2, § 4.9.4), le graphe qui les contient est une lecture de plus, et une arête n'est
    appariée que si elle est vitale dans toutes les lectures. Ajouter cette source ne crée donc aucun retrait seule.
  - Dans les divergences : une correspondance dont le lien n'est pas une équivalence donne
    `divergence_versions(…, lexicale(P_u, P_v, Type), …)`.
  - Dans les préférences : l'ordre des propositions.
  - **Dans une preuve, et donc dans un statut : seulement par l'option B de CLO-26**, aux conditions ci-dessous. Aucun
    lien ne les remplit au 26/12 (tous sont `proposee`) : en fait, aujourd'hui, ils ne servent qu'aux trois usages
    précédents. La 0.2 écrivait « jamais le statut », ce qui fermait l'option B ; c'est corrigé.
  - Jamais côté D pour **choisir** un sens parmi d'autres dans un texte (E6) : « peut désigner » n'est pas « désigne
    ici ». L'option B ne choisit pas : sa prémisse porte sur tous les sens du mot dans le périmètre.

**L'option B de CLO-26 : un lien dans une preuve qui tolère une inclusion.**
- *Ce qu'une preuve tolère.* Les requêtes sont existentielles positives, et `type(X, T)` est vrai d'un référent de type
  égal ou plus spécifique que T (NOYAU § 3). Deux formes de preuve tolèrent donc une inclusion, chacune dans un seul sens :
  - **côté D**, un appui positif de `type(X, c)` depuis une occurrence du mot W reste un appui si W désigne un concept
    inclus dans c : la preuve tolère « W ⊑ c » (dans les termes de la PR #126, une généralisation : le concept est plus
    large que le mot), non l'inverse ;
  - **côté Δ**, une suffisante dont un atome reçoit un concept c' plus spécifique que le sens du mot du libellé reste
    suffisante : Q[c'] n'est satisfaite que si Q l'est. La preuve tolère « c' ⊑ sens du mot » (une spécialisation),
    non l'inverse.
  Aucune preuve négative n'est en jeu : aucune réfutation n'entre dans un statut (§ 4).
- *Les garanties formelles qui permettent de l'appliquer.*
  - (g1) **Un lemme écrit** pour chaque forme de preuve : la conclusion ne dépend que de l'inclusion dans le sens
    toléré. Pour les deux formes ci-dessus, c'est la monotonie des requêtes positives et la sémantique de `type` ; toute
    autre forme demande son propre lemme, avant tout usage.
  - (g2) **Le lien est sûr pour tous les sens du mot dans le périmètre** : « tout sens de W dans l'usage U est inclus
    dans c » (côté D), ou son dual (côté Δ). C'est une clôture affaiblie, à l'inclusion près : comme une clôture, elle
    retire ⊥ du point, et elle se déclare, se qualifie indépendamment et se révise comme au § 5.1. Seule une erreur
    dans le sens non toléré compte comme une faute, et le critère est fixé avant la mesure, sur un tirage neuf.
  - (g3) La preuve cite le lien, son type, sa déclaration et sa qualification ; la certification ne change pas
    autrement.
- *Ce que B ne fait pas.* Sans (g2), elle ne lève pas T4 : un lien `proposee` dit « W peut désigner c » et n'exclut pas
  ⊥. B ne dispense donc pas d'une prémisse qualifiée sur l'inventaire ; elle affaiblit ce qu'il faut qualifier.
- *La mesure de la PR #126 ne qualifie pas B.* Son critère portait sur l'équivalence, et un critère se fixe avant la
  mesure. À titre d'information seulement : sur ses 200 assertions, les assertions qui ne sont pas sûrement dans le sens
  toléré sont 21 côté D (tout sauf les 175 équivalences et les 4 généralisations sûres) et 22 côté Δ (tout sauf les
  175 équivalences et les 3 spécialisations sûres).

## 8. Ce que l'architecture demande au noyau, et à K

**Au noyau : rien de nouveau.** L'architecture n'emploie du noyau que ce qu'il rend déjà : son statut positif sur une
requête et un cas (`etablie`, `etablie_sous_hypotheses`, `non_certifiee`, `inconnue`, `incomplet`), avec sa preuve, et
ses réfutations locales, rapportées telles quelles. Le noyau peut aussi rendre `contradictoire` sur un cas (par
exemple « il est roi et n'est pas roi ») : ce statut est projeté en `non_certifiee` pour ce cas, et la contradiction
est citée comme telle dans les attributs du résultat ; elle ne fonde aucun statut du code. **L'architecture n'emploie
aucune réfutation pour un statut**, et ne demande donc aucune réfutation globale : la réfutation reste locale
(NOYAU_0_4, N2), et le contrat du noyau ne change pas. La 0.2
n'était pas exacte sur ce point : son lemme R lisait une réfutation locale comme globale, ce qui aurait été le
changement de contrat que N2 déclare non décidé. Une revue ciblée de la langue de requête suffit. Elle porte sur des
propriétés existantes, à tester d'après cette spécification :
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
- (N6) L'appui négatif d'une requête est construit à partir des appuis négatifs de ses atomes (prémisse de A2, qui ne
  porte plus que sur les réfutations rapportées).

**À K :**
- (K-a) **toutes** les versions présentes dans l'édition et leur provenance, `version_libelle/4`, formalisées ou non
  (§ 2), avec la lignée de chaque traduction quand elle est connue ;
- (K-b) les attestations de type, `relation_version/5` (§ 3.2), avec leur fondement daté et leur périmètre ; le type A
  n'est jamais déclaré, il se constate. Les faits `fidelite/3` et `infidelite/3` de la 0.1 sont retirés ;
- (K-c) les clôtures dans un périmètre, `cloture/7` (§ 5.1, CLO-26), et les liens qualifiés de l'option B (§ 7). Elles
  demandent un K nommé par usage : le K des libellés pour la ressource de typage, celui des descriptions pour le noyau ;
- (K-d) les liens lexicaux typés (§ 7), séparés des faits `sens/4` ;
- (K-e) des nœuds de concept indépendants des langues. Le concept d'une notation, `icn(N)`, est un nœud ; K **peut**
  accueillir des concepts qui ne sont pas des synsets (ceux de l'AAT, par exemple), avec leur provenance. C'est permis,
  non requis en V1 ;
- (K-f) aucune règle de K ne nomme une langue. Un fondement dépend d'une ressource ou d'une attestation, non d'une langue.

**Au moteur** (hors du noyau ; la règle générale de confrontation aux versions). La règle des mondes ne changerait pas
si l'on passait d'Iconclass à l'AAT, qui a aussi des libellés en plusieurs langues : par la question 5 de la règle de
frontière (`docs/PRINCIPES_INTERPRETATION.md`, § 1) et par ORI-25, elle relève du moteur, non de l'adaptateur. Il reçoit
des versions, leurs formalisations, leurs types admissibles et leurs relations, sans savoir d'où elles viennent :
énumérer les mondes (deux contributions possibles par version : sa part positive, ou rien), ou appliquer la lecture
simple de (A) du § 4 en la déclarant ; calculer le statut par la définition 10 ; et sortir, pour chaque code, les
valeurs et contributions par version et par monde, les types supposés ou attestés, les réfutations locales par version,
les divergences, les lacunes, les versions non formalisées et les attestations citées. Une borne B s'applique au
produit des cas et des mondes ; au-delà, le statut est `incomplet`, raison `borne_des_cas(B)`. Aucune de ces règles ne
nomme Iconclass ni une langue.

**À l'adaptateur Iconclass** (ce qui est propre au vocabulaire) : lire les versions d'une notation dans les fichiers de
l'édition (les libellés, non les mots-clés), avec leur provenance ; donner Λ_N (§ 2) ; compiler Φ_N^L par la ressource
de typage de l'étape 2 (types de libellés, gabarits, en-têtes) ; et donner au moteur les attestations de type qui
portent sur une notation ou une branche d'Iconclass. *Correction de la 0.2*, qui mettait la règle des mondes dans « la
couche Iconclass ».

## 9. Garanties, et la décision Q-H

**Ce qui est gardé.**
- La sûreté positive (proposition 1), sous ses prémisses et sous F∨ (lemme R⁺). Il n'y a pas de sûreté négative à
  garder au niveau du code : aucun code n'est écarté par ses libellés (§ 3.3, § 4). La proposition 2 continue de valoir
  pour chaque version, par substitution, et ses réfutations sont rapportées comme locales.
- ⊥ n'est jamais retiré ; D7, INV-Δ1, INV-NEC tiennent.
- La définition 10 et la proposition 3 ne changent pas. **L'asymétrie est déclarée** : la combinaison des versions
  n'est pas invariante par la dualité V ↔ F, puisque seule la part positive est jointe. Elle ne vient pas de Syn mais
  de son entrée : les libellés sont des conditions suffisantes (F∨), et le noyau ne rend que des réfutations locales,
  qui n'entrent dans aucun statut synthétique (D1). Le langage de référence connaît la même asymétrie quand aucune
  réfutation n'est globale.
- La symétrie des langues (T6).
- **La prudence, sous deux formes.** (P1) Ajouter une version dont T contient X ne crée jamais un `etabli` : chaque
  ancien monde, prolongé par X, est un nouveau monde de même valeur, et un statut certifié doit valoir dans tous les
  mondes. Ajouter une version absente ne change rien (A1). (P2) Élargir un T_N, en retirant ou en affaiblissant une
  attestation, ajoute des mondes et ne crée donc jamais un `etabli`. P1 et P2 supposent que l'ancien ensemble de
  mondes n'est pas vide : depuis `aucune_interpretation`, tout statut positif peut naître. Une révision par retrait est
  toujours sûre. Une révision qui restreint un T_N peut créer un statut certifié : elle est citée. *Vérification de
  brouillon* (5 000 essais aléatoires, graine fixe) : 0 violation.
- Une divergence est représentée à trois niveaux : le lien lexical, le type X, et, pour une description, une version
  qui établit en face d'une réfutation locale rapportée (§ 3.4 (b)). Une lacune l'est à part.

**Ce qui est perdu.**
- Le raccourci « libellé anglais = définition ». Sous (A), un code anglais exige aussi que la version française
  l'établisse, et toute autre version présente (§ 2, § 4). Sans clôture française qualifiée, aucun code d'une notation
  qui a un libellé français n'est `etabli` ; sans formalisation de toutes les versions présentes, ou sans types attestés
  (C), aucun ne l'est sous (A).
- **Toute réfutation par les libellés.** Aucun code n'est `ecartee` ni `ecartee_sous_hypotheses` par ses libellés, même
  quand toutes les versions sont fausses pour tous les référents connus. C'est la forme prudente demandée, et c'est
  aussi ce que permet le noyau actuel (§ 3.3).
- Sous (C), la détection dans le statut d'un désaccord entre deux versions attestées : il est rapporté (§ 3.4 (b)), et
  il ne bloque pas un `etabli` que fonde une version suffisante (lemme R⁺).
- Une partie de l'exactitude, si l'on calcule l'approximation par version quand des types sont attestés (§ 4).
- Du temps de calcul : |Λ_N^Φ| fois plus d'appels au noyau, au plus ; l'énumération des mondes est hors du noyau.

**Q-H. La fidélité des versions : décidée par la propriétaire le 26/12 (VER-26 au registre).** Le registre la consigne
ainsi (à la troisième personne ; ce n'est pas une citation) : option A comme solution conservatoire (toutes les
versions doivent établir le code), puis option C comme orientation de fond (fidélité déclarée version par version selon
une provenance vérifiable) ; l'option B (une version suffit) n'est pas retenue (glose) ; l'anglais ne doit pas devenir
implicitement la langue de référence au seul motif que ses ressources lexicales sont plus riches ; les versions sont des
sources de connaissances, dont la fidélité, la provenance et les divergences sont représentables ; une version peut être
incomplète, plus générale, plus spécifique ou erronée, et ces cas se distinguent ; l'objectif est de formaliser le
concept de la notation, non de choisir une traduction qui ferait autorité ; une divergence véritable se distingue d'une
absence d'information, et l'absence d'une information ne constitue pas sa réfutation. *Correction* : la 0.2 donnait
pour « verbatim » un texte à la première personne qui n'est pas au registre ; il est retiré.

- **(A), à titre conservatoire, s'applique dès maintenant.** Aucun type n'est attesté : T_N(L, ι^L) vaut
  {E, I∧, I∨, G, S, X} pour toute version présente. Sous F∨, un code n'est `etabli` que si chaque version présente
  l'établit (§ 4), et aucun code n'est écarté par ses libellés.
- **(C), comme orientation de fond.** Une version reçoit un type par une attestation. Pour s'appliquer, (C) demande :
  - (C1) **une provenance vérifiable, par notation ou par branche.** Le fondement d'une `relation_version` est une
    documentation de l'éditeur (la version d'origine d'une notation, quand Iconclass la documente) ou une relecture
    humaine, nommée et datée. Pour une branche, la liste des notations couvertes est figée à la déclaration, et la
    relecture est qualifiée sur un tirage de la branche, avec un critère fixé avant la mesure ;
  - (C2) **la révisabilité.** Une attestation est datée et identifiée ; une révision en ajoute une nouvelle, qui la
    remplace, sans effacer l'ancienne. Le statut d'un code cite les attestations qu'il emploie, et une révision le fait
    recalculer, l'ancien résultat restant au journal. Un retrait est toujours sûr (P2) ;
  - (C3) **des fondements interdits** : une sortie du moteur ; une divergence ou une lacune calculée ; la richesse ou la
    couverture d'une ressource lexicale (VER-26 : l'anglais ne devient pas la référence parce que ses ressources sont
    plus riches) ; un nom de langue ;
  - (C4) **un type, non une fidélité globale** : l'attestation dit E, I∧, I∨, G, S ou X, cas par cas. X demande un
    contenu cité. A ne s'atteste jamais. Une attestation G ou I∧ dit que la version ne peut pas établir le code ; elle
    ne fonde aucune réfutation (§ 3.3).
- *Caduc.* L'option (B) ; les ensembles Fid_N et Infid_N de la 0.1 ; la fidélité binaire ; le postulat F± comme règle
  appliquée (§ 3.5).
- **Les clôtures** sont arbitrées par CLO-26 (§ 5.1) ; la question Q-C' est tranchée par elle selon une lecture du
  registre, confirmée par la propriétaire le 31/12.

## 10. Propriétés à tester (sur des K et des notations construits d'après cette spécification)

Ces tests sont délégués. Celui qui implémente ne les écrit pas, et aucun attendu n'est tiré d'une sortie du moteur.

**Un test par cas** (une notation construite à deux versions, L1 attestée E, L2 de type attesté ρ ; des descriptions
qui rendent Q^{L2} vrai, faux pour un référent, puis contradictoire ; et une variante où L1 vaut N) :
- **E.** Le V de L2 passe dans la jointure. Son F n'y passe pas : il est rapporté comme réfutation locale, avec σ. Un F
  de L2 en face d'un V certifié de L1 laisse le code `etabli` et rapporte la divergence (§ 3.4 (b)) ; si L1 vaut N, le
  code est `inconnue`, jamais `ecartee`.
- **I∧.** Comme G ; de plus, une description qui ne dit rien de la composante omise ne reçoit aucune réfutation
  rapportée de L2 qui repose sur cette composante (P-A2).
- **I∨.** Comme S.
- **G.** Ni le V ni le F de L2 ne contribuent. Si L1 vaut N et que L2 a une réfutation certifiée, le code est
  `inconnue`, la réfutation de L2 rapportée comme locale : **aucun `ecartee`**.
- **S.** Le F de L2 ne contribue rien ; son V contribue. Le contre-modèle du § 3.3 (« un howdah sur un chameau ») n'est
  pas `ecartee`, sous (A) comme attesté S.
- **X.** Ni le V ni le F de L2 ne contribuent ; une `divergence_versions` est rapportée, avec un témoin de contenu.
- **A.** Le profil, avec et sans la version absente, est le même, valeur par valeur et certificat par certificat, à la
  liste des lacunes près ; aucune `divergence_versions` ne la cite.
- **Version non formalisée.** Λ_N = {L1, L2, L3}, L3 sans Φ, sous (A) : L1 et L2 `etablie` ne donnent pas `etabli` (au
  mieux `etablie_sous_hypotheses`, couverture h, avec `version_non_formalisee(N, L3)` cité) ; avec L1 attestée E, le
  code est `etabli`.
- **Le contre-modèle de B3.** « cet homme n'est pas un roi », un second homme dont rien n'est dit, une version de type
  E ou G dont la suffisante est « un homme roi » : le code n'est pas `ecartee`, et la réfutation pour e1 est rapportée.

**Mutants à refuser :**
- **M-abs (l'absence comme réfutation).** Une version absente, ou un aspect tu, contribue f = 1 (ou reçoit le type X).
  Il doit être tué par le test A et par P-A2.
- **M-0.1 (la faute de la 0.1).** Le F d'une version de portée + seule passe dans la jointure. Il doit être tué par le
  test S.
- **M-neg (une réfutation par les libellés).** Une part négative d'une version, de quelque type, passe dans la jointure,
  ou un code reçoit `ecartee`, `ecartee_sous_hypotheses`, `divergent` ou `contradictoire` par ses libellés. C'est en
  particulier l'application de F± (§ 3.5). Il doit être tué par les tests G et E (variante L1 = N) et par le
  contre-modèle de B3.
- **M-R (la réfutation locale lue comme globale).** Une réfutation de la version pour σ est lue comme « l'œuvre ne
  satisfait pas Q^L ». Il doit être tué par le contre-modèle de B3.
- **M-Λ (Λ_N restreint).** Λ_N est pris parmi les seules versions formalisées, ou les seules langues du moteur ; ou une
  version non formalisée reçoit le type A. Il doit être tué par le test « version non formalisée ».
- F∨ seul n'est pas un mutant : c'est la règle (la 0.2 l'appelait M-sign ; c'est retiré).

**Les propriétés de l'architecture :**
- **T6, échange des langues.** Permuter en et fr dans toutes les données, attestations de type comprises, donne le même
  statut, et des valeurs par version permutées.
- **Asymétrie déclarée.** Sur tous les essais, aucun code n'a un statut `ecartee`, `ecartee_sous_hypotheses`,
  `divergent` ou `contradictoire`. La dualité (proposition 3) reste testée sur Syn seule (INTERPRETATIONS, T7) ; elle
  n'est pas une propriété de la combinaison des versions (§ 9). La 0.2 la demandait de la combinaison : c'est retiré.
- **T4.** Une description dont aucun point n'est clos n'a aucun code `etabli`, sur des requêtes de toutes formes, `ou`
  compris, quels que soient les types. Mutant à refuser : un `etabli` dont un lien R1 porte `sens_inventorie`.
- **T5.** Sous (A), une version dont chaque sélection a un point ouvert empêche `etabli`. Une version à `ou` dont un
  disjoint est clos ne l'empêche pas (§ 4). Si L1 seule est attestée de portée +, elle doit être close.
- **⊥ dans un `ou`.** Une requête ou([A, B]), A de point ⊥ et B prouvable, a l'appui positif de B ; une requête
  et([A, B]) dans le même cas n'en a aucun, sans appel au noyau.
- **Prudence (P1, P2).** Sur des cas aléatoires, à graine fixe écrite dans le test, avec au moins 1 000 essais :
  ajouter une version dont T contient X, ou élargir un T_N, ne fait jamais apparaître un `etabli`.
- **Lecture simple de (A).** Sur les mêmes essais, sans attestation, l'énumération des mondes et la règle par version
  du § 4 donnent le même statut.
- **N2.** Une même requête à nœuds, appelée avec LQ = en et LQ = fr, donne la même preuve au terme `langues/2` près.
- **N3.** `mot(fr, W)` n'atteint jamais `mot(en, W)`.
- **Chargeur.** Il refuse un `lien_lexical` qui produirait `meme_point/3` ou un fait `sens/4` certain ; une
  `relation_version` de type X sans contenu cité ; une `relation_version` de type A ; une `divergence_versions` dont un
  côté n'a pas de contenu ; une `cloture` sans périmètre, sans justification, sans qualification ou sans limites
  (§ 5.1).

## 11. Premier cas réalisable

- **Notation.** 46C1316141 (howdah), sous 46C131614 « selle ». Λ_N se lit dans l'édition (§ 2) : en « howdah » et
  fr « palanquin », formalisées, les deux langues du moteur ; les autres versions présentes (de, it, pt d'après les
  exemples du § 3.1, à vérifier dans l'édition), non formalisées, avec la raison `version_non_formalisee`.
- **Données.** Le K courant, pour les deux libellés et leurs sens ; dix descriptions écrites à la main avant tout
  calcul, cinq en français et leurs cinq traductions anglaises : un howdah sur un éléphant ; un palanquin porté par
  quatre porteurs ; un siège couvert sur un chameau ; un éléphant sans siège ; une selle de cheval. Trois configurations
  de types : (A), sans attestation ; (C-essai), avec en : {E} et fr : {I∧} ou {X} selon le cas de « palanquin »,
  déclarées comme données d'essai et jamais comme attestations ; et la permutation de (C-essai).
- **Mesure.** Pour chaque description et chaque configuration : le statut de 46C1316141, les valeurs et contributions
  par version et par monde, les réfutations locales, les lacunes et divergences rapportées, les versions non
  formalisées, le nombre de mondes. Les mutants M-abs, M-0.1 et M-neg sont exécutés sur les mêmes entrées. M-Λ et M-R
  le sont par les tests construits du § 10 : sans clôture, rien n'est `etabli` ici, et M-Λ ne peut pas s'y distinguer.
- **Critère, fixé avant la première exécution.** Les attendus sont calculés à la main d'après ce document par l'auteur
  des tests, qui n'implémente pas, puis archivés avec leur somme avant tout calcul. Le critère est : 30 statuts sur 30
  conformes ; sous (A), aucun `etabli` (T4, T5) ; aucun statut `ecartee`, `ecartee_sous_hypotheses`, `divergent` ni
  `contradictoire` ; les statuts permutés égaux ; M-abs tué par au moins une entrée ; M-neg et M-0.1 tués chacun par
  au moins une entrée, ou, si aucune entrée ne donne de réfutation à une version, cette absence constatée et déclarée,
  M-neg et M-0.1 restant tués par le § 10 (la dispense de M-0.1 suit celle de M-neg, dans le même cas seulement). Un
  écart est un défaut, de la spécification ou du code, qui remonte à l'orchestrateur. On ne
  change pas un attendu.
