# Campagne A : qualification fonctionnelle des individus de K (spécification, version 1, 17/12)

Rôle : `formal-architect`. Statut : **spécification**, rien n'est implémenté. Aucun fichier du dépôt n'a été modifié.
Base : dépôt `/home/user/oedipamaas`, HEAD `95a908bd229935456b7127c4fc446e84c81f65a5` (main, détaché) ; registre des
décisions dans sa version la plus récente (`/tmp/wt-docs/docs/REGISTRE_DECISIONS.md`, F-1, F-2, F-3, F-26).

Lu : `CLAUDE.md` ; le registre (F-0 à F-3, F-26) ; `docs/SPECIFICATION_K.md` (§ 2 à 7) ; `docs/NOYAU_0_4.md` (arbitrages de
la tranche 2, § 1, 2, 3, 6, 7, 8) ; `docs/POLITIQUE_PREFERENCE.md` (§ 6.1, 6.1 bis, 12.3) ; `docs/FONDEMENTS.md` (repérage) ;
`oedipamaas/socle/satisfaction.pl` (interface K, INC-4 à INC-6, préconditions) ; `oedipamaas/socle/sortie_noyau.pl`
(qualification, exploitabilité) ; `oedipamaas/k/commun_k.pl`, `construire.pl`, `compiler.pl`, `qualifier.pl`, `format_k.pl` ;
le harnais `tests/plunit/donnees_noyau04/t_harnais.pl` et `cas_0_4.pl` ; l'oracle `tests/oracle/oracle_noyau_04.py` (tranche 2) ;
les outils et le rapport de la mesure nulle du 17/12. Rien de la liste du § 3 de `docs/ORGANISATION_AGENTS.md` n'a été ouvert.

Essais de l'architecte (contre-exemples, exécutés le 17/12 sur le harnais et l'oracle, sans rien modifier) :
`/home/user/donnees/etudes/campagne_a_1712/essais/` (scripts, `sorties.txt`, `SHA256SUMS`).

---

## 0. Le cadre

**La décision (17/12, propriétaire), citée.** « construire un K synthétique représentatif, versionné, comprenant des individus,
des alias certains et incertains, des distinctions certaines, des homonymes, des désignations ambiguës, des clôtures
attestées et postulées, ainsi que des conflits entre alias et distinctions. Mesurer F-2, F-3 et F-26 sur ce jeu, avec des
contre-exemples ciblés, un oracle indépendant et des tests de mutation. Il doit être possible de tester les propriétés
logiques sans attendre un référentiel d'individus complet. » « Aucune exhaustivité réelle ne doit être inférée de la seule
présence des individus dans K. Et aucune clôture par postulat ne doit être présentée comme une attestation empirique. Ne
bloque pas les tests du noyau. »

**Ce que « mesurer » veut dire sur un jeu synthétique.** Les proportions d'un K synthétique sont fixées par sa conception :
une fréquence mesurée sur lui n'a **aucune valeur de population**. La campagne A mesure donc trois choses, et seulement
celles-là :
1. **la conformité** du noyau aux propriétés énoncées (§ 2), avec 0 violation exigée ;
2. **les mécanismes** : pour chaque famille de cas, quelles configurations déclenchent un conflit (F-2), une perte (F-3),
   une incomplétude (F-26), avec un contre-exemple minimal pour chacune ;
3. **des taux conditionnels par famille**, publiés comme tels (« dans la famille F8 telle que construite »), jamais agrégés en
   une fréquence globale. La fréquence réelle relève du K de la campagne B (clés réelles). Voir la question Q-P1.

**Trois séparations tenues partout dans ce document.**
- La **valeur de Belnap** d'une requête dans une interprétation ; sa **robustesse** sur les interprétations admissibles
  (supervaluation, § 2.0) ; son **statut de certification** (`etablie`, `etablie_sous_hypotheses`, `non_certifiee`, …).
- La **validité d'une dérivation positive** (un lien d'appui existe) et la **validité de sa certification** (une combinaison
  compatible, INC-1 à INC-6, sous hypothèses ou non).
- Les **appuis positifs** (liens de nom, contraintes `distincts` établies) et les **appuis négatifs** (négation certaine d'un
  nom, réfutation documentaire de `meme`).

**Deux couches de K.** La campagne fournit le même K synthétique sous deux formes :
- **la couche I (interface)** : un module Prolog qui implémente directement l'interface K 0.4 de la tranche 2, comme le harnais
  de `t_harnais.pl`. Elle porte **toutes** les familles, y compris ce que le constructeur ne sait pas compiler (§ 1.4). C'est
  elle qui qualifie le fonctionnement logique, sans référentiel d'individus ;
- **la couche C (construction)** : une configuration de `construire.pl` (individus, relations d'individus, jugements d'essai,
  clôtures déclarées, postulats), compilée en un `k.pl`. Elle qualifie la chaîne réelle (provenance, statut effectif,
  INV-X2, postulats), sur le sous-ensemble constructible aujourd'hui.

---

## 1. Le schéma des faits

### 1.1 Ce que le noyau consomme réellement (interface K 0.4, tranche 2)

Source : `satisfaction.pl` (en-tête de `satisfaire/5`, section « Les individus et les noms propres ») et `NOYAU_0_4.md`, § 1.2
et § 6. Le noyau **n'appelle que** ces prédicats du module K ; il ne lit ni `individu/3`, ni `relation_individus/5`, ni les
jugements.

| prédicat de K | sens | arguments | lecture par le noyau |
|---|---|---|---|
| `cle_de_nom(+Nom, -Cle)` | la clé d'une forme de nom | atomes | recherche de candidats seulement ; une égalité de clés n'est jamais une identité (P6) |
| `designe(L, Cle, I)` | dans la langue L, Cle est un nom de l'individu I | langue, clé, identifiant | Dom(L, Cle) = {I : `designe(L, Cle, I)`} ; un K qui ne le définit pas n'a aucun individu |
| `alias(I1, I2)` | deux identifiants d'un même individu | identifiants | clos par le noyau (réflexif, symétrique, transitif, D33) ; deux fermetures : par les alias **certains** (`alias_mem(cert)`) et par les alias **quelconques** (`alias_mem(tout)`) |
| `distincts(I1, I2, Source)` | deux individus différents | identifiants, source | `certainement_distincts/4` : un fait certain entre les classes d'alias certains |
| `exhaustif(designe(L, Cle))` | Dom(L, Cle) est complet | langue, clé | la clôture ; **seule une clôture certaine compte** ; une clôture visible non certaine vaut absence (`designation_supposee`, sans hypothèse sur l'exhaustif) |
| `fondement(Fait, F)` | le fondement d'un fait visible | `attestee(Prov)` \| `postulat(Id, Prov)` \| `hypothese(Nature, Prov, conditions(L, Perimetre))` | **certain** ⇔ `attestee/1` ou `postulat/2` (`certain_fondement/1`) ; exactement une solution (INV-K1), sinon erreur |
| `version(V)`, `perimetre(P)` | identité du K | termes | `version/1` entre dans la preuve ; aucune lecture logique |

**Préconditions contrôlées par le noyau** à la première utilisation d'un K (une fois par signature) : INV-K5 (aucun alias certain
entre deux individus certainement distincts : `error(k_invalide(inv_k5(I1, I2)), _)`), puis INV-X1 des désignations (une
clôture `attestee` dont un membre visible n'est pas `attestee` : `error(k_invalide(inv_x1(L, Cle, I)), _)`). Jamais un repli.

**Le schéma des faits synthétiques de la couche I.** Un cas déclare une liste de faits marqués :

| marque | fondement rendu par le module | usage dans la campagne |
|---|---|---|
| `att(F, Prov)` | `attestee(Prov)` | attestation **d'essai** : `Prov = prov(essai_campagne_a, relecteur(fixture_campagne_a), Ref)` |
| `post(Id, F, Prov)` | `postulat(Id, Prov)` | postulat nommé : `Id` est un atome unique par postulat (par exemple `p_clot_david`) |
| `prop(F, Prov)` | `hypothese(connaissance_non_attestee, Prov, conditions(L, essai))` | relation proposée |
| `cont(F, Prov)` | `hypothese(connaissance_contestee, prov(..., [J1, J2]), conditions(L, essai))` | relation contestée, avec les deux jugements qui se contredisent |

avec `F` parmi `designe(L, Cle, I)`, `alias(I1, I2)`, `distincts(I1, I2, Src)`, `exhaustif(designe(L, Cle))`, et
`L` la langue du fait (`toutes` pour `alias` et `distincts`, comme le harnais). Les marques à arité 1 du harnais existant
(`att(F)`, `post(I, F)`, …) restent admises ; la campagne exige la **provenance explicite** pour que l'attestation d'essai et le
postulat soient distinguables dans les faits eux-mêmes. La visibilité par mode suit le harnais : `complet` voit tout ;
`attestees_seules` ne voit que les faits certains, et une clé (L, Cle) dont un `designe` non certain est retiré perd tout
`exhaustif(designe(L, Cle))` (INV-K4 étendu). `cle_de_nom/2` est **celle du K réel** (`oedipamaas/k/cle_noyau.pl`), et non
`upcase_atom/2` du harnais : c'est elle qui crée les homonymes à diacritiques (« Pâris », « Paris »).

### 1.2 Ce que le constructeur compile (couche C)

Source : `format_k.pl` (schémas `config` et `k`), `qualifier.pl`, `compiler.pl` (`individus_k/11`, `exhaustivites_designation/8`).

| terme de configuration | terme compilé | fondement compilé |
|---|---|---|
| `individu(Id, Source, Noms)` | `individu_k(Id, Noms, Cles)` ; un `designe_k(L, Cle, Id, Source)` **pour chaque nom et chaque langue de `protocole:langues/1`** | toujours `attestee(prov_k([individu(Id)], []))` |
| `relation_individus(Etiq, alias, I1, I2, Src)` + jugements | `alias_k(I1, I2, Src, Rel, Prov)` **si et seulement si** la relation est `attestée`, non contestée, sur jugements recevables (`appui_permis/2`) | `attestee(prov_k(Items, Jugements))` |
| `relation_individus(Etiq, distinction, I1, I2, Src)` + jugements | `distincts_k(…)`, `distinction_individus_k(…)`, mêmes conditions | `attestee(…)` |
| `config(relation_exhaustivite_designation, rd(Etiq, L, Cle, Individus))` + jugements | `exhaustif_designe_k(L, Cle, relation(Rel))` si la liste égale Dom(L, Cle) compilé, non vide (INV-X2) | `attestee(prov_k(…, Jugements))` si attestée ; `hypothese(…)` si proposée ou contestée (visible en `complet` seulement) |
| `postulat(P, …)` complet + `config(relation_postulat, rp(P, exhaustivite_designation, [L, Cle, Individus]))`, P cité par le K nommé | `exhaustif_designe_k(L, Cle, postulat(P, Rel))` sous INV-X2 | `postulat(P, prov_k([rel(Rel)], []))` ; une attestation de la même relation l'emporte (§ 1.2 de NOYAU 0.4) |
| (aucun) | `cle_ambigue_k(Cle, Individus, Causes)` | rapport seulement : plusieurs individus, ou clé aussi lemme d'une ressource |

Les jugements d'essai ont pour source `personne(fixture_…)` (`source_d_essai/1`) : le manifeste porte alors `usage(tests)`, et
`sortie_noyau:exploitabilite/9` ne rend **aucun** code exploitable (« K d'essai »). Toute la couche C de la campagne est donc,
par construction, un K d'essai.

### 1.3 La provenance d'une clôture

- **Attestée** : `attestee(prov_k(Items, Jugements))` cite la relation `exhaustivite_designation` et les jugements recevables
  qui l'attestent ; chaque jugement nomme sa source et sa méthode (INV-Q1). Dans la campagne, la source est toujours un
  relecteur d'essai (`personne(fixture_campagne_a)`) : c'est une **attestation d'essai**, jamais une attestation empirique.
- **Postulée** : `postulat(P, prov_k([rel(Rel)], []))` ; P est un postulat complet (énoncé, justification, version, cas,
  contre-exemples, INV-P1) cité par le K nommé.
- **Dans la sortie**, seule la clôture postulée est nommée (`qualification.postulats`, B1) ; une clôture attestée n'est pas
  listée (aucun champ « attestations »). Ce n'est pas un défaut au regard des décisions actuelles ; la provenance d'une
  attestation reste lisible par `K:fondement/2`.

### 1.4 Ce qui manque (constaté, rien n'est inventé)

| id | écart | effet sur la campagne | renvoi |
|---|---|---|---|
| **G-1** | Le constructeur **ne compile aucun alias ni aucune distinction non attestés**, même en mode `complet` (`compiler.pl`, `individus_k/11` : « Seules les relations attestées et non contestées sont émises » ; les autres sont comptées dans `compiler_relations_d_individus_non_attestees`). Or `NOYAU_0_4.md` § 1.4 et `SPECIFICATION_K.md` § 7.2 disent que `complet` rend visibles **toutes** les relations non rejetées, avec leur fondement. | Un conflit F-2 (« alias non certain contre `distincts` certain ») **ne peut exister dans aucun K compilé** : la décision F-2 (a) (« le conflit reste dans K ») n'a d'objet, aujourd'hui, que dans la couche I. F-2 et F-3 se mesurent donc sur la couche I ; la couche C ne vérifie que le compte des relations non compilées. | Q-A1 |
| **G-2** | `individu(Id, Source, Noms)` n'a **pas de langue par nom** : chaque nom désigne dans toutes les langues traitées. | Pas d'homographe interlangue (même clé, individus différents selon la langue) dans la couche C ; la famille F6 n'est que dans la couche I. | information |
| **G-3** | `designe_k` est **toujours** `attestee` : aucune désignation proposée ou contestée n'est constructible. | INV-X1 des désignations et INV-K4 étendu ne sont exerçables que dans la couche I. | information |
| **G-4** | Un postulat d'espèce `alias` ou `distinction` (`rp(P, alias, …)`) n'est pas compilé par `individus_k/11` (qui ne lit que `relation_individus_k` qualifiées). | Les alias et distinctions postulés sont de la couche I seulement. La décision ne demande que des **clôtures** postulées : sans conséquence. | information |
| **G-5** | Une **réfutation** documentaire (`ecartee` de `meme`) fondée sur des clôtures **postulées** est rendue à l'identique d'une réfutation sur clôtures attestées : `refutation(Sigma, substitution, [documentaire(Source)])`. La sortie (`ecartes`) ne porte aucun postulat ; B1 ne couvre que les preuves. Essai : `essais/essai_refutation_postulat.pl`. | L'invariant « aucune clôture postulée présentée comme une attestation » ne peut pas être vérifié pour les conclusions **négatives** ; il est mesuré (compte), non exigé, jusqu'à la décision. | Q-A3 |
| **G-6** | `exploitabilite/9` ne lit pas `qualification.postulats` : un code `etabli` dont la preuve repose sur une clôture **postulée**, dans un K d'usage `normal`, serait `exploitable: true` (usage `certifie`). La réserve de F-1 dit qu'une clôture postulée « ne suffit jamais, à elle seule, à qualifier une donnée d'entraînement comme fiable ». Latent : aucun K livré n'a de clôture. Invisible dans la campagne (usage `tests`). | Mesuré dans un test unitaire de la sortie (usage `normal` forcé), non exigé, jusqu'à la décision. | Q-A4 |
| **G-7** | Aucune mesure n'est possible sur la couche C pour F-2 tant que G-1 tient ; `f2_conflits.pl` y rendra 0 par construction. | Le zéro est **structurel** et doit être écrit comme tel (comme le 17/12). | Q-A1 |

Le noyau lui-même (`satisfaction.pl`) consomme tout ce que demandent les familles de la campagne : **aucun manque côté noyau**
pour la couche I. Les manques sont dans le constructeur (G-1 à G-4) et dans la sortie (G-5, G-6).

---

## 2. Les propriétés

### 2.0 Notations et sémantique de référence (pour l'oracle sémantique O2)

Soit V la vue d'un K (ses faits visibles et leurs fondements, pour un mode), G un graphe du **fragment** (entités, noms de
l'auteur avec porteur présent, noms niés `neg/1`, distinctions textuelles `distinct/2` ; ni énonciateur cité, ni nom contesté),
LT et LQ les langues, et Π un ensemble de postulats tenus pour vrais.

**Un monde** W = (Pers, ι, ρ, D) : Pers un ensemble fini de personnes ; ι : identifiants de V → Pers ; ρ : classes de G → Pers ;
D : (langue, clé) → parties de Pers.

**W ⊨_Π V** si, pour chaque fait **certain** de V (fondement `attestee`, ou `postulat(P, _)` avec P ∈ Π) :
`alias(I, J)` ⇒ ι(I) = ι(J) ; `distincts(I, J, _)` ⇒ ι(I) ≠ ι(J) ; `designe(L, C, I)` ⇒ ι(I) ∈ D(L, C) ;
`exhaustif(designe(L, C))` ⇒ D(L, C) ⊆ {ι(I) : `designe(L, C, I)` visible, de tout fondement}. Les faits non certains ne
contraignent rien.

**W ⊨ G** si : un nom `nom(A, E, Nom, P)` non nié donne ρ(cl(E)) ∈ D(LT, cle(Nom)) ; un nom nié donne ρ(cl(E)) ∉ D(LT, cle(Nom)) ;
`distinct(E1, E2)` donne ρ(cl(E1)) ≠ ρ(cl(E2)). `cle(Nom)` est `K:cle_de_nom(Nom)`, exportée avec le cas.

**Adm_Π(V, G)** = {W : W ⊨_Π V et W ⊨ G}. Il suffit de |Pers| ≤ |identifiants| + |classes| (une personne nouvelle par classe au
plus) : la recherche est finie.

**Une instance q[σ]** de la requête est vraie dans W selon : `nom(x, Ks)` : ρ(σ(x)) ∈ ⋃_{Kq ∈ Ks} D(LQ, Kq) ; `distincts(x, y)` :
ρ(σ(x)) ≠ ρ(σ(y)) ; `meme(x, y)` : = ; `et`, `ou` : classiques. q[σ] est **S-vraie** (resp. **S-fausse**) sous Π si elle est vraie
(resp. fausse) dans tout W de Adm_Π ; **vide** si Adm_Π est vide.

Notations du contrat : Π_tous = tous les postulats de V ; Π_∅ = aucun. Une arête d'alias non certaine (U, V) est **réfutée**
si `certainement_distincts(U, V)` (les classes d'alias certains de U et de V sont séparées par un `distincts` certain) ; elle
est alors fausse dans tout W de Adm_{Π_tous}. K⁻ désigne K privé de ses alias non certains réfutés : **K et K⁻ ont les mêmes
mondes admissibles**.

### 2.1 Invariants transversaux (les trois exigences de la décision)

**EX (aucune exhaustivité réelle inférée de la présence).**
- **EX-1 (constructeur).** Pour toute configuration, `exhaustif_designe_k(L, Cle, S)` n'est compilé que si S est
  `relation(R)` d'une relation `exhaustivite_designation` déclarée, ou `postulat(P, R)` d'un postulat complet cité. Aucun
  ensemble d'individus, aussi grand soit-il, n'en produit un. (Mutant MC2, § 5.)
- **EX-2 (noyau, théorème).** Si aucune clôture `exhaustif(designe(LT, C))` n'est certaine pour la clé C, tout appui de nom
  par C porte `designation_supposee` (§ 6 : R1 hors clôture certaine, R2, « par la clé »). Donc : sans clôture certaine, aucune
  preuve sans hypothèse ne cite un appui de nom, ni une contrainte `documentaire` (qui exige des désignations closes), et
  aucune réfutation `documentaire` n'existe.
- **EX-3 (sémantique).** Tout `etablie` est S-vrai sous Π_tous (S-1 ci-dessous) ; O2 admet des personnes hors de K pour toute
  clé non close : une conclusion qui supposerait « tous les X sont dans K » serait fausse dans un monde admissible.
- **EX-4 (statique).** L'option `individus(convention_cle)` de l'adaptateur historique (clôture conventionnelle par clé) n'est
  employée que par les comparaisons avec 0.3 ; aucune configuration de K d'usage `normal`, aucune commande de codage ne
  l'active. Contrôle : recherche dans les configurations livrées et les points d'entrée de la commande.
- **EX-5 (rapports).** Aucun rapport de la campagne ne présente Dom_K(L, C) comme l'ensemble réel des individus d'un nom ;
  les taux sont toujours conditionnels à une famille synthétique.

**AFF (affichage des postulats ; aucune clôture postulée présentée comme attestée).**
- **AFF-1 (preuves, B1).** Pour tout code de la couche I traduit par `codes_vers_json/5` (KCtx `kctx(M, V, "tests")`),
  `qualification.postulats` **égale** l'ensemble des P tels qu'un fait de fondement `postulat(P, _)` soit employé par une preuve
  du code (faits de ses chemins cités, exhaustivités, et faits de ses contraintes : clôtures, `designe`, alias et `distincts`
  certains d'une contrainte `documentaire`). L'égalité est exigée (ni omission, ni ajout).
- **AFF-2 (suffisance sémantique).** Si q[σ] est certifiée `vraie` et n'est pas S-vraie sous Π_∅, alors
  `qualification.postulats` ≠ ∅ et q[σ] est S-vraie sous Π = `qualification.postulats`. (Les postulats affichés suffisent à
  la conclusion ; aucune attestation n'est sous-entendue.)
- **AFF-3 (réfutations).** Si une réfutation de q[σ] n'est pas S-fausse sous Π_∅, la sortie devrait identifier un postulat.
  **Aujourd'hui non satisfaite** (G-5) : mesurée, non exigée, jusqu'à Q-A3.
- **AFF-4 (constructeur).** Une clôture déclarée seulement par postulat a le fondement `postulat/2`, jamais `attestee/1`
  (mutant MC1) ; une clôture déclarée par relation **et** postulat, attestée, a `attestee/1` (la relation l'emporte, § 1.2 de
  NOYAU 0.4) et le manifeste compte les deux sources.
- **AFF-5 (usage).** Tout K de la campagne dont un jugement vient d'un relecteur d'essai porte `usage(tests)` ; tout code tiré
  d'un tel K a `exploitable: false` avec la raison « K d'essai ». Les rapports écrivent « attestée (essai) », jamais
  « attestée » seul.

**PRE (préconditions).** Un K qui viole INV-K5 lève `k_invalide(inv_k5(…))` avant toute réponse ; INV-X1, ensuite,
`k_invalide(inv_x1(…))` ; le témoin est le premier dans l'ordre standard ; le vérificateur rejette avec la raison `fondements`.

**S (correction sémantique, oracle O2, fragment du § 2.0).**
- **S-1.** Toute certification `vraie` de q[σ] (statut `etablie`) rend q[σ] S-vraie sous Π_tous. Un échec est une
  **escalade** (invariant de sûreté), jamais un ajustement d'O2.
- **S-2.** Toute réfutation (`ecartee`) de q[σ] rend q[σ] S-fausse sous Π_tous.
- **S-3 (mesure).** Le nombre de certifications `vraie` dont Adm_{Π_tous} est vide (vérité vide) : mesuré, sans critère.
- **S-4 (mesure).** Pour chaque certification seulement `sous_hypotheses`, si q[σ] est S-vraie : c'est une prudence du noyau,
  comptée par cause (INC-5, INC-6, D26, désignation supposée, B4).

### 2.2 F-2 : conflits alias non certain / `distincts` certain

**Définition.** Un conflit est une arête d'alias non certaine (U, V) réfutée (§ 2.0). Il est **direct isolé** si, dans K privé de
cette arête, la composante d'alias quelconques de U est la classe d'alias certains de U, et de même pour V. Sinon, il est
**sur un chemin** (un nœud intermédiaire d'une chaîne d'alias non certains).

- **F2-P1 (neutralisation, conflit direct isolé).** Soit K valide et K' = K + a, a un conflit direct isolé. Pour tout graphe du
  fragment et toute requête :
  (i) toute σ certifiable sous K' l'est sous K ;
  (ii) si σ a une combinaison sans hypothèse sous K' (recherche exhaustive), elle en a une sous K ;
  (iii) toute réfutation sous K' existe sous K, et les appuis négatifs certains sous K' sont parmi ceux de K ;
  (iv) en particulier INC-5 (B5) donne le même verdict de compatibilité pour tout couple de candidats sous K et sous K'.
  *Argument (esquisse, non une preuve complète : c'est une proposition à tester ; un contre-exemple généré est une escalade)* :
  toute chaîne qui emprunte a porte `connaissance(alias(U, V))`, que B4 (INC-4) rend incompatible, puisque la
  promotion de a viole INV-K5 ; les lectures sur alias quelconques (négation possible, D26, distinction supposée, INC-6) ne
  font qu'ajouter des hypothèses ou retirer des combinaisons ; B5 neutralise a pour INC-5, et l'isolement garantit qu'aucun
  autre couple n'est nouvellement relié. Le statut rendu par le premier parcours peut toutefois changer dans le sens
  **plus fort** sur un cas d'incomplétude (F-26 : INC-6 retire la première combinaison et le parcours en trouve une nulle) ;
  (ii) porte donc sur l'existence, et les écarts de statut sont rapportés avec F-26.
- **F2-P2 (comparaison globale, mesure).** Pour tout K, comparer res(K) et res(K⁻) (mêmes mondes admissibles) : un écart où K
  est **moins fort** que K⁻ est une prudence due à un alias réfuté (comptée par site : INC-6, D26, distinction supposée,
  négation possible, R2 évincé par R1) ; un écart où K est **plus fort** que K⁻ est la **limite déclarée de B5** (F-0) et se
  compte à part.
- **F2-L1 (limite déclarée, témoin minimal, vérifié).** K : `DAVID` clos sur i_x, `GOLIATH` clos sur i_y (attestés),
  `prop(alias(i_x, i_i))`, `prop(alias(i_j, i_y))`, `att(distincts(i_i, i_j, src))` ; graphe : une entité e1 nommée
  « david » et « goliath » ; requête `et([nom(x, ['DAVID']), nom(x, ['GOLIATH'])])`. Sans l'arête réfutée `alias(i_i, i_j)` :
  `non_certifiee` (INC-5). **Avec elle : `etablie`, sans hypothèse** (le couple (i_x, i_y) est relié par un chemin, et leurs
  classes d'alias certains ne sont pas séparées). La lecture exacte (un chemin dont la promotion respecte INV-K5) donnerait
  `non_certifiee`. Noyau et oracle 0.4 s'accordent (`essais/sorties.txt`). Un fait que K réfute de façon certaine rend donc
  **inconditionnel** ce que son absence rendait non certifiable. Ce cas reste un attendu du contrat (limite ratifiée par F-0) ;
  il est signalé à la propriétaire comme information (Q-P2).
- **F2-M (mesure F-2 proprement dite).** Sur chaque K de la campagne : nombre de conflits directs isolés, directs non isolés et
  sur chemin ; composantes touchées ; couples de clés concernés ; écarts F2-P2. L'outil `f2_conflits.pl` (17/12) est rejoué
  sur la couche I (`--module-harnais`, adapté au module de la campagne) et sur la couche C ; ses comptes doivent **égaler** les
  conflits déclarés par construction (fait de métadonnée `conflit_declare(U, V, direct | chemin)` dans chaque cas). Sur la
  couche C, le compte est 0 par G-1, écrit comme structurel.

### 2.3 F-3 : INC-6 et la perte de preuves

**Le contrefactuel (b) de F-3, défini ici.** La mesure du 17/12 l'avait déclaré « pas assez précis pour être simulé ». Deux
lectures de « appliquer à INC-6 la règle de B5 » existent ; une seule est sûre.
- **INC-6^couple** : INC-6 n'est violée que si tout couple de Comp(A) ∪ Comp(B) est relié au sens de B5 (`lies_inc5`).
  **Rejetée : elle n'est pas sûre.** Contre-exemple (vérifié sur l'oracle, `essais/essai_inc6_variantes.py`) : K = {`SAUL`
  clos (attesté) sur i_s ; `att(distincts(i_s, i_x, src))` ; `prop(alias(i_s, i_x))`} ; graphe : deux entités nommées « saul »,
  `distinct(e1, e2)` ; requête `et([nom(x, ['SAUL']), nom(y, ['SAUL']), distincts(x, y)])`. Le contrat rend `non_certifiee`
  (K dit avec certitude qu'un seul individu s'appelle Saul ; c'est t2_28 avec un alias réfuté en plus) ; INC-6^couple rend
  `etablie` : un alias réfuté accroché à la composante rouvre le trou que INC-6 étendue a fermé.
- **INC-6^arête (retenue comme définition de diagnostic)** : INC-6 calculée sur les composantes du graphe d'alias **privé de
  ses arêtes réfutées**. Les alias certains ne sont jamais réfutés (INV-K5) : le noyau d'identité certaine de INC-6 est gardé.
  Sur le contre-exemple ci-dessus : `non_certifiee` ; sur le cas AMNON ci-dessous : `etablie`. Elle reste plus prudente que la
  lecture exacte (un chemin réfuté sans arête réfutée n'est pas coupé). **Ce n'est pas une proposition de modification du
  noyau** : c'est l'instrument de mesure de F-3 ; la décision (b) reste à la propriétaire, sur mesure réelle.

**Propriétés et mesures.**
- **F3-P1 (inclusion).** Pour tout cas : les certifications sous INC-6 sont parmi celles sous INC-6^arête, elles-mêmes parmi
  celles sans INC-6 (`inc = (1, …, 5)`). (Vérifiée sur O1 ; aucune variante n'est installée dans le noyau.)
- **F3-P2 (la perte pertinente).** Une certification est **perdue par excès de prudence** si elle est retirée par INC-6 et non
  par INC-6^arête. Par construction, l'identité qui la bloque ne passe que par des alias réfutés, faux dans tout monde de
  Adm_{Π_tous} ; O2 le confirme (q[σ] S-vraie). Témoin minimal (vérifié sur le noyau et l'oracle,
  `essais/essai_inc6_modes.pl`, `essai_oracle_inc6.py`) : K = {`AMNON` clos sur i_a, `ABSALOM` clos sur i_b, attestés ;
  `att(distincts(i_a, i_b, bible))` ; `prop(alias(i_a, i_b))`} ; graphe : e1 « amnon », e2 « absalom », `distinct(e1, e2)` ;
  requête `et([nom(x, ['AMNON']), nom(y, ['ABSALOM']), distincts(x, y)])`. `complet` : **`non_certifiee`** ; sans INC-6 :
  `etablie` ; INC-6^arête : `etablie` ; K⁻ (sans l'alias) : `etablie`.
- **F3-M (mesure).** Par famille : certifications retirées par INC-6 (L_tot), dont perdues par excès de prudence (L_arête) ;
  statuts qui changent (`etablie` → `non_certifiee` ou `etablie_sous_hypotheses`) ; au codage simulé, `etabli` → autre. On
  rapporte aussi, à part, les pertes dues aux alias réfutés **hors INC-6** (D26, distinction supposée : cas CF-05, CF-06 du
  § 2.5), qui relèvent du même mécanisme sans être l'objet littéral de F-3.
- **F3-X (contradiction relevée, escalade Q-A2).** La propriété (b2) de `NOYAU_0_4.md` (point 10 : « sur un texte sans
  négation, le statut en `attestees_seules` n'est jamais plus fort que celui en `complet` »), encore citée par les tests de
  tranche 2, est **fausse en tranche 2**. Contre-modèle minimal : le cas AMNON **sans** la distinction (seulement
  `prop(alias(i_a, i_b))`), texte sans `neg/1` : `complet` → `non_certifiee` (INC-6 lit l'alias proposé) ;
  `attestees_seules` → `etablie` (l'alias est invisible). Noyau et oracle s'accordent : c'est le contrat, non un défaut
  d'implémentation. La cause : INC-6 retire des preuves quand on **ajoute** une connaissance incertaine, alors que le point 10
  suppose qu'une connaissance incertaine ne fait qu'ajouter des hypothèses. La campagne écrit les attendus de chaque mode
  séparément (ils sont fixés par le contrat) et **n'affirme pas (b2)** sur la tranche 2 tant que Q-A2 n'est pas tranchée.

### 2.4 F-26 : l'incomplétude de la première combinaison, à au moins deux noms, sous G1

**Définition** (`POLITIQUE_PREFERENCE.md`, § 6.1 bis). Une certification de σ est **incomplète** si le parcours rend la classe
`sous_hypotheses` alors qu'il existe une combinaison atteignable sans hypothèse (Hc = [], INC-1 à INC-6 satisfaites).

- **F26-P1 (théorème).** Si aucune clé du texte n'a de clôture **certaine** dans LT, aucune certification ayant un atome `nom`
  n'est incomplète. *Preuve* : un candidat nul d'atome `nom` est une `designation/3` R1 sous clôture certaine à chaînes
  certaines (lemme 1 du § 6.1) ; sans clôture certaine, aucun atome `nom` n'a de candidat nul ; aucune combinaison nulle
  n'existe ; la classe est `sous_hypotheses` pour le parcours comme pour la recherche exhaustive. ∎ C'est l'explication
  du zéro du 17/12 (K sans individus ni clôtures) ; l'oracle et le crochet doivent le confirmer sur toute la famille F1 sans
  clôture.
- **F26-P2 (condition nécessaire).** Une incomplétude demande au moins **deux** atomes `nom`, chacun avec un candidat nul.
  *Preuve* : avec un seul atome `nom`, INC-5 (deux appuis d'une même classe) et INC-6 (deux classes à appuis de nom) ne
  s'appliquent pas à la partie `nom` ; le parcours réduit à cet atome prend son premier candidat, nul s'il en existe un
  (rangement par L) ; la proposition 2 conclut. ∎
- **F26-P3 (G1).** Sur chaque cas, statuts et classes sont identiques sous `historique`, sous `rang_traduction_cumule` et sous
  les politiques adverses de test (dont « préfère n2 » de `ce_incompletude`) : G1 interdit toute clé de préférence sur un atome
  `nom`.
- **F26-P4 (contrôles).** `ce_incompletude` : `historique` rend `etablie_sous_hypotheses`, la recherche exhaustive trouve une
  combinaison nulle : 1 incomplétude. Contrôle négatif (deux noms vers le même individu) : `etablie`, 0. `ce_renommage` :
  l'échange des identifiants d'occurrence n1 et n2 fait passer le statut de `etablie_sous_hypotheses` à `etablie` (ou
  l'inverse) ; l'existence d'une certification ne change pas (proposition 1).
- **F26-M (mesure).** Par famille : certifications à au moins deux noms ; dont incomplètes (deux calculs **indépendants**
  qui doivent s'accorder : le crochet `hook_f26.pl` sur le noyau, et la recherche exhaustive de O1) ; statuts que le critère A
  changerait (`etablie_sous_hypotheses` → `etablie`), simulés **dans O1 seulement** (le critère A n'est pas implémenté,
  décision F-26) ; incomplétudes dont la combinaison nulle repose sur une clôture postulée (elles relèvent aussi d'AFF-2).

### 2.5 Les contre-exemples ciblés attendus

Attendus **du contrat** (`NOYAU_0_4.md` § 6 et arbitrages), écrits avant toute exécution de la campagne ; ceux marqués
« vérifié » ont été recoupés le 17/12 sur l'oracle 0.4 (et, s'il est dit, sur le noyau) par l'architecte. Langues `en`/`en`
sauf mention. Graphe G_D : `[entite(e1, homme, p_1), nom(n1, e1, david, p_2)]` ; requête Q_D : `nom(x, ['DAVID'])`.
« clos att » abrège `att(designe(L, C, I))` et `att(exhaustif(designe(L, C)))`.

| id | famille | K (couche I) | graphe, requête | attendu (contrat) | tue |
|---|---|---|---|---|---|
| CA-01 | F1 | `att(designe(en,'DAVID',i_d))` | G_D, Q_D | `etablie_sous_hypotheses`, hypothèse `designation_supposee(n1,'DAVID',['DAVID'])` : la présence ne clôt rien (EX-2) ; **vérifié** | MN6, MC2 |
| CA-02 | F1/F7 | CA-01 + `att(exhaustif(designe(en,'DAVID')))` | G_D, Q_D | `etablie`, `postulats` = [] (témoin de CA-03 : même statut, aucun postulat) | MN7 (avec CA-03) |
| CA-03 | F7 | CA-01 + `post(p_clot_david, exhaustif(designe(en,'DAVID')))` | G_D, Q_D | `etablie`, `postulats` = [`p_clot_david`] (AFF-1) | MN7, MN8 |
| CA-04 | F7 | CA-01 + `prop(exhaustif(designe(en,'DAVID')))` | G_D, Q_D | `etablie_sous_hypotheses`, `designation_supposee` seule, **aucune** hypothèse sur l'exhaustif ; **vérifié** | MN6 |
| CA-05 | F7 | CA-01 + `cont(exhaustif(…))` | G_D, Q_D | comme CA-04 | MN6 |
| CA-06 | F7 | `att(designe(en,'DAVID',i_d))`, `prop(designe(en,'DAVID',i_e))`, `post(p, exhaustif(designe(en,'DAVID')))` | G_D, Q_D | `complet` : `etablie_sous_hypotheses`, hypothèse `connaissance(designe(en,'DAVID',i_e), …)` seule, `postulats` = [p] ; `attestees_seules` : `etablie_sous_hypotheses` avec `designation_supposee` (clôture retirée, INV-K4 étendu ; cf. t2_18, t2_19) ; **vérifié** | MN11 |
| CA-07 | F10 | CA-06 avec `att(exhaustif(…))` au lieu du postulat | G_D, Q_D | erreur `k_invalide(inv_x1(en,'DAVID',i_e))` (`complet`) ; **vérifié** (oracle : `KInvalide` INV-X1) | MN14 |
| CA-08 | F10 | `att(alias(i_a,i_b))`, `att(distincts(i_a,i_b,s))` | toute requête | erreur `k_invalide(inv_k5(i_a,i_b))` | MN13 |
| CH-01 | F5 | `PARIS` clos att sur i_ville **et** i_berger | e1 « paris », `nom(x,['PARIS'])` | `etablie` (R1 : chaque individu a une chaîne) ; **vérifié** | — |
| CH-02 | F5 | CH-01 sans clôture | idem | `etablie_sous_hypotheses` (`designation_supposee`) | MN6 |
| CH-03 | F5 | `att(designe(en,'PARIS',i_ville))`, `att(designe(en,'PARIS',i_berger))` sous les formes « Paris » et « Pâris » (même `cle_de_nom`) | e1 « Pâris », `nom(x,['PARIS'])` | comme CH-02 : la clé commune n'identifie pas les individus | MN6 |
| CI-01 | F6 | `att(designe(fr,'PIERRE',i_p))`, `att(exhaustif(designe(fr,'PIERRE')))`, `att(designe(en,'PETER',i_p))` | fr : e1 « pierre » ; en : `nom(x,['PETER'])` | `etablie` ; **vérifié** | MN16 |
| CI-02 | F6 | `att(designe(fr,'PARIS',i_ville))` **non clos** ; `PARIS` clos att en en sur i_berger | fr : e1 « paris » ; en : `nom(x,['PARIS'])` | `inconnue` : aucune chaîne, et « par la clé » est exclu parce que Dom(en, PARIS) est certainement exhaustif ; sans aucune clôture : `etablie_sous_hypotheses` par la clé ; l'égalité de clés entre langues n'est pas une identité ; **vérifié** | MN9 |
| CF-01 | F8 | `DAVID` clos att sur i_x, `GOLIATH` clos att sur i_y, `att(distincts(i_x,i_y,src))`, `prop(alias(i_x,i_y))` | e1 « david » et « goliath » ; `et([nom(x,['DAVID']), nom(x,['GOLIATH'])])` | `non_certifiee` (B5) ; sans l'alias : `non_certifiee` ; **vérifié** | MN1 |
| CF-02 | F8 | CF-01 avec `cont(alias(i_x,i_y))` | idem | `non_certifiee` | MN1 |
| CF-03 | F8 | témoin F2-L1 (§ 2.2) | idem | avec l'arête réfutée : `etablie` (limite B5) ; sans : `non_certifiee` ; **vérifié (noyau et oracle)** | MN1 (en sens inverse : un mutant « lecture exacte » le change) |
| CF-04 | F8 | B4 : `ABEL` et `CAIN` clos, `prop(alias)` entre eux, `att(distincts)` (cas existant `b4_double_alias`) | depuis ABEL vers `nom(x,['CAIN'])` | `non_certifiee` | MN5 |
| CF-05 | F8 | `DAVID` clos att sur i_d, `GOLIATH` clos att sur i_g, `att(distincts(i_d,i_g,bible))` ; variante + `prop(alias(i_d,i_g))` | e1 « david », e2 « goliath » ; `et([nom(x,['DAVID']), nom(y,['GOLIATH']), meme(x,y)])` | sans l'alias : `ecartee` (`documentaire(bible)`) ; avec : `non_certifiee` (D26 lit l'alias réfuté : perte d'appui négatif) ; **vérifié** | MN12 |
| CF-06 | F8 | idem | idem avec `distincts(x,y)` | sans l'alias : `etablie` ; avec : `inconnue` ; **vérifié** | MN12 |
| CF3-01 | F8 | cas AMNON (§ 2.3) | idem | `complet` : `non_certifiee` ; sans INC-6 : `etablie` ; INC-6^arête : `etablie` ; `attestees_seules` : `etablie` ; **vérifié (noyau et oracle)** | MN2, MN3 |
| CF3-02 | F8 | cas SAUL à alias réfuté (§ 2.3) | idem | `non_certifiee` ; INC-6^arête : `non_certifiee` ; INC-6^couple : `etablie` (non sûr) ; **vérifié (oracle)** | MN3b |
| CF3-03 | F3 | cas AMNON sans `distincts` | idem | `complet` : `non_certifiee` ; `attestees_seules` : `etablie` (contre-modèle de (b2), Q-A2) ; **vérifié** | — |
| CF3-04 | F5 | t2_28 (SAUL clos sur i_s, deux Saul distingués) | existant | `non_certifiee` sous toutes les variantes | MN2 |
| CP-01 | F7 | B1, cas « DAVID et ROI sur une même entité, clôture de ROI postulée » (`NOYAU_0_4.md`, § 6) | existant | `postulats` contient le postulat de ROI | MN8 |
| CP-02 | F7 | CF-05 sans l'alias, clôtures **postulées** au lieu d'attestées | idem | contrat : `ecartee`, `refutation(…, [documentaire(bible)])` identique au cas attesté ; **constaté** (`essai_refutation_postulat.pl`) ; AFF-3 non satisfaite : mesure, Q-A3 | — |
| CF26-01 | F9 | `ce_incompletude` (contrôle positif du 17/12) | existant | `etablie_sous_hypotheses` ; 1 incomplétude | MN15 |
| CF26-02 | F9 | contrôle négatif du 17/12 | existant | `etablie` ; 0 | — |
| CF26-03 | F9 | `ce_renommage` | existant | le statut change à l'échange n1/n2 ; l'existence ne change pas | MN15 |
| CF26-04 | F9 | CF26-01 sans aucune clôture | idem | `etablie_sous_hypotheses` ; 0 incomplétude (F26-P1) | — |
| CF26-05 | F9 | CF26-01, clôtures **postulées** | idem | comme CF26-01 ; la combinaison nulle cite les postulats (AFF-2) | MN7 |
| CF26-06 | F9 | CF26-01 sous la politique adverse « préfère n2 » | idem | même statut que `historique` (G1) | MN10 |

Ces 31 cas sont **obligatoires** ; le lot A1 complète chaque famille jusqu'à l'effectif du § 3.1, d'après le contrat seul.
Les cas « existant » sont repris par référence (`cas_0_4.pl`, `test_oracle_tranche2.py`, `test_preference_g1_spec.pl`,
`controle_positif_f26.pl`), jamais recopiés avec un attendu changé.

---

## 3. La composition du K synthétique

### 3.1 Les familles

| famille | contenu | variantes obligatoires | ciblés | générés (3 graines × n) |
|---|---|---|---|---|
| F1 individus simples | un nom, un individu | clôture absente / attestée / postulée / proposée / contestée ; LT = LQ et LT ≠ LQ | 8 | 3 × 1 000 |
| F2 alias certains | chaînes de longueur 1 à 3, noms multilingues (Jérôme / Hieronymus) | pas attestés, postulés ; clôtures variées | 6 | 3 × 1 000 |
| F3 alias incertains | alias proposés et contestés, sans conflit | « vrai » et « faux » dans les mondes admissibles (pour O2) | 8 | 3 × 1 000 |
| F4 distinctions certaines | `distincts` attestés, postulés (couche I) ; distinction documentaire, `meme` réfuté | aux alias certains près ; D26 | 8 | 3 × 1 000 |
| F5 homonymes | ≥ 2 individus d'une même clé ; formes à diacritiques de même `cle_de_nom` | clos / non clos ; deux entités distinguées | 6 | 3 × 1 000 |
| F6 désignations ambiguës | `designe` proposé ; homographes interlangues ; clé aussi lemme d'une ressource (couche C : `cle_ambigue_k`) | | 6 | 3 × 1 000 |
| F7 clôtures attestées et postulées | clôtures par attestation d'essai, par postulat, par les deux ; postulat **faux** dans un monde (un individu caché) | INV-K4 en `attestees_seules` | 8 | 3 × 1 000 |
| F8 conflits alias / distinction | direct isolé, direct non isolé, sur chemin (limite B5), contesté ; avec INC-5, INC-6, B4, D26 ; symétrique : `distincts` non certain contre alias certain | | 12 | 3 × 1 000 |
| F9 motif F-26 | ≥ 2 atomes `nom` couplés par INC-5 étendue ou INC-6, un candidat qui échappe au conflit (« par la clé », R2) | renommage des occurrences ; politiques | 8 | 3 × 1 000 |
| F10 K invalides | INV-K5, INV-X1, `fondement` absent ou multiple | ordre des deux préconditions | 6 | 3 × 300 |

Total : 76 cas ciblés ; environ 28 000 cas générés. **Seuil de lecture** : 0 violation sur n ≥ 1 000 cas d'une famille donne
une borne supérieure de 0,3 % à 95 % (règle de trois) **sur la distribution du générateur**, et rien sur une population
réelle. Chaque générateur publie sa couverture (nombre de cas où le mécanisme visé se produit : conflit, INC-6 qui mord,
combinaison nulle existante) ; une famille dont le mécanisme se produit dans moins de 5 % des cas tirés est rejetée et son
générateur revu, **avant** toute mesure (jamais d'après les sorties du noyau).

Bornes des cas générés (fragment d'O2) : au plus 6 identifiants d'individus, 3 entités, 4 clés, 2 langues, 3 atomes de requête.

### 3.2 La couche C

Une configuration `k_synthetique_a` (mode `complet` et `attestees_seules`) sur les ressources de l'extrait de CI
(`tests/donnees_ci`), avec : 30 individus ; 12 relations d'alias (8 attestées par `personne(fixture_campagne_a)`, 2 proposées,
2 contestées : attestation et rejet d'essai) ; 8 distinctions (6 attestées, 2 proposées) ; 4 groupes d'homonymes ; 2 clés qui
sont aussi des lemmes de l'extrait ; clôtures : 6 attestées (relation `exhaustivite_designation` + jugement d'essai),
6 postulées (postulat complet cité par le K nommé), 2 par les deux, 3 proposées, 2 non conformes à INV-X2 (liste ≠ Dom) ;
2 conflits F-2 déclarés (alias proposé contre distinction attestée) et 1 sur chemin. `historique(aucun, 'configuration
d essai de la campagne A')`.

Attendus de la couche C (à écrire par le lot A1 d'après le § 1.2, avant la construction) : les comptes exacts de
`compiler_designe`, `compiler_alias`, `compiler_distincts`, `compiler_relations_d_individus_non_attestees` (2 + 2 + 2 = 6 :
G-1), `compiler_exhaustifs_designation`, `compiler_exhaustivites_designation_non_conformes` (2) ; les fondements de chaque
clôture (AFF-4) ; `usage(tests)` (AFF-5) ; 0 conflit F-2 compilé (G-7) ; la **vue de la couche C égale la vue de la couche I
restreinte au sous-ensemble constructible** (mêmes `designe`, `alias`, `distincts`, `exhaustif(designe)` et mêmes classes de
fondement), contrôle croisé entre les deux couches.

### 3.3 Le versionnage

- Le jeu se nomme **KSA** ; version **KSA-1**. Un fait `version_jeu('KSA-1', '2026-12-17')` en tête de chaque fichier de cas.
- Toute modification d'un cas ou d'un attendu crée une version nouvelle (KSA-2…) ; l'ancienne reste, et ses mesures aussi.
- Un attendu ne change jamais d'après une sortie du noyau. Un désaccord noyau / attendu / oracle est **escaladé** ; s'il
  révèle une erreur de l'attendu, la correction se justifie par le texte du contrat, dans une version nouvelle, avec la
  trace de l'ancienne.
- Le manifeste de chaque mesure donne : la version KSA, le SHA-256 de chaque fichier de cas, du générateur, des oracles, de la
  configuration de la couche C ; le HEAD du dépôt ; les versions de SWI-Prolog et de Python ; les graines.

### 3.4 L'emplacement (règle « les données ne vont jamais dans une branche de code »)

| objet | emplacement | justification |
|---|---|---|
| Cas ciblés (couche I), avec leurs attendus ; configuration de la couche C et ses jugements d'essai | **dépôt** : `tests/plunit/donnees_campagne_a/` (cas, attendus, module de K de la campagne) et `oedipamaas/k/configs/synthetique_a.pl` | Ce sont des **spécifications de tests** écrites à la main, sans aucune ressource externe ni sortie de mesure, petites (< 200 Ko) : même statut que `cas_0_4.pl`, `t_cas_en_plus.pl`, `tests/plunit/donnees_k/` et `configs/verticale_04_*.pl`, déjà dans le dépôt. La CI doit pouvoir les exécuter sans `/home/user/donnees`. |
| Générateurs, harnais, oracles, mutateurs | **dépôt** (code) | du code |
| Cas générés (réalisations des graines) | **non conservés** dans le dépôt ; régénérés ; copie figée sous `/home/user/donnees/campagne_a/KSA-1/generes/` pour la mesure | reproductibles ; volumineux |
| K construit de la couche C (`k.pl`, manifeste) | `/home/user/donnees/k/k_synthetique_a/` | sortie de construction |
| Mutants du noyau, du constructeur, de l'oracle | `/home/user/donnees/campagne_a/KSA-1/mutants/<id>/` (copie modifiée, diff, SHA-256) | jamais dans le dépôt ; le noyau du dépôt n'est jamais modifié |
| Sorties brutes, mesures, rapports | `/home/user/donnees/mesures/campagne_a_<date>/`, archivés sur la branche orpheline `donnees/banc-graphes` | données |
| Tout ce qui vient de la campagne B (clés réelles, sources) | données seulement | données réelles |

Le choix « cas ciblés dans le dépôt » suit un précédent établi ; l'orchestrateur le confirme (Q-A6).

---

## 4. Le contrat de l'oracle indépendant

**Langage : Python**, justifié par l'indépendance (`docs/ARCHITECTURE_LANGAGES.md`, § 5 : l'oracle doit être écrit dans un
autre langage, par un autre agent, d'après le contrat). Deux oracles, écrits par deux agents différents, qui ne lisent pas le
code l'un de l'autre.

### 4.1 O1 : l'oracle du contrat (extension de `tests/oracle/oracle_noyau_04.py`, tranche 2)

- **Lit** : `NOYAU_0_4.md` (§ 1, 2, 3, 4, 6, 7 et les arbitrages de la tranche 2), `POLITIQUE_PREFERENCE.md` (§ 6.1, 6.1 bis),
  la présente spécification, les **signatures** de l'interface (`satisfaire/5`, `solutions_classees/5`, format `preuve/6`,
  `resultat/3`, `codes_vers_json/5` et les champs JSON du § 7). **Ne lit pas** `satisfaction.pl`,
  `satisfaction_reference.pl`, `verificateur.pl`, `sortie_noyau.pl`, `compiler.pl` au-delà de leurs en-têtes d'interface.
- **Calcule**, pour chaque cas : statut ; ensemble des σ certifiables et leurs classes ; hypothèses de chaque certification ;
  postulats employés par chaque preuve (AFF-1 : faits des chemins, exhaustivités, et faits des contraintes `documentaire`) ;
  existence d'une combinaison nulle (recherche exhaustive) ; statut sous le critère A simulé (option `choix="deux_phases"`) ;
  statut sous `inc = (1, …, 5)` et sous INC-6^arête (interrupteur de diagnostic, comme `B5`) ; résultats sous K⁻ ; réfutations
  et leurs fondements.
- **Ajouts exigés** : l'interrupteur INC-6^arête (§ 2.3) ; la recherche exhaustive ; le critère A simulé ; le calcul des
  postulats ; le calcul de K⁻ ; l'export JSON d'une ligne par cas. **Interdit** : toute dépendance au code Prolog autre que
  `swipl` comme lecteur de termes ; tout repli silencieux (un cas hors du contrat lève une erreur nommée).
- **Différentiel** : noyau optimisé, moteur de référence et O1 doivent s'accorder sur statut, σ certifiables, classes,
  hypothèses et postulats : **0 divergence** exigée ; chaque désaccord est escaladé avec son cas minimal.

### 4.2 O2 : l'oracle sémantique (nouveau, `tests/oracle/oracle_monde_t2.py`)

- **Lit** : le § 2.0 de cette spécification et le format d'export des cas. **Ne lit ni n'importe** O1, ni le noyau.
- **Calcule**, par recherche finie sur Adm_Π(V, G) (bornes du § 3.1) : pour chaque instance q[σ] que le noyau certifie ou
  réfute, S-vraie, S-fausse, vide, sous Π_tous et sous Π_∅ et sous Π = `qualification.postulats` ; pour chaque perte F-3, si
  l'identité qui bloque est fausse dans tout monde admissible.
- **Rend** `hors_fragment` (compté, jamais ignoré) pour un cas hors du fragment (énonciateur cité, nom contesté, atome
  `type`, au-delà des bornes).
- **Vérifie** S-1, S-2, AFF-2, F3-P2, et mesure S-3, S-4, AFF-3.

### 4.3 L'entrée commune

Un script Prolog d'export (lot A2) écrit chaque cas en JSON : faits marqués de K avec fondement et provenance, vue par mode,
`cle_de_nom` de chaque forme de nom du graphe et de la requête (calculée par le K, interface), graphe, requête, LT, LQ, mode,
politique. Les deux oracles et le harnais du noyau lisent **le même fichier** ; son SHA-256 entre au manifeste.

---

## 5. Les mutations et le score attendu

Aucun mutant n'est écrit dans le dépôt. Les mutants du noyau, du constructeur et de l'oracle sont des **copies** modifiées sous
`/home/user/donnees/campagne_a/KSA-1/mutants/`, chargées par le harnais à la place de l'original (chemin de recherche), ou des
remplacements de clauses **en mémoire dans le test seulement** (comme `cl_sans_g1/1`, T3b).

### 5.1 Mutations de K (effet spécifié ; ce sont des tests métamorphiques)

| id | mutation | effet exigé |
|---|---|---|
| MK1 | promouvoir en `att` un alias proposé qui est un conflit F-2 | `k_invalide(inv_k5(…))` |
| MK2 | une clôture attestée devient proposée | jamais plus fort ; les `etablie` par nom deviennent `etablie_sous_hypotheses` (`designation_supposee`) |
| MK3 | une clôture attestée devient postulée | statuts et classes identiques ; le postulat apparaît dans `qualification.postulats` |
| MK4 | retirer une clôture | aucune `etablie` par cette clé (EX-2) ; aucune incomplétude de la famille F9 qui en dépend (F26-P1) |
| MK5 | ajouter un `designe` proposé à une clé à clôture attestée | `k_invalide(inv_x1(…))` ; à clôture postulée : K valide, hypothèse de connaissance |
| MK6 | ajouter un alias proposé en conflit direct isolé | F2-P1 (i) à (iv) |
| MK7 | ajouter une arête réfutée sur un chemin | écarts comptés comme limite B5 (F2-P2) ; jamais une violation de S-1 |
| MK8 | permuter l'ordre des faits de K | aucun changement |
| MK9 | renommer les identifiants d'individus | statuts identiques hors cas incomplets (F-26) ; existence des certifications identique partout |
| MK10 | échanger les identifiants d'occurrences de noms | existence identique ; statut identique hors cas incomplets |
| MK11 | passer de `complet` à `attestees_seules` | (b2) **non affirmée** en tranche 2 (Q-A2) ; (iv) : aucune hypothèse de connaissance ; INV-K4 étendu |

Score attendu : **100 %** des mutations de K conformes à leur effet exigé.

### 5.2 Mutants du noyau (la batterie doit les tuer)

| id | mutant | tué par (au moins un cas ciblé) |
|---|---|---|
| MN1 | INC-5 sans B5 (`lies_inc5` = alias quelconques) | CF-01, CF-02 |
| MN2 | INC-6 retirée | CF3-01, CF3-04 |
| MN3 | INC-6 remplacée par INC-6^arête | CF3-01 |
| MN3b | INC-6 remplacée par INC-6^couple | CF3-02 |
| MN4 | INC-5 étendue retirée (sur les hypothèses seulement) | t2_20, cas F9 |
| MN5 | B4 retiré (promotion d'un alias supposé non contrôlée) | CF-04 |
| MN6 | une clôture non certaine comptée comme certaine | CA-01, CA-04, CA-05, CH-02, CH-03 |
| MN7 | un postulat compté comme non certain (lecture P-1 (b)) | CA-03, CF26-05 |
| MN8 | B1 retiré (postulats des contraintes non listés) | CA-03, CP-01 |
| MN9 | « par la clé » sans le test d'exhaustivité de LQ | CI-02 |
| MN10 | G1 retirée (politique consultée sur un atome `nom`), sous politique adverse | CF26-06 |
| MN11 | une chaîne de désignation dont un `designe` non certain ne porte pas d'hypothèse de connaissance | CA-06 |
| MN12 | distinction documentaire aux alias quelconques au lieu des alias certains | CF-05, CF-06 |
| MN13 | contrôle INV-K5 retiré | CA-08 |
| MN14 | contrôle INV-X1 retiré | CA-07 |
| MN15 | parcours remplacé par le critère A | CF26-01, CF26-03 |
| MN16 | `designation_supposee` omise sous clôture absente | CA-01, CH-02 |

### 5.3 Mutants du constructeur (couche C)

| id | mutant | tué par |
|---|---|---|
| MC1 | une clôture postulée compilée avec `attestee/1` | AFF-4 |
| MC2 | une clôture compilée pour toute clé portée par des individus (présence ⇒ exhaustivité) | EX-1, comptes de la couche C |
| MC3 | INV-X2 ignoré pour les désignations | les 2 clôtures non conformes |
| MC4 | un alias proposé compilé comme attesté | comptes de la couche C, contrôle croisé I/C |
| MC5 | jugement d'essai sans `usage(tests)` | AFF-5 |

### 5.4 Mutants de l'oracle (sensibilité du différentiel)

| id | mutant d'O1 | tué par |
|---|---|---|
| MO1 | B5 désactivé | différentiel sur F8 |
| MO2 | INC-6 aux alias certains seulement | différentiel sur F3, F8 |
| MO3 | clôture proposée comptée comme certaine | différentiel sur F1, F7 |
| MO4 | postulats des contraintes omis | différentiel AFF-1 |
| MO5 | recherche exhaustive qui s'arrête à la première combinaison | contrôle F26-P4 |

**Score attendu** : 100 % des mutants **non équivalents** tués, chacun par au moins un **cas ciblé** (les cas générés ne
suffisent pas) ; un mutant déclaré équivalent l'est par une démonstration écrite, revue. Un mutant survivant est un trou de
la batterie : on écrit un cas ciblé d'après la spécification, jamais d'après la sortie.

---

## 6. Critères d'acceptation et invariants

**Acceptation de la campagne A (tous exigés) :**
1. Les 76 cas ciblés sont écrits et figés (commit de l'orchestrateur) **avant** la première exécution ; leurs attendus suivent
   le § 2.5 et le contrat.
2. Différentiel noyau / référence / O1 : 0 divergence sur tous les cas (ciblés et générés) des couches I.
3. Vérificateur : toutes les preuves rendues sont acceptées ; toute preuve mutée des cas ciblés est rejetée avec la raison
   attendue.
4. PRE, EX-1, EX-2, EX-4, AFF-1, AFF-2, AFF-4, AFF-5, S-1, S-2, F2-P1, F3-P1, F26-P1, F26-P2, F26-P3, F26-P4 : 0 violation.
   Une violation de S-1, S-2, EX-2, AFF-1, AFF-2 ou F2-P1 est une escalade de sûreté.
5. Mutations : 100 % (§ 5).
6. Couche C : comptes et fondements égaux aux attendus du § 3.2 ; contrôle croisé I/C sans écart sur le sous-ensemble
   constructible.
7. Mesures publiées (F2-M, F3-M, F26-M, S-3, S-4, AFF-3, G-6) avec leurs manifestes, y compris les mesures défavorables ;
   aucun taux présenté comme une fréquence réelle (EX-5).

**Invariants de la campagne :**
- **Affichage systématique des postulats** : AFF-1 (égalité), AFF-2 (suffisance) ; AFF-3 et G-6 mesurés jusqu'aux décisions.
- **Aucune clôture postulée présentée comme attestée** : AFF-4 (constructeur), AFF-1/AFF-2 (sortie), AFF-5 (usage et
  rapports), MC1, MN7, MN8.
- **Aucune exhaustivité réelle inférée** : EX-1 à EX-5, MC2, MN6, MN16.
- **Ne bloque pas les tests du noyau** : les tests de la campagne sont dans des fichiers et des marques à part
  (`test_campagne_a_*.pl`, `pytest -m campagne_a`) ; la CI en exécute un sous-ensemble court (cas ciblés + 100 générés par
  famille) ; aucune dépendance à `/home/user/donnees`, à la campagne B ni à une attestation humaine ; aucun test existant
  n'est modifié, désactivé ou relâché ; une propriété suspendue par une question (AFF-3, G-6, (b2) en tranche 2) n'est **pas**
  écrite comme un test qui échoue : elle est mesurée.
- Aucune modification du noyau, du vérificateur, de l'oracle de référence ou des références n'est faite d'après les sorties.

---

## 7. Les lots délégables

| lot | agent | contenu | sortie | critères | dépend de |
|---|---|---|---|---|---|
| **A1** cas ciblés et attendus | `test-engineer` | les 76 cas du § 2.5 et § 3.1 en couche I (`tests/plunit/donnees_campagne_a/ksa_cas.pl`, format `cas04/11` étendu des marques à provenance) ; les attendus de la couche C (§ 3.2) ; métadonnées `conflit_declare/3` | fichiers de cas, figés avant toute exécution | chaque attendu cite sa règle du contrat ; aucune exécution du noyau pour les écrire ; revue ciblée de l'orchestrateur des attendus F8 et F9 | Q-A2, Q-A3 (seulement pour la forme des mesures, pas des attendus) |
| **A2** module de K, générateurs, export | `prolog-engineer` | module de K de la couche I (marques à provenance, `cle_noyau:cle_de_nom/2`, visibilité par mode) **dans un nouveau fichier** (le harnais existant n'est pas modifié) ; générateurs des familles F1 à F10 (graines fixes, couverture publiée) ; script d'export JSON (§ 4.3) ; harnais d'exécution (noyau, référence, vérificateur, `codes_vers_json/5`) | code dans le dépôt ; aucune donnée générée dans le dépôt | couverture ≥ 5 % du mécanisme visé par famille ; export relu par aller-retour ; aucune modification de `socle/` ni de `k/` hors de la nouvelle configuration | A1 (format) |
| **A3** oracle O1 | `python-engineer` (instance 1) | extensions du § 4.1 | `tests/oracle/oracle_noyau_04.py` (ajouts) + tests pytest | n'a pas lu le code du noyau ; 0 régression des tests d'oracle existants ; MO1 à MO5 tués ; revue ciblée de l'orchestrateur | spécification seulement |
| **A4** oracle O2 | `python-engineer` (instance 2, sans accès au code d'A3) | § 4.2 | `tests/oracle/oracle_monde_t2.py` + tests | n'importe ni O1 ni le noyau ; tests unitaires sur des mondes écrits à la main ; `hors_fragment` compté ; revue ciblée de l'orchestrateur | § 2.0 |
| **A5** mutations | `test-engineer` (autre instance qu'A1) | mutants MN, MC, MO comme copies sous `/home/user/donnees/campagne_a/KSA-1/mutants/` ; mutations MK ; tableau des scores | scripts dans le dépôt, mutants hors dépôt | score du § 5 ; démonstration écrite de tout mutant équivalent | A1, A2, A3 |
| **A6** couche C | `prolog-engineer` | `oedipamaas/k/configs/synthetique_a.pl` et ses jugements d'essai ; tests de construction (comptes, fondements, INV-X2, `usage(tests)`, contrôle croisé I/C) | configuration + tests | attendus d'A1 ; aucun changement de `compiler.pl` (G-1 attend Q-A1) | A1 |
| **A7** mesures | `test-engineer` (exécution) ; `data-operator` (manifestes, empreintes, archivage) | F2-M, F3-M, F26-M (crochet `hook_f26.pl` et O1, qui doivent s'accorder), S-3, S-4, AFF-3, G-6 ; rapport dans `/home/user/donnees/mesures/campagne_a_<date>/` | rapport, manifestes, sorties brutes | § 6, point 7 ; Wilson par famille ; toute mesure défavorable gardée | A2 à A6 |

Le parallélisme possible : A3 et A4 en même temps qu'A1 (ils ne dépendent que de la spécification) ; A2 après le format d'A1 ;
A5 et A6 ensuite ; A7 en dernier. Chaque lot a son dossier de brouillon propre.

---

## 8. Questions

### Pour l'orchestrateur (décisions de rédaction, de conformité ou de sûreté)

- **Q-A1 (G-1 : contradiction entre `NOYAU_0_4.md` § 1.4 / `SPECIFICATION_K.md` § 7.2 et `compiler.pl`).** `complet` doit
  rendre visibles toutes les relations non rejetées ; le constructeur n'émet que les alias et distinctions attestés.
  - (a) Aligner le constructeur : émettre en `complet` les alias, distinctions et désignations non attestés avec leur
    fondement `hypothese(…)`, invisibles en `attestees_seules`. Conforme au texte et à la prémisse de F-2 (a). Conséquence : les
    K compilés peuvent contenir des conflits F-2 et des alias incertains qui, par INC-6, D26 et la distinction supposée,
    **retirent** des preuves (CF3-01, CF-05, CF-06), et peuvent produire la limite B5 (F2-L1). Modification critique du
    constructeur : revue ciblée de l'orchestrateur, tests de la campagne.
  - (b) Garder le constructeur et amender les deux textes (« les relations d'individus non attestées ne sont jamais
    compilées ») : F-2 (a) n'a alors d'objet que pour un K fourni directement à l'interface ; la mesure F-2 sur un K compilé
    est vide par construction.
  - (c) Ne rien décider avant la campagne B : la campagne A se fait sur la couche I (c'est l'état de cette spécification).
  Recommandation : (c) maintenant, (a) ou (b) avant la construction du K de la campagne B ; la propriétaire est informée, car
  F-2 (a) suppose que le conflit puisse être dans K.
- **Q-A2 (escalade : (b2) réfutée en tranche 2).** Contre-modèle F3-X / CF3-03 (noyau et oracle d'accord).
  - (a) Déclarer la différence légitime, comme le cas 119 : restreindre (b2) aux K sans alias non certain (ou à la tranche 1),
    et l'écrire au contrat ; les tests de tranche 2 cessent de citer (b2) pour ces K.
  - (b) Faire voir à `attestees_seules`, pour INC-6 seulement, les alias non certains (des faits de prudence, sans appui) :
    nouvelle primitive d'interface, modification du noyau, de la référence, de l'oracle et du vérificateur.
  - (c) Faire lire à INC-6 les seuls alias certains : retire la prudence sur les identités possibles (CF3-03 devient
    `etablie` en `complet`) ; affaiblissement à instruire comme changement de sûreté.
  Recommandation : (a), qui ne change aucune conclusion ; (b) et (c) changent le noyau.
- **Q-A3 (G-5 : réfutations fondées sur des clôtures postulées).** (a) Étendre B1 aux réfutations : la sortie `ecartes` liste,
  par réfutation, les postulats des faits de la contrainte `documentaire` (même calcul que `faits_de_contrainte/4`) ; (b) faire
  porter à la réfutation elle-même (`documentaire(Source, Postulats)`) : change le terme `refutation/3`, le vérificateur et
  l'oracle ; (c) ne rien changer et déclarer la limite. Recommandation : (a), changement de la sortie seulement.
- **Q-A4 (G-6 : exploitabilité et réserve de F-1).** (a) `exploitable: false`, raison « clôture postulée », dès que
  `qualification.postulats` contient un postulat de clôture (`exhaustif(designe(…))`) ; (b) idem pour tout postulat (change
  aussi les codes qui emploient des postulats de signification comme « tenir ⇒ avec ») ; (c) interdire les clôtures postulées
  dans tout K d'usage `normal` (contrôle du constructeur et du chargeur) ; (d) ne rien changer, en s'appuyant sur l'absence
  de clôture dans les K livrés. Recommandation : (a) ou (c). Si l'option retenue change `docs/USAGES_SORTIE.md`, la porter à
  la propriétaire.
- **Q-A5 (définition de F-3 (b)).** Adopter INC-6^arête comme définition de diagnostic de « B5 appliquée à INC-6 », et
  écrire au registre que INC-6^couple n'est pas sûre (CF3-02).
- **Q-A6 (emplacement).** Confirmer : cas ciblés et configuration de la couche C dans le dépôt (précédent `cas_0_4.pl`,
  `configs/verticale_04_*.pl`) ; tout le reste sous `/home/user/donnees/`.

### Pour la propriétaire

- **Q-P1 (portée des mesures synthétiques).** Les taux de F-2, F-3 et F-26 sur un K synthétique dépendent de sa conception.
  - (a) La campagne A qualifie la logique et décrit les mécanismes ; les décisions de revenir sur INC-6 (F-3) ou
    d'implémenter le critère A (F-26) attendent les fréquences sur le K de la campagne B. **Recommandée.**
  - (b) Pondérer les familles synthétiques par des fréquences estimées sur les bancs de développement (demande les données
    de la campagne B).
  - (c) Fixer dès maintenant un seuil de « perte significative » sur le jeu synthétique (arbitraire).
- **Q-P2 (information, aucune décision demandée maintenant).** La limite déclarée de B5 (F-0) va jusqu'à `etablie` sans
  hypothèse : un alias proposé que K réfute de façon certaine, placé sur un chemin, rend inconditionnelle une conclusion que
  son absence rendait non certifiable (F2-L1). F-2 (b) (invariant de construction : refuser, dans K, un alias non certain dont
  les extrémités sont certainement distinctes) supprimerait les conflits d'arête, donc ce témoin, mais pas toute la limite de
  chemin. La décision F-2 (mesurer d'abord la fréquence) reste la règle ; la mesure réelle viendra de la campagne B.

---

## 9. Fichiers

- Cette spécification : `/home/user/donnees/etudes/campagne_a_1712/SPEC_CAMPAGNE_A.md`.
- Essais de l'architecte (contre-exemples vérifiés) : `/home/user/donnees/etudes/campagne_a_1712/essais/`
  (`essai_refutation_postulat.pl`, `essai_inc6_modes.pl`, `essai_oracle_inc6.py`, `essai_inc6_variantes.py`,
  `essai_b5_limite.py`, `essai_b5_limite_noyau.pl`, `essai_cf05_cf06.py`, `essai_attendus_table.py`, `sorties.txt`,
  `SHA256SUMS`).
- Sources citées : `oedipamaas/socle/satisfaction.pl`, `oedipamaas/socle/sortie_noyau.pl`, `oedipamaas/k/compiler.pl`,
  `oedipamaas/k/qualifier.pl`, `oedipamaas/k/format_k.pl`, `oedipamaas/k/commun_k.pl`, `tests/plunit/donnees_noyau04/`,
  `tests/oracle/oracle_noyau_04.py`, `docs/NOYAU_0_4.md`, `docs/SPECIFICATION_K.md`, `docs/POLITIQUE_PREFERENCE.md`,
  `/home/user/donnees/mesures/f26_f2_1712/outils/`.
