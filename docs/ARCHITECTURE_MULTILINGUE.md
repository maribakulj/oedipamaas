# Une architecture multilingue symétrique pour la confrontation aux notations (proposition 0.1, 25/12)

Statut : **proposition de spécification**, écrite par l'architecte formel avant toute implémentation. Elle répond à
l'arbitrage Q-F du 25/12 (option B, avec les réserves de MUL-25 : `docs/REGISTRE_DECISIONS.md`) et en donne la lecture
retenue par l'orchestrateur : **(B) sans la phrase « le libellé français ne sert plus qu'au diagnostic »**, remplacée
par la présente architecture. Cette lecture attend la confirmation de la propriétaire (`docs/ETAPE2_SENS_LIBELLES.md`,
§ 10.1 et § 10.2). Elle ne modifie ni le noyau, ni le vérificateur, ni l'oracle, ni l'interpréteur de référence.

Elle s'appuie sur : `docs/ETAPE2_SENS_LIBELLES.md` (points, domaines, ⊥, cas : §§ 2, 4.9, 5) ;
`docs/INTERPRETATIONS_ADMISSIBLES.md` (supervaluation, définition 10, § 3.5) ; `docs/NOYAU_0_4.md` (langues LT et LQ,
lien R1 : § 3.1-3.3) ; `docs/ATTESTATION_ACCORD.md` et `docs/mesures/MESURE_ACCORD_2512.md` (la PR #126) ;
`docs/PRINCIPES_INTERPRETATION.md` 1.2 (P6 `autre_langue`).

## 0. En bref

1. **La notation est un objet conceptuel.** Chaque version linguistique de son libellé est une **source** qui la
   décrit, avec sa provenance. Aucune version n'est la notation, et aucune n'est la référence.
2. **La requête d'une notation** réunit les formalisations par langue et leurs relations : des correspondances typées
   entre occurrences, jamais des identités, et des divergences représentées.
3. **Une description de langue L est confrontée à chaque version.** Le noyau est appelé avec LT = L et LQ = la langue de
   la version. Les atomes sont des nœuds de concept, si bien que LQ ne compte plus que pour les atomes résiduels.
4. **Le statut d'un code** est une supervaluation sur trois choses : les lectures de la description, les cas des
   versions (⊥ compris), et les **mondes de fidélité**, c'est-à-dire les ensembles de versions qui peuvent être fidèles.
   Dans un monde, les versions fidèles se combinent par la jointure de Belnap dans l'ordre de l'information (⊕).
   La définition 10 s'applique ensuite sans changement.
5. **Symétrie (T6).** La règle est invariante par permutation des langues. Une asymétrie ne peut venir que des données
   (inventaires, clôtures, fondements, provenance), et elle reste alors visible.
6. **⊥ n'est couvert que par une clôture (T4, T5).** Côté description, seule une clôture de l'inventaire de la langue
   de la description peut couvrir ⊥. **Sans clôture d'un inventaire français, aucun code n'est `etabli` pour une
   description française**, quelle que soit la version employée. Côté libellé, le ⊥ d'une version peut être couvert
   par une autre version, mais seulement si celle-ci est déclarée fidèle et que ses points sont clos.
7. **Une décision est nécessaire** : la fidélité des versions (Q-H, § 9). Le choix le plus prudent s'applique en
   attendant : un code n'est `etabli` que si chaque version l'établit.

## 1. Les exigences, tirées des orientations

Les orientations de la propriétaire (§ 3 et § 4 de son message du 25/12 ; MUL-25, ATT-25) donnent six exigences :
- **E1 (concepts).** On confronte des concepts, non des mots : les atomes de requête sont des nœuds de concept.
- **E2 (confrontation croisée).** Une description française peut être confrontée à la formalisation d'un libellé
  anglais, et réciproquement.
- **E3 (pas de langue de référence implicite).** Aucune règle ne nomme une langue. Une asymétrie, s'il y en a une, est
  déclarée par une provenance.
- **E4 (sources complémentaires).** Chaque version est une source de connaissance, avec une provenance explicite.
- **E5 (divergence).** Une divergence entre versions est représentable. Une traduction n'est pas une équivalence :
  aucune correspondance n'est une identité de concept (Q-A).
- **E6 (désigner, désigné).** On distingue l'attestation qu'un mot **peut** désigner un concept (un lien lexical) de
  la détermination du concept **désigné** dans un contexte (un point et ses cas).

## 2. Les objets

- **La notation N** est un concept c_N de K (`concept(icn(N))`). Son contenu n'est donné que par ses sources. Aucune
  relation de c_N à un synset n'est posée par la seule lecture d'un libellé.
- **Une version** est un couple (N, L) qui porte un libellé : `version_libelle(N, L, Texte, Provenance)`. La provenance
  dit l'édition d'Iconclass, le fichier et la lignée du texte : traducteur connu, ou dépendance possible à WOLF et au
  Wiktionnaire, comme dans `lignees_0_2` (`docs/ATTESTATION_ACCORD.md`, § 3). Λ_N est l'ensemble des langues de N.
- **La formalisation d'une version** est Φ_N^L = (Q_N^L, P_N^L, R) : la suffisante compilée dans la langue L ; ses
  points de Δ (D1 de l'étape 2), chacun avec son domaine restant R(p), qui contient ⊥ si l'inventaire est ouvert ; et
  le certificat de la ressource de typage. Un **cas** de la version est une affectation ι^L ∈ ∏ R(p).
- **Les relations entre versions** R_N sont de deux espèces, jamais une identité :
  - `correspondance(N, P_u, P_v, Espece, Preuve, Fondement)` entre deux occurrences de deux versions. L'espèce est
    l'appariement vital du § 4.9.4 de l'étape 2, avec la contrainte de voisinage P_trad~ (une compatibilité, de fondement
    `hypothese`), ou un lien lexical typé (§ 7). Q-G diffère tout retrait : en V1, une correspondance ne restreint aucun
    domaine, et l'espace joint des cas est le produit ∏_L ∏ R(p).
  - `divergence_versions(N, L1, L2, Nature, Temoins)`. Nature vaut `sans_correspondant(P)` (une occurrence pleine
    d'une version sans correspondance vitale dans l'autre) ; `lexicale(P_u, P_v, Type)` (une correspondance dont le
    lien lexical n'est pas une équivalence) ; `concepts(P_u, P_v)` (aucune valeur restante de l'une n'est voisine d'une
    valeur restante de l'autre) ; `ecart_versions(…)` (le relevé de `docs/ATTESTATION_ACCORD.md`, § 2.6) ; ou
    `non_inclusion(L1, L2)` (les deux suffisantes ne s'incluent pas au sens de NOYAU § 8, cas par cas).
- **La requête de N** est Q_N = ⟨Λ_N, (Φ_N^L)_L, R_N, Fid_N, Infid_N⟩. Les deux derniers ensembles sont définis au
  § 3.

Une divergence se **rapporte**. Elle n'exclut aucune valeur et ne choisit aucune version. Elle ne rend non plus aucune
version infidèle : seule une attestation le peut (§ 3).

## 3. La fidélité d'une version

Une version est **fidèle** quand ses lectures admissibles sont des conditions suffisantes du sujet de N : toute œuvre
qui satisfait Q_N^L(ι^L), pour un cas admissible ι^L, représente N. C'est la prémisse que l'étape 2 supposait sans la
nommer, pour l'anglais seul (« le libellé anglais est la référence », § 4.2, retiré).

- **F∨ (postulat de définition).** Au moins une version de N est fidèle. Sans F∨, aucun libellé ne dit rien de N, et
  rien ne peut être établi. F∨ n'est pas une convention d'Iconclass au sens de Q-A : c'est la définition de la tâche,
  selon laquelle un code est le sujet que décrivent ses libellés. Elle est plus faible que l'ancien postulat implicite
  « le libellé anglais est fidèle ». Son statut est à confirmer (Q-H).
- **Fid_N** est l'ensemble des versions dont la fidélité est **certaine** : `fidelite(N, L, Fondement)`, de fondement
  `postulat` ou `attestee`. Le défaut est `hypothese(fidelite_non_attestee, Provenance, [])`, et une telle version
  n'est pas dans Fid_N.
- **Infid_N** est l'ensemble des versions déclarées infidèles par une attestation : une relecture humaine, ou un
  erratum de l'éditeur. Jamais d'après une sortie du moteur, ni d'après une divergence calculée.
- **Les mondes de fidélité :** M_N = { φ ⊆ Λ_N : φ ≠ ∅, Fid_N ⊆ φ, φ ∩ Infid_N = ∅ }. Un monde φ est une hypothèse
  sur les versions fidèles. On ne sait pas lequel est vrai : on supervalue sur eux. Si M_N = ∅ (toutes les versions
  sont attestées infidèles), aucune interprétation n'existe : le statut est `aucune_interpretation`.

## 4. La confrontation, et le statut d'un code

Soit D une description de langue L_D, avec ses lectures I_D, et N une notation.

**Un monde** est w = (i, ι, φ), avec i ∈ I_D, ι = (ι^L)_{L∈Λ_N} un cas joint admissible, et φ ∈ M_N.

**La valeur d'une version dans un monde.** v_L(w) ∈ {V, F, B, N} est la valeur de Belnap de Q_N^L(ι^L) sur G_i :
- si un atome ancré (§ 5.2) de Q_N^L a la valeur ⊥ en ι^L, la requête n'a aucun appui positif, sans appel au noyau
  (étape 2, § 5.2). Sa partie négative, elle, n'est pas nulle en général : un autre atome peut être nié avec
  certitude. L'étape 2 la tient pour nulle, ce qui suffisait quand une seule version était lue. Ici, ce n'est plus
  prudent : un N mis à la place d'un F ferait V ⊕ N = V au lieu de B. **Point ouvert O1** : calculer la partie
  négative d'un cas ⊥, par exemple par l'appel du noyau sur la requête privée de ses atomes de valeur ⊥, après une
  preuve que ce calcul sur-approche les appuis négatifs. En attendant, la valeur d'un tel cas est **inconnue**, notée
  ?. Un monde qui contient un ? n'est pas calculé, et le profil a I^? ≠ ∅ : le statut est `incomplet` (ligne 2 de la
  définition 10), jamais `etabli` ;
- sinon, c'est la valeur que donne le noyau, appelé par `satisfaire(K_D, G, Q_N^L(ι^L), [langue_requete(L) | Opts], R)`.
  La langue du texte est LT = L_D. K_D est le K nommé de la description (§ 8).

**La valeur d'un monde** est la jointure des sources fidèles du monde : v(w) = ⊕_{L∈φ} v_L(w). ⊕ est la jointure de
Belnap dans l'ordre de l'information : N est le neutre, V ⊕ F = B. C'est l'usage premier de la logique de Belnap :
combiner des sources. Deux versions qui se contredisent dans un monde où toutes deux sont fidèles donnent B. C'est
ainsi qu'une divergence se représente au niveau d'une description (E5).

**Le profil et le statut.** Le profil de N pour D est Π = (v(w), certification de w) sur l'ensemble des mondes. Un
monde est positif certifié (dans I^E) si v(w) = V et qu'un appui positif d'une version de φ y est certifié sans
hypothèse. **Le statut du code est Syn(Π), par la définition 10** (INTERPRETATIONS § 3.5), sans changement. En
particulier :

> **`etabli`** ⇔ pour toute lecture i de D, tout cas joint ι et tout monde de fidélité φ ∈ M_N, une version L ∈ φ
> établit Q_N^L(ι^L) sur G_i, sans hypothèse, et aucune version de φ n'y a d'appui négatif certain ni de valeur
> inconnue (?).

Deux cas limites rendent la règle lisible :
- Fid_N = ∅ (le défaut). Les singletons {L} sont des mondes, pour chaque L : **chaque version doit établir le code**,
  dans tous ses cas.
- Fid_N ≠ ∅. Le plus petit monde est Fid_N : **une version de Fid_N doit l'établir** dans chaque cas, et **aucune autre
  version ne doit le contredire** (sans quoi le monde φ ∪ {L'} vaut B).

**Une approximation sûre, pour l'implémentation.** On peut calculer le statut de chaque version, puis combiner : le code
est `etabli` si, pour chaque φ, une version de φ a le statut `etablie` sur tous ses cas, et qu'aucune version de φ n'a
de cas négatif ni de cas inconnu (?). Cette condition entraîne la règle exacte : dans chaque monde, la jointure
contient un V certifié, et ni F ni ?. L'approximation ne dit donc jamais `etabli` à tort par rapport à la règle exacte.
Elle est incomplète : elle manque les codes dont différentes lectures de D sont couvertes par différentes versions. Le
statut rendu doit dire laquelle des deux règles a été calculée.

**Ce qui ne change pas.** INV-NEC : la condition nécessaire ne fonde aucune réfutation. D7 : aucune contrainte ne relie
D et Δ. INV-Δ1, INV-Δ4 : ⊥ n'est jamais exclu. La préférence n'est pas appelée. L'ordre des mondes est l'ordre
standard, sans classement.

## 5. Clôture, ⊥, et le verdict sur « un code français `etabli` sans clôture »

### 5.1 La clôture dans un périmètre explicite (Q-C, 25/12)

Une **clôture** est la déclaration cloture(L, Cat, Lemmes, Usage, Justification, Mesure, Fondement). Lemmes est un
ensemble de lemmes, ou un critère qui les donne. Usage est le genre de texte : les libellés d'une branche d'Iconclass,
ou les descriptions d'un corpus. La justification est une relecture humaine par mot, une source qui affirme la
complétude pour cet usage, ou une règle de clôture qualifiée sur un tirage du périmètre, avec un critère fixé avant la
mesure. Elle se compile en `exhaustif(sens(L, Cat, W))` pour W dans Lemmes, et seulement dans un K nommé dont l'usage
est dans Usage (§ 8). Hors de son périmètre, elle est une `hypothese(inventaire_non_atteste, …)`, citée, jamais
certaine. Le périmètre est déclaré avant toute mesure et ne se choisit jamais d'après une sortie du moteur.

Elle sert à cinq endroits : le domaine d'un point de Δ (⊥ retiré) ; le lien R1 côté D (NOYAU_0_4 § 3.2) ; la
certitude d'une négation (§ 3.3) ; la détermination `mono(W)` (§ 7) ; le filtrage T2~ de C-trad (étape 2, § 4.9.3).
Au 25/12, aucune clôture n'est justifiée, ni anglaise ni française.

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
`etabli` pour D, quels que soient les versions, leurs clôtures et leur fidélité.
*Preuve.* Prenons i_⊥ (lemme 0), un cas joint quelconque et un monde φ quelconque. Sous ⊥, aucun lien positif : chaque
atome ancré de chaque Q_N^L(ι^L) est sans appui positif. Donc v_L(w) n'est jamais V ni B pour L ∈ φ : il vaut F, N
ou ?, et v(w) non plus. Ce monde n'est pas positif, et la ligne 4 de la définition 10 ne vaut pas. □
Le noyau le dit déjà à sa manière : R1 porte `sens_inventorie(O, W)` tant que `exhaustif(sens(LT, Cat, W))` n'est pas
certain, ce qui donne au mieux `etablie_sous_hypotheses`. Cette hypothèse est la trace du monde i_⊥.

**Théorème T5 (⊥ côté libellé).** Si Fid_N ≠ ∅, N n'est `etabli` pour D que s'il existe une version L* ∈ Fid_N dont
tous les points d'atomes ancrés de Q_N^{L*} sont clos par une clôture certaine. Si Fid_N = ∅, N n'est `etabli` que si
**toutes** les versions hors de Infid_N ont cette propriété.
*Preuve.* ⊥ n'est jamais exclu (INV-Δ4), et une correspondance P_trad~ n'interdit aucun couple qui contient ⊥ (étape 2, § 4.9.3).
On peut donc choisir un cas joint qui donne ⊥ à un point ouvert de chaque version qui en a un. Si Fid_N = ∅, le monde
{L} existe pour toute version L hors de Infid_N ; si L a un point ouvert, v(w) = v_L(w) vaut F, N ou ?. Si Fid_N ≠ ∅
et que chaque version de Fid_N a un point ouvert, alors dans le monde φ = Fid_N, chaque v_L vaut F, N ou ?. Enfin, une
clôture qui n'est pas certaine retire ⊥ du calcul, mais le certificat du cas la cite (étape 2, § 5.3) : le cas n'est
pas dans I^E. □

### 5.3 Le verdict

**Non : sans clôture d'inventaire, un code français ne peut pas être `etabli`.** L'avis de l'orchestrateur est
confirmé, et précisé de trois façons :
1. **Il y a deux clôtures en jeu, et non une.** Côté D, il faut la clôture de l'inventaire français du mot de la
   description (T4). Aucune version, anglaise ou autre, ne la remplace. Côté Δ, il faut la clôture des points d'une
   version (T5).
2. **Côté Δ, la clôture peut être celle d'une autre version**, mais seulement si cette version est déclarée fidèle
   (Q-H, options B ou C). Le ⊥ du libellé français peut alors être couvert par la version anglaise, sans clôture
   française côté Δ. Il faut de plus que la partie négative du cas ⊥ français soit calculée (point ouvert O1 du § 4) :
   tant qu'elle ne l'est pas, ce monde est `incomplet`.
3. **Conséquence pour Q-F.** L'option (B) ne rend pas la certification française possible en V1. Sous la lecture
   stricte de Q-C (Q-C' (a)), aucun code n'est `etabli` pour une description française en V1. De plus, si Fid_N = ∅,
   aucun code d'une notation qui a un libellé français n'est `etabli`, même pour une description anglaise.

**Les contre-exemples cherchés, et pourquoi ils n'en sont pas :**
- *Une autre version couvre le cas.* Elle ne couvre que le ⊥ de Δ (point 2 ci-dessus). Le ⊥ de D reste (T4).
- *Le repli D20, `mot(L, W)`.* Le noyau relie sans hypothèse `mot(fr, W)` à un atome `type(X, W)` de même langue et de
  même mot, quand W n'a aucun sens dans K (NOYAU_0_4 § 3.1-3.2, « si W n'est pas un repli »). C'est un lien certain
  sans clôture. Il est bloqué de deux façons. Les atomes de requête sont des nœuds de concept, et un repli n'atteint
  aucun nœud. Un point de libellé sans sens a pour domaine {⊥}, et aucun code ne devient `etabli` par un lemme
  (INV-Δ1 ; étape 2, § 5.2, `point_non_ferme`). Le même repli ne relie jamais deux langues : `mot(fr, W)` ≠
  `mot(en, W)`, même pour une graphie commune. Une propriété le teste (§ 10).
- *Une désignation.* Un nom propre est un point de D dont le domaine est ouvert sans `exhaustif(designe(LT, C))`
  certain. C'est une clôture d'un autre inventaire, non une exception.
- *Un atome de relation.* La table de la décision 35 est finie et déclarée : c'est une clôture par construction, dans
  son périmètre. Une suffisante faite des seules relations serait un contre-exemple formel à « sans aucune clôture ».
  Qu'il n'en existe pas dans l'index est à **contrôler mécaniquement**, et ce contrôle est délégable.
- *Une autre occurrence de D qui type la même entité* (« un oiseau, un pinson »). Elle ne couvre i_⊥ que si son propre
  inventaire est clos.
- *Un sens fixé par le lecteur* (`au_sens/3`, la sélection contextuelle B2-Lesk). Une sélection est une préférence, et
  ne retire pas ⊥. Fixer un sens sans exclusion viole (S_I) (INTERPRETATIONS § 2.6).

## 6. La symétrie : aucune langue n'est privilégiée

Une **permutation des langues** π renomme les langues dans toutes les données : les libellés, les faits `sens(L, …)`,
les clôtures et leurs périmètres, les fondements, les provenances, les fidélités, les correspondances et la langue de
la description. On note π·X l'image d'une donnée X.

**Conditions de la règle.**
- (C1) Chaque définition est paramétrée par la langue et n'en nomme aucune : compilation, ressource de typage, noyau
  (LT et LQ sont des paramètres, NOYAU_0_4 § 3.1), vérificateurs.
- (C2) Les relations entre versions sont symétriques. La vitalité d'une arête d'un graphe biparti ne dépend pas du côté
  de chaque sommet. N est symétrique (étape 2, § 4.9.2). La contrainte P_trad~ est la même dans les deux sens
  (étape 2, § 4.9.3).
- (C3) Fid_N et Infid_N se calculent à partir de faits de fidélité et de provenance, transportés par π. Aucun défaut
  ne dépend de la langue.
- (C4) ⊕ est commutative et associative. La définition 10 ne nomme aucune langue.

**Théorème T6 (invariance).** Sous (C1) à (C4), pour toute permutation π, Syn(Π(π·N, π·D)) = Syn(Π(N, D)).
*Preuve.* L'application w = (i, ι, φ) ↦ π·w = (π·i, π·ι, π(φ)) est une bijection des mondes de (N, D) sur ceux de
(π·N, π·D). Pour les lectures et les cas, c'est (C1) et (C2). Pour les mondes de fidélité, c'est (C3) : φ ∈ M_N si et
seulement si π(φ) ∈ M_{π·N}. Par (C1), v_{π(L)}(π·w) = v_L(w) et la certification se transporte. Par (C4),
⊕_{L'∈π(φ)} v_{L'}(π·w) = ⊕_{L∈φ} v_L(w). Le profil de (π·N, π·D) est donc l'image du profil de (N, D) par une
bijection qui garde valeurs et certifications. Syn ne dépend que de ces valeurs et certifications : il est le même. □

**Ce que T6 dit, et ce qu'il ne dit pas.** La règle ne privilégie aucune langue. Les **données** peuvent le faire :
WordNet est plus riche que WOLF, et une clôture anglaise peut être justifiée avant une française. Cette asymétrie se
lit alors dans les fondements et les périmètres cités, et non dans la règle. C'est ce que demande E3. Ce qui romprait
T6 : une constante de langue dans une règle (la phrase retirée du § 4.2 de l'étape 2) ; une fidélité par défaut pour
une langue nommée ; un ordre des versions qui changerait un statut ; une borne de cas comptée pour une seule langue.
L'échange des langues (M1, étape 2 § 7.2) devient un test de cette architecture tout entière.

## 7. Les liens lexicaux de la PR #126 : des liens typés entre mots

- **Ce qu'ils sont.** `lien_lexical(L1:Mot1[:SensSource], L2:Mot2, Type, Temoins, Statut)`, où Type vaut
  `equivalence_traduction`, `generalisation`, `specialisation` ou `compatibilite`. Le type vient d'un jugement, et le
  statut est `proposee` tant qu'aucune attestation ne le change. Ils relient des **mots**, ou des sens de dictionnaire,
  de deux langues. C'est le pas (1) de `docs/ATTESTATION_ACCORD.md` § 2.3.
- **Ce qu'ils ne sont jamais.** Une identité de concept (`meme_concept`) ; un fait `sens(L, Cat, W, C)` certain ; une
  clôture ; une prémisse d'exclusion. Le rattachement de W à un concept (le pas (2), `mono(W)`) est une assertion
  distincte. Hors d'un périmètre où la clôture de W est justifiée (§ 5.1), elle dit seulement « W peut désigner c, et
  WordNet ne lui donne que c ». La mesure de la PR #126 la réfute comme détermination d'une équivalence sur son
  périmètre : 25 non-équivalences sûres sur 200, dont 13 inclusions, et 0 faux.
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

**À K :**
- (K-a) les versions et leur provenance, `version_libelle/4`, avec la lignée de chaque traduction quand elle est connue ;
- (K-b) les fidélités, `fidelite/3` (défaut `hypothese`), et les infidélités attestées, `infidelite/3` ;
- (K-c) les clôtures dans un périmètre, `cloture/7` (§ 5.1). C'est une extension de `regle_exhaustivite/7` et de
  `conditions(Langue, Perimetre)` (SPECIFICATION_K § 7.2), avec la coordonnée d'usage. Elle demande un K nommé par
  usage : le K des libellés pour la ressource de typage, celui des descriptions pour le noyau. Les invariants INV-X1 et
  INV-X2 restent ;
- (K-d) les liens lexicaux typés (§ 7), séparés des faits `sens/4` ;
- (K-e) des nœuds de concept indépendants des langues. Le concept d'une notation, `icn(N)`, est un nœud ; K **peut**
  accueillir des concepts qui ne sont pas des synsets (ceux de l'AAT, par exemple), avec leur provenance, pour que la
  couche des concepts ne se réduise pas au lexique anglais. C'est permis, non requis en V1 ;
- (K-f) aucune règle de K ne nomme une langue. Un fondement dépend d'une ressource, non d'une langue (C1).

**À la couche Iconclass** (l'adaptateur) : construire Q_N à partir des versions ; énumérer les mondes, ou appliquer
l'approximation sûre du § 4 en la déclarant ; et sortir, pour chaque code, les valeurs par version et par monde, les
divergences et les prémisses de fidélité citées. Une borne B s'applique au produit des cas et des mondes ; au-delà, le
statut est `incomplet`, raison `borne_des_cas(B)`.

## 9. Garanties, et la question Q-H

**Ce qui est gardé.**
- La sûreté positive (INTERPRETATIONS, proposition 1), sous ses prémisses, plus la fidélité des versions de chaque monde.
  Sous F∨, un code `etabli` est juste dès qu'une version au moins est fidèle, quelle qu'elle soit.
- ⊥ n'est jamais retiré ; D7, INV-Δ1, INV-NEC tiennent.
- L'absence de priorité de signe (proposition 3) : ⊕ et la définition 10 sont invariantes par la dualité V ↔ F.
- La symétrie des langues (T6).
- La prudence : à fidélités fixées, ajouter une version qui n'est pas dans Fid_N ne crée jamais un `etabli`. Elle
  ajoute des mondes, et V ⊕ x ∈ {V, B}.
- Une divergence est représentée, à trois niveaux : le lien lexical, la formalisation, la valeur B dans un monde.

**Ce qui est perdu.**
- Le raccourci « libellé anglais = définition ». Si Fid_N = ∅, un code anglais exige aussi que la version française
  l'établisse. En V1, avec ⊥ français, aucun code d'une notation qui a un libellé français n'est `etabli`, même pour une
  description anglaise. Le plan d'avant le 25/12 laissait cette possibilité ouverte, sous K1.
- Une partie de l'exactitude, si l'on calcule l'approximation par version (§ 4).
- Du temps de calcul : |Λ_N| fois plus d'appels au noyau, au plus.

**Q-H. La fidélité des versions** (décision de la propriétaire ; je ne la tranche pas). Toutes les options supposent F∨
admis comme postulat de définition (§ 3). Sinon, rien ne s'établit par un libellé.
- **(A) F∨ seul : Fid_N = ∅ partout.** Un code n'est `etabli` que si chaque version l'établit. Cette option est
  symétrique et la plus sûre : une traduction libre ou fautive ne certifie rien. Son coût : en V1, rien n'est `etabli`
  pour les notations qui ont un libellé français (T5, avec Q-C). La certification attend des clôtures dans toutes les
  langues.
- **(B) Chaque version publiée est fidèle : Fid_N = Λ_N.** Cette option est symétrique. Une seule version suffit, et le
  ⊥ français du libellé est couvert par l'anglais. Elle contredit « une traduction ne garantit pas une équivalence
  sémantique exacte ». Une traduction fautive certifie un faux code : « palanquin » pour *howdah* (46C1316141,
  `docs/ATTESTATION_ACCORD.md`, § 2.6) établirait 46C1316141 pour un palanquin.
- **(C) La fidélité se déclare par version, sur une provenance explicite.** Une version est fidèle si sa provenance le
  fonde : la version d'origine, quand Iconclass la documente pour la notation, ou une relecture humaine par notation ou
  par branche. Sinon, elle est une hypothèse. La règle reste invariante (T6), parce qu'elle lit une provenance et non
  un nom de langue. Si la provenance désigne surtout l'anglais comme version d'origine, l'anglais suffira souvent, mais
  explicitement, par une donnée citée : ce n'est pas une supériorité implicite. Dire si cette asymétrie explicite est
  acceptable revient à la propriétaire.
- **Recommandation.** (A) en attendant, puisque c'est le choix le plus prudent ; (C) comme voie de reprise, notation par
  notation, avec une provenance vérifiable. Je déconseille (B) : c'est la seule option qui certifie un faux code sur un
  exemple connu.

**Q-C' (rappel, étape 2 § 10.2).** La lettre de Q-C (« jamais en V1 » pour le français) et son commentaire (« toute
clôture justifiée dans un périmètre explicite ») ne disent pas la même chose. Tant que la lecture stricte s'applique, T4
ferme toute certification française en V1, quelle que soit la réponse à Q-H.

## 10. Propriétés à tester (sur des K et des notations construits d'après cette spécification)

Ces tests sont délégués. Celui qui implémente ne les écrit pas, et aucun attendu n'est tiré d'une sortie du moteur.
- **T6, échange des langues.** Permuter en et fr dans toutes les données donne le même statut, et des valeurs par
  version permutées.
- **T4.** Une description dont aucun point n'est clos n'a aucun code `etabli`, sur des requêtes de toutes formes,
  quelles que soient les fidélités. Mutant à refuser : un `etabli` dont un lien R1 porte `sens_inventorie`.
- **T5.** Si Fid_N = ∅, une version qui a un point ouvert empêche `etabli`. Si Fid_N = {L}, la version L doit être
  close. Si Fid_N = {L} et qu'une autre version a un appui négatif, le statut n'est pas `etabli` (monde de valeur B).
- **Approximation.** Sur des cas aléatoires, à graine fixe écrite dans le test, avec au moins 1 000 essais, aucun
  `etabli` de l'approximation n'est refusé par la règle exacte. Un cas construit exhibe l'incomplétude.
- **N2.** Une même requête à nœuds, appelée avec LQ = en et LQ = fr, donne la même preuve au terme `langues/2` près.
- **N3.** `mot(fr, W)` n'atteint jamais `mot(en, W)`.
- **Prudence.** À fidélités fixées, ajouter une version hors de Fid_N ne fait jamais apparaître un `etabli`.
- **Aucun lien lexical n'est une identité.** Le chargeur refuse un `lien_lexical` qui produirait `meme_point/3` ou un
  fait `sens/4` certain.
