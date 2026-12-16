# Diagnostic co-022#0 : le participe composé « having danced » lu comme un événement représenté

Rôle : ingénieur Prolog (agent `prolog-engineer`). Diagnostic et proposition seulement : aucun fichier du dépôt, des bancs, des références ni de l'oracle n'a
été modifié ; rien n'est commité. Branche d'intégration `claude/noyau-0-4`, worktree `/home/user/oedipamaas-n04-wt` (23a74ea ; HEAD actuel 00d5d9b, qui ne touche
que `oedipamaas/k/configs/iconclass_04.pl`). K employés : historique (c2) et vertical complet (c4) ; le K Iconclass n'a pas été chargé (ses résultats c5 sont relus
dans `mesure_noyau04_3eccd53/`). Tout swipl : `ulimit -v 4000000`, `LANG=C.UTF-8 LC_ALL=C.UTF-8`. Brouillon :
`/tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/prolog-engineer_co022/`. Traces et scripts : `traces/` (voir § 6).

## 0. Synthèse

1. **Cause.** Le lecteur n'a aucune notion d'antériorité pour le genre `description`, genre avec lequel le banc et le compilateur de définitions le font tourner.
   `evenement(v_2_4, dance)` sort avec les quatre qualificatifs par défaut (`pos`, `affirme`, `represente`, `auteur`) ; le noyau le prend donc pour un événement
   figuré. Une notion existe, mais ailleurs : `mondes.pl:90` (`passee/2`, qui reconnaît « having danced » : auxiliaire `have`) la traduit en `portee(_, histoire)`,
   et `ancrer/6` ne l'appelle pas pour `description` (`interpretation.pl:822-824`, décision de la refonte). F1/S2 n'est pas en cause : il a seulement fait compiler
   « Salome dancing before Herod » en `evenement(dance)` (avant, `type(dancing)`), ce qui a rendu visible un défaut du lecteur déjà présent.
2. **Étendue.** Sur les 1494 textes de développement, la règle proposée marque 19 textes anglais (2,6 %) et 28 français (3,7 %). Elle ne change que **trois
   paires conclues**, toutes vers `inconnue` (le statut que le cas attend) : co-022#0 (en), sa-015#2 (en), mn-012#3 (fr, K historique et Iconclass). Aucune autre paire
   conclue ne repose sur un événement issu de ces constructions. Rejouée avec un prototype sur les 1494 paires : 0 écart de contrôle, 0 autre changement (c4, c2).
3. **Règle proposée** (§ 4) : un événement dont le verbe porte une marque d'antériorité active n'est pas *présent* (il ne peut fonder une condition d'événement) ; il
   n'est jamais nié. Choix scientifiques à faire par la propriétaire : portée de la règle (marqueurs explicites ou parfait présent aussi), encodage (valeur de
   `modalite` ou `ancrage/2`), sort du passif parfait et de « être + participe », état résultant.
4. **Contradiction à arbitrer** : la référence de développement dit `ecartee` pour co-022#0 (et sa-015#2) ; le cas dit `inconnue`, ce que la règle donne ; la décision D3
   du 29/11 (« ne pas établir n'est pas réfuter ») va avec le cas, la décision 26 de DECISIONS_PHASE1 (« les ancrages s'excluent », recommandation) avec la référence.

## 1. Où est produit l'événement `dance`, et pourquoi il n'est pas marqué (question 1)

Lecture par UDPipe (analyse relue dans `traces/lecture_co022_sa015_genre_description.txt`) :

```
Salome   PROPN  nsubj  -> danced        ,
having   AUX    aux    -> danced   [VerbForm=Ger]
danced   VERB   root              [Tense=Past, VerbForm=Part]
before Herod    obl    -> danced
receives VERB   conj   -> danced   (l'analyseur fait de « receives » un conjoint de « danced »)
```

- **Production de l'assertion.** `interpretation.pl:305-307` : `fait(Ts,_,evenement(V,P,passage_de(T))) :- evenement_jeton(Ts,T), …`. `evenement_jeton/2`
  (`interpretation.pl:386-392`) accepte tout jeton `VERB` qui n'est ni modal, ni `amod`, ni `acl` sans complément, ni participe épithète, ni `attribut/3`
  (`interpretation.pl:376-382` : un participe avec auxiliaire, un sujet, et sans `obj` ni `obl`). « danced » a un `obl` (« before Herod ») : ce n'est pas un attribut,
  c'est un événement `v_2_4`. Rôles : `agent(e_2_1 = Salome)`, `lieu(e_2_6 = Herod)` (`role_de/5`, `role_syntaxique/6`, `interpretation.pl:395-410`). Le temps du verbe n'est
  lu nulle part dans cette chaîne.
- **Les qualificatifs.** `qualifier/4` (`interpretation.pl:444-449`) : `polarite` par `nie/4` (rien : `pos`) ; `modalite` par `modalise/5` → `modalite_jeton/3`
  (`interpretation.pl:545-570`), qui ne connaît que le non-affirmé d'un verbe nié, les adverbes et verbes modaux (`modal_adv/2`, `modal_verbe/2`, `interpretation.pl:62-72`) :
  aucune clause sur `Tense`, `VerbForm=Part`, un auxiliaire `have`/`avoir` ou `after`/`après` ; `portee` par `porte/5` → `portee_jeton/3` (support, technique, matériau,
  `after`/`après` **préposition devant un nom** : « after Rembrandt » → `autre_oeuvre`, `interpretation.pl:76`) : rien pour une subordonnée ; `enonciateur` : `auteur`.
  Résultat observé : `polarite(v_2_4,pos) modalite(v_2_4,affirme) portee(v_2_4,represente) enonciateur(v_2_4,auteur)`.
- **Le noyau consomme ces qualificatifs.** Une assertion n'est un appui que si `polarite pos`, `modalite affirme`, `portee represente`, `enonciateur auteur`
  (`satisfaction.pl:185-187` `qualifie/5`, `assertions.pl:65-70`, `verificateur.pl:536`). Un événement dont `modalite` ou `portee` n'est pas celle-là est « non admissible » :
  la condition `evenement(v(v_1_2),dance)` resterait manquante, donc `inconnue`. Le mécanisme de sortie existe ; le lecteur ne l'active pas pour l'antériorité.
- **Le genre `description`.** `outils/bancs/mesurer_moteur.pl:132` et `requetes_iconclass.pl:186` lisent avec `description`. `ancrer/6` (`interpretation.pl:822-824`) :
  `ancrage_requis(Genre) :- getenv('OEDIPAMAAS_REFONTE','1'), \+ memberchk(Genre,[description])` ; la première clause rend les faits tels quels si l'ancrage n'est pas requis.
  C'est voulu (`docs/REFONTE.md:25` : une description visuelle est « ancrée par construction » ; `docs/FONDEMENTS.md:193`) : le temps du verbe « n'autorise rien » mais « peut
  bloquer la continuité » (`FONDEMENTS.md:190-198`).
- **F1/S2 n'est pas la cause.** Avant F1, « dancing » était étiqueté NOM et la définition devenait `type(dancing)`, que rien ne satisfait. `analyse_corrigee.pl` (F1) le
  réécrit en VERBE (`acl`) : la requête devient `evenement(dance), role(agent,Salome), role(lieu,Herod)`, que l'événement `v_2_4` satisfait aussitôt (hypothèses
  `identite` : Salome ≠ Hérode, `inventaire_non_exhaustif` : `sens_inventorie(v_2_4,dance)`, comme dans la mesure). Le défaut est dans le lecteur, pas dans F1.
- **Côté définition,** `requetes_iconclass.pl:220` (`condition(…, evenement(v(V),P))`) copie tous les événements du graphe sans regarder les qualificatifs : la définition ne
  porte pas d'ancrage (ni « en cours » pour « dancing », ni « antérieur » pour « having slain »).

## 2. Le lecteur a-t-il une notion d'événement antérieur, non représenté, modalisé ? (question 2)

| Mécanisme | Où | Ce qu'il fait | Pourquoi il ne joue pas ici |
|---|---|---|---|
| `passee/2` | `mondes.pl:90-96` | proposition finie au passé/imparfait, ou auxiliaire `have`/`avoir` (non `aux:pass`) ou `aux:tense` → monde `histoire` → `portee(_, histoire)` (`monde_proposition`, `mondes.pl:149`) | seulement via `ancrer/6` si `OEDIPAMAAS_REFONTE=1` et genre ≠ `description` (`interpretation.pl:822-827`). Vérifié : `OEDIPAMAAS_REFONTE=1`, genre `cartel` : `portee(v_2_4,histoire)` pour « having danced » (`traces/lecture_co022_sa015_genre_cartel_refonte1.txt`) |
| `modalite ancien` | `interpretation.pl:67-68` | adverbes `formerly`, `previously`, `autrefois`, `jadis`, `anciennement` sur l'événement (ou le nom) → non admissible | ne se déclenche que sur ces adverbes lexicaux, pas sur la morphologie verbale ni sur `after` |
| `autre_oeuvre_case` | `interpretation.pl:76` | `after`/`après` **préposition** d'un nom : « after Rembrandt » → `autre_oeuvre` | « After Nicodemus has drawn… » : `after` est un `mark` d'`advcl`, pas un `case` |
| rôle de participe passé | `interpretation.pl:402` | `Tense=Past` d'un `acl` → rôle `patient` | pas une modalité |
| `ancrage/2` (`en_cours`, `projete`, `accompli`, `hors_du_temps`) | `LANGAGE_REFERENCE.md` § 3.13 D3, `NOTATION_REFERENCE.md:102` | décision de la propriétaire du 29/11 ; extension requise par co-022 (`extensions_requises: ancrage_temporel`) ; `AUDIT_EXPRESSIVITE.md` § 3.1 (4) : « ce qui manque : un événement en cours, antérieur ou imminent » ; « aucune valeur de portée ne convient » | **n'existe pas dans le lecteur ni dans le noyau 0.4** (aucune occurrence dans `oedipamaas/socle/` hors `mondes.pl`) |

**Constat annexe (défaut, hors périmètre).** `mondes.pl:261-263` : `requalifier(…, portee(A,represente), portee(A,P)) :- !, ( memberchk(V-MV, VMs), V == A -> … )`. `V` est libre :
`memberchk` l'unifie avec la **première** paire de `VMs`, et `V == A` n'est alors vrai que pour le premier événement du texte. Trace `traces/mondes_requalifier_bogue_sa015_2.txt` :
`monde_evenement` donne `oeuvre` pour `v_2_4` (« drawn », `draw` est dans la liste `creation/1` : lecture « dessiner », fausse ici), mais `mondes:mondes/5` laisse `portee(v_2_4,represente)`.
co-022#0 n'est requalifié que parce que `dance` est le premier événement. La correction serait `memberchk(A-MV, VMs)` ; elle changerait aussi les autres textes lus en cartel/notice/savant avec REFONTE.
À signaler à l'orchestrateur ; non traité ici.

### Inventaire des constructions (marque d'antériorité sur le verbe-événement)

Lecture actuelle (genre `description`, vérifiée sur des phrases de contrôle : `traces/lecture_constructions_synthetiques.txt`) : tous les événements ci-dessous sortent `pos / affirme / represente / auteur`.

| Langue | Construction | Marque UD | Notes |
|---|---|---|---|
| en | `having` + VBN (co-022#0) | aux `have`, `VerbForm=Ger` ; participe `Part`/`Past` | sans complément ni `obl`, « having danced » devient `propriete(dance)` (attribut), pas un événement |
| en | `has`/`have`/`had` + VBN | aux `have` fini ; participe `Part` | `has been V-ed` (aux `have` + `been` `aux:pass`) : perfect passif, voir § 4 |
| en | `after` + clause finie, + V-ing, + `having` | `mark` `after` sur `advcl` | sa-015#2 (« After Nicodemus has drawn »), co-009#3 (« after refusing ») ; « after » devant un nom : autre construction (`autre_oeuvre`) |
| en | infinitif/modal parfait (« may have ended », « is known to have worked ») | aux `have` + `Part` | déjà sous `possible` ou sous un verbe de dire ; compté, non décisif |
| fr | `ayant` + participe | aux `avoir`, `VerbForm=Part`, `Tense=Pres` | co-022 (base, #3, #5) |
| fr | `après avoir` + participe | `mark` `après` ; aux `avoir` `VerbForm=Inf` (`aux:tense`) | co-022#1 |
| fr | `après que` + clause | `mark` `après` + `que` (fixed) | non rencontré dans les bancs |
| fr | passé composé avec `avoir` | aux `avoir` fini, `Tense=Pres` | a/ont + PP ; « a été + PP » : perfect passif |
| fr | plus-que-parfait, passé antérieur | aux `avoir` fini, `Tense=Imp`/`Past` | co-022#4, mn-012#3 (« avait remis ») |
| fr | passé composé avec `être` | aux `être` `Tense=Pres` + PP | **ambigu** : « est assis », « est couché », « est attaché » (état), « est figuré » (passif) ; UDPipe donne souvent `aux:tense`/`aux:pass` selon les cas : non tranché par la syntaxe |

## 3. Mesure sur les bancs de développement (question 3)

Corpus : `v3/mesure_noyau04_3eccd53/resultats_c*.json` (1494 textes : 751 fr, 743 en ; 216 cas) ; analyse syntaxique et assertions relues dans ces fichiers (`phrases`, `faits`).
Script jetable `traces/mesure_constructions.py` (Python : relit des JSON de mesure, aucun composant du moteur) ; résultats par paire : `traces/mesure_constructions_par_paire.json`.

**Textes contenant les constructions** (sur le verbe ; une même phrase peut cumuler) :

| | fr (751) | en (743) |
|---|---|---|
| construction présente sur un verbe (toutes catégories) | 85 (11,3 %) | 37 (5,0 %) |
| dont avec une assertion `evenement` issue du verbe | 73 | 17 |
| **périmètre de la règle proposée** (actif : `having`/`ayant`/`avoir`+PP/`had`/`after`/`après`, prototype § 5) : textes | **28** (3,7 %) | **19** (2,6 %) |
| idem : événements marqués | 29 | 19 |
| hors règle : perfect passif (`has been`, `a été`, `ayant été`) : textes (événements) | 17 (11) | 13 (1) |
| hors règle : `être` + participe : textes (événements) | 39 (35) | 0 |

Sur les 35 événements français « `être` + participe », presque tous sont des états ou des passifs présents (« est assis », « est couché », « est étendu », « est attaché »,
« est posé », « est figuré ») : y voir un passé composé serait une erreur de lecture (`traces/exemples_constructions_v1_approximatif.txt`, première version approximative du détecteur).

**Paires conclues reposant sur un événement issu de ces constructions** (statut du noyau `etablie` ou `etablie_sous_hypotheses` ; la preuve n'est pas exposée dans les résultats :
repérée par les hypothèses `sens_inventorie`/`sens_suppose` sur l'identifiant d'événement, ou par l'égalité de lemme quand tous les événements de ce lemme sont issus de la construction) :

| config | conclues (fr + en) | reposant sur un événement issu | paires |
|---|---|---|---|
| c1 historique d30 | 21 + 31 = 52 | 3 | co-022#0 (en), sa-015#2 (en, **`etablie`**), mn-012#3 (fr) |
| c2 historique | 21 + 31 = 52 | 3 | co-022#0, sa-015#2, mn-012#3 |
| c3 vertical attestées | 0 + 23 = 23 | 2 | co-022#0, sa-015#2 |
| c4 vertical complet | 0 + 23 = 23 | 2 | co-022#0, sa-015#2 |
| c5 Iconclass | 19 + 31 = 50 | 3 | co-022#0, sa-015#2, mn-012#3 |

Les autres conclues qui ont une construction dans leur texte n'en dépendent pas : dc-017 (`etablie` par `cle('COLOSSEUM')`, aucun événement dans la définition) ; mn-006#2 (preuve sur
`sacrifice` v_2_6, l'événement marqué est « released ») ; mn-022#0 (« est figuré » : passif présent ; la preuve porte sur `dévorer`). mn-012#3 (« la dame lui avait remis une bague
la veille du tournoi », sous « Selon le roman… ») : le cas attend `inconnue` ; le noyau conclut `etablie_sous_hypotheses` en c1, c2, c5 sur le plus-que-parfait (`sens_suppose(v_3_14,remettre,hand)`).

**Contre-mesure : paires que le cas attend conclusives et dont le texte a un événement issu** (`traces/pairs_attendues_conclusives_avec_evenement_issu.txt`) : 17 sur 381 paires attendues
conclusives ; aucune ne dépend d'un événement marqué (le rejeu § 5 n'en perd aucune), sauf deux à surveiller : **ee-015#2** (« a warrior … has already been turned to stone », définition « turned to
stone » ; attendu `etablie`, noyau `inconnue` aujourd'hui) : un **perfect passif résultatif**, que la règle doit laisser tel quel (§ 4, option D4) ; **co-022#3** (fr : « Salomé, ayant dansé… Au fond …
la même Salomé danse ») : attendu `etablie_sous_hypotheses` ; le second événement `danse` n'est pas marqué, la règle ne l'atteint pas.

## 4. Proposition de règle (question 4) : spécification, pas de code

### 4.1 Énoncé (lecteur, tous genres, y compris `description`)

**R-ANT.** Soit `evenement(V, L, P)` et T le jeton verbal de son passage. L'événement est **antérieur** si T est un participe passé *actif* qui porte l'une de ces marques :

- en : un auxiliaire `have` sous toute forme finie ou non (`having`, `has`, `have`, `had`) ; ou T est le verbe d'une subordonnée introduite par `after` (`mark` : proposition finie, `after` + V-ing, `after having` + VBN) ;
- fr : un auxiliaire `avoir` sous toute forme (`ayant`, passé composé, plus-que-parfait, passé antérieur, infinitif passé) ; ou T est le verbe d'une subordonnée introduite par `après` (`après que`, `après avoir`) ;
- **exclus** (rien ne change) : le passif parfait (`has been V-ed`, `a été V-é`, `ayant été V-é` : état résultant, § 4.3) ; tout `être` + participe (état, posture ou passif présent, § 3) ; le participe présent (« dancing »), le présent et le futur ; les parfaits sans verbe-événement (propriété d'un nom).

Effets, qui se lisent tous dans la sortie du lecteur et se consomment sans changer le noyau :

1. **E1.** L'événement n'est pas *présent* : il ne peut fonder une condition `evenement(v(_),_)` d'une requête, donc ni `role` de lui, ni aucun atome qui le suppose. Les qualificatifs sont écrits par le lecteur (« exactement un terme de chaque qualificatif », `ASSERTIONS.md`), la valeur dépend de l'option D3.
2. **E2.** Il n'est **jamais nié** : `polarite` reste `pos`, aucune assertion `neg` n'est produite, aucun appui négatif. L'antériorité n'est pas l'absence en cours (monde ouvert, D3 du 29/11 : « ne pas établir n'est pas réfuter »). Statut visé pour une définition « Salome dancing » : `inconnue`, jamais `ecartee`.
3. **E3.** La marque ne se propage pas : les dépendants de T (`advcl`, `obl`, `xcomp`, `ccomp`, `obj`) gardent leur propre qualification. Attention : `modalite_jeton/3` (`interpretation.pl:559-570`) fait hériter un enfant des modalités de sa tête (`advcl`, `obj`, `xcomp`, `ccomp`, `obl`) ; la règle doit être écrite pour ne pas en faire un héritage (« Salome has danced while Herod watches » : « watches » n'est pas antérieur par la grammaire).
4. **E4.** Priorité : une modalité déjà non `affirme` (verbe nié, modal, `ancien`) est conservée ; l'antériorité ne remplace que `affirme`.
5. **E5.** Les participants ne sont pas déclassés : Salome et Hérode (entités, `nom`) restent `represente` (ils figurent par ailleurs : « Salome … receives », « Herod … looks away »).
6. **E6.** Les autres événements du texte, y compris un second événement de même lemme non marqué (« … Au fond, la même Salomé danse »), restent présents.
7. **E7.** La définition n'est pas relue par la règle : `requetes_iconclass.pl:220` ignore les qualificatifs ; une définition dont le verbe est lui-même au parfait (« after having slain », co-011 « who has slain a dragon ») reste une condition `evenement` simple. Asymétrie assumée (sûre : elle ne conclut pas à tort) ; la symétrie complète demande `ancrage/2` (D3-bis).

### 4.2 Options (choix scientifiques : décisions de la propriétaire)

**D1. Portée de la règle.**
 (a) *Marqueurs explicites seulement* : `having`/`ayant`, `after`/`après`, plus-que-parfait/`had`/`avait`, passé antérieur. 
 (b) *(a) + parfait présent actif* : `has/have` + VBN, `a/ont` + PP (prototype de ce rapport).
 Sur le banc de développement, (a) et (b) donnent les trois mêmes changements d'après les marques lues (co-022#0 : `having` ; sa-015#2 : `after` ; mn-012#3 : `avait` ; non rejoué pour (a)) : **le banc ne départage pas**. En faveur de (b) : « Salome has danced before Herod and receives… » dit la même antériorité ; contre (b) : le parfait présent dit aussi un état présent (« has flaked », « has fallen ») et la mesure ne contient aucun cas pour le défendre. Recommandation de l'ingénieur : (a) d'abord, (b) quand un cas le demande ; décision de la propriétaire.

**D2. Ce que devient l'événement antérieur.**
 (i) *Non présent, sans autre effet* (ce rapport) ; 
 (ii) *hors du temps figuré* (`portee histoire`, comme `mondes.pl` pour le cartel) : en plus, la continuité de ses participants s'arrête (FONDEMENTS § 5, point 3) ; 
 (iii) *présent mais ancré `accompli`* (D3 29/11) : exige `ancrage/2` dans le lecteur, la requête et le noyau (extension `ancrage_temporel` de co-022, travail de noyau, pas de lecteur).
 Le cas ne demande que (i) pour son statut ; (iii) est la cible du langage.

**D3. Encodage de (i) dans le vocabulaire fermé** (`assertions.pl:35-36`, `ASSERTIONS.md`) :
 - *D3-a* `modalite(V, ancien)` : aucune nouvelle valeur, aucun changement du noyau ni du validateur ; c'est ce que `formerly`/`previously` produisent déjà sur un événement. Inconvénient : `ASSERTIONS.md` glose `ancien` « autrefois attribué », et la décision 29 de DECISIONS_PHASE1 y attache « exclusif du présent » (négation), ce que D3 du 29/11 a retiré ;
 - *D3-b* nouvelle valeur `modalite(V, anterieur)` : sens exact, un changement local (`assertions.pl:35`, `ASSERTIONS.md`, tests de validation) ; recommandation de l'ingénieur ;
 - *D3-c* `portee(V, histoire)` : `AUDIT_EXPRESSIVITE.md` § 3.1 (4) l'écarte (« histoire dit la provenance de l'œuvre ») ;
 - *D3-bis* l'assertion `ancrage(V, accompli)` : la bonne cible, plus lourde ; D3-b se remplace sans perte par elle plus tard.
 Les trois premières donnent le même statut sur les bancs (prototype avec `ancien`).

**D4. Perfect passif et état résultant.** Exclus du premier pas (§ 4.1). « The Virgin, having fainted, lies » : « having fainted » est antérieur ; l'état résultant (évanouie) est ce que l'image montre, et aucune règle du lecteur ne le produit
 (`ONTOLOGIE_EVENTUALITES.md` §§ 1-2 : un événement de changement implique son état résultant ; `dance` n'en a pas, c'est la justification de co-022). Si on voulait que « having fainted » établisse `faint` comme *état*, il faut la classe du verbe (K) : `propriete(Virgin, faint)` plutôt que perte pure. Risque d'omission mesuré : 0 paire attendue conclusive perdue sur les bancs ; ee-015#2 (« has already been turned to stone ») est le cas à garder (déjà `inconnue`, la règle l'épargne parce que passif parfait).

**D5. `être` + participe en français.** Exclu : trop de faux positifs (presque tous les 35 événements sont des états ou des passifs présents). Une liste fermée des verbes à auxiliaire `être` (aller, venir, arriver, partir, entrer, sortir, tomber, naître, mourir…, pronominaux) avec `aux:tense` pourrait entrer plus tard.

**D6. `after`/`après` + présent simple** (« After Nicodemus draws the nail, Joseph lowers… ») : la règle marque la subordonnée (antérieure au moment de la principale). Contre : narration continue (`ONTOLOGIE_EVENTUALITES.md` § 3 : deux moments figurés dans une même œuvre). Même lecture que sa-015#2 ; à confirmer.

**À arbitrer en amont** : la référence de développement dit `ecartee` (co-022#0 : variantes 0, 1, 5 ; sa-015#2, #3) ; le cas dit `inconnue` (justification : « L'antériorité n'est pas une négation de la danse au moment figuré : inconnue, non écartée »). La règle donne `inconnue`.
Si la propriétaire veut `ecartee`, la règle cesse d'être E2 (il faut un appui négatif) et rouvre la décision 26 contre D3 : décision, pas implémentation.

### 4.3 Effets attendus

| Paire | Aujourd'hui | Avec R-ANT | Cas | Référence dev |
|---|---|---|---|---|
| co-022#0 (en, « having danced ») | `etablie_sous_hypotheses` (c1-c5) | `inconnue` | `inconnue` | `ecartee` |
| co-022#1, #5 (fr, « Après avoir / ayant dansé ») | `inconnue` (K vertical : lexique fr vide) | `inconnue` (déjà) | `inconnue` | `ecartee` |
| co-022#3 (fr, « ayant dansé… la même Salomé danse ») | `inconnue` | `inconnue` (le 2ᵉ `danse` reste présent) | `etablie_sous_hypotheses` | `etablie` |
| sa-015#2 (en, « After Nicodemus has drawn the nail… ») | `etablie` (c1), `etablie_sous_hypotheses` (c2-c5) | `inconnue` | `inconnue` | `ecartee` |
| mn-012#3 (fr, « avait remis », sous « Selon le roman… ») | `etablie_sous_hypotheses` (c1, c2, c5) | `inconnue` | `inconnue` | `inconnue` |
| sa-015 #0, #1, #5 (« while », présent) | inchangé | inchangé | | |

Cause de l'écart de sa-015#2 : le cas dit qu'il manque aussi `relation_entre_eventualites` (« while »), ce que R-ANT ne fournit pas ; R-ANT corrige seulement la conclusion à tort.

## 5. Mesure du prototype (rejeu sur les 1494 paires)

`traces/prototype_anteriorite.pl` (brouillon, hors dépôt) applique R-ANT *après* la lecture : il lit chaque texte (UDPipe + `interpretation:interpreter/6`, genre `description`), détecte les événements antérieurs sur les jetons (§ 4.1, D1 (b)), remplace
`modalite(V,affirme)` par `modalite(V,ancien)` pour ces seuls événements, et appelle `satisfaction:satisfaire/5` avant et après avec les mêmes options que l'outil de mesure (120 s, 10⁹ inférences).

| config | paires | statut « avant » = mesure du 07/12 ? | textes avec événement marqué | paires dont le statut change |
|---|---|---|---|---|
| c4 vertical complet (`--k-essai`) | 1494 | 1494/1494 identiques | 47 (19 en, 28 fr) | 2 : co-022#0, sa-015#2 : `etablie_sous_hypotheses` → `inconnue` |
| c2 historique | 1494 | 1494/1494 identiques | idem | 3 : les deux ci-dessus et mn-012#3 (fr) → `inconnue` |

Aucun autre changement ; aucun `ecartee` produit ; aucune paire attendue conclusive perdue. c1 (d30) et c5 (Iconclass) n'ont pas été rejouées (c5 : le K Iconclass n'est pas chargé) ; leurs
résultats existants désignent les mêmes trois paires (§ 3), non vérifié par rejeu. Le prototype fixe l'ordre de grandeur de l'effet ; **ce n'est pas une implémentation** (l'ordre `interpreter/6`, l'héritage de modalité E3 et la priorité E4 y sont simulés par un post-traitement).

## 6. Tests à écrire depuis la spécification (plunit ; fichier proposé `tests/plunit/test_anteriorite_spec.pl`)

Écrits d'après § 4.1, jamais d'après les sorties ; analyses UD écrites à la main (`phrase(Ms)`, `mot/9`) pour ne pas dépendre d'UDPipe, plus quelques tests de bout en bout derrière une garde « UDPipe disponible » comme `test_bout_en_bout.pl`.

1. **Marqueurs** (un test par ligne de l'inventaire § 2, déterminisme : deux lectures identiques) : `having danced before Herod`, `has/had danced before Herod`, `After Nicodemus has drawn the nail`, `After drawing the nail`, `ayant dansé devant Hérode`, `après avoir dansé`, `après que Salomé a dansé`, `a dansé`, `avait dansé` → l'événement du verbe est non présent (valeur selon D3), `polarite pos`, aucune assertion `neg`.
2. **Non-marqueurs** (rien ne change, qualificatifs identiques à ceux d'avant) : `Salome dancing before Herod` (acl), `Salome dances`, `is dancing`, `Hérode est assis`, `est couché`, `est figuré`, `A table has been overturned`, `The man has just been beaten` (passif parfait), `a warrior turned to stone`.
3. **E2 monde ouvert** : jamais de `polarite neg` ; au niveau du noyau (fixture à K fictif, comme `test_noyau_04.pl`) : définition `evenement(dance)` + `role(agent)` contre « having danced » → `inconnue`, pas `ecartee` ; contre « dances » → établie ; contre « having danced … ; in the background she dances » → établie par le second événement.
4. **E3 non-propagation** : « Salome has danced while Herod watches » : `watch` garde `affirme` ; **E4 priorité** : « Salome may have danced » garde `possible`, « Salome, who formerly had danced » garde `ancien`.
5. **E5/E6** : les entités et les `nom` de Salome et d'Hérode restent `represente` ; le deuxième événement de même lemme reste présent.
6. **D4 (résultatif)** : « The Virgin, having fainted, lies on the ground » : `lie` présent ; `faint` non présent ; avec le passif parfait « has been overturned » : événement inchangé (garde le comportement actuel, test marqué selon la décision D4).
7. **Genres** : même résultat pour `description`, `cartel`, `notice`, `savant` (l'antériorité ne dépend ni du genre ni de `OEDIPAMAAS_REFONTE`) ; test de cohabitation avec `mondes.pl` si la décision est D2 (ii).
8. **Comptes sur le banc** (test de régression hors plunit ou marqué `slow`, d'après une liste de paires figée dans le test, pas d'après les sorties) : 19 textes en et 28 fr marqués (si D1 (b)), 3 changements de statut (co-022#0, sa-015#2, mn-012#3), 0 `ecartee` ; avec D1 (a) les comptes de textes diffèrent (à recompter), les 3 changements restent.
9. **Propriété** : sur n phrases tirées d'une grammaire (sujet, aux, participe, complément), les événements marqués sont exactement ceux dont l'auxiliaire est `have`/`avoir` actif ou le verbe est sous `after`/`après` ; invariance sous insertion d'adverbes et de compléments ; idempotence (relire n'ajoute pas de marque).
10. **Définition** (E7) : `requetes_iconclass:compiler/3` de « Salome dancing before Herod » et de « after having slain the dog » inchangés avant/après la règle.

## 7. Cas non couverts, limites et doutes

- Le prototype et la mesure travaillent sur l'analyse UDPipe du banc : un participe mal étiqueté (« attablé », « Herod/INTJ ») échappe à la règle. Aucune correction d'analyseur ici.
- La preuve n'est pas exposée dans les résultats : « repose sur » est repéré par les hypothèses sur identifiants d'événements ou par l'égalité de lemme ; un événement atteint par un autre lemme (hyponymie sans hypothèse d'identifiant) ne serait pas vu. Les trois paires trouvées sont recoupées par le rejeu (c2, c4).
- c1 (`d30`) et c5 non rejoués ; mesure faite sur les seuls bancs de développement.
- Les 19 textes anglais marqués contiennent des parfaits d'infinitif ou modaux (« may have ended », « is known to have worked ») : déjà sous une modalité, sans effet de statut.
- Le défaut `mondes.pl:261-263` (`requalifier/5`) et le classement de `draw` parmi les verbes de création sont à traiter à part (hors genre `description`).
- Décisions qui n'appartiennent pas à l'ingénieur : D1 à D6 ; l'arbitrage entre la référence (`ecartee`) et le cas (`inconnue`).

## Fichiers (sous `/home/user/donnees/bancs_phase1/v3/diagnostic_co022/traces/`)

| Fichier | Contenu |
|---|---|
| `lecture_co022_sa015_genre_description.txt` | jetons UD et assertions d'événement de co-022#0 et sa-015#2, genre `description` |
| `lecture_co022_sa015_genre_cartel_refonte1.txt` | idem, genre `cartel`, `OEDIPAMAAS_REFONTE=1` (`mondes.pl` : `histoire` pour `dance`, rien pour `draw`) |
| `mondes_requalifier_bogue_sa015_2.txt` | `monde_evenement` contre faits après `mondes/5` (défaut `mondes.pl:262`) |
| `lecture_constructions_synthetiques.txt` | phrases de contrôle (en, fr) : événements et qualificatifs |
| `mesure_constructions.py`, `mesure_constructions_par_paire.json` | comptage par texte et par paire conclue, `exemples_constructions_v1_approximatif.txt` (première version du détecteur, plus grossière), `pairs_attendues_conclusives_avec_evenement_issu.txt` |
| `prototype_anteriorite.pl`, `prototype_regle_c4_vertical_complet.tsv`, `prototype_regle_c2_historique.tsv` | prototype jetable de R-ANT et son rejeu sur 1494 paires (id, n, langue, statut avant, statut après, événements marqués) |
| `lire2.pl`, `dbg2.pl`, `textes1.json`, `textes2.json` | scripts et textes de contrôle |
