# La politique de préférence entre preuves admissibles (NOYAU 0.4)

**Statut : conception approuvée par l'orchestrateur le 14/12, avec les arbitrages du § 12 ; politique expérimentale.**
(Rédigée comme proposition ; le texte des §§ 0 à 11 est celui de la proposition, corrigé au seul point M0/M7 sur le K.) Aucun fichier du
moteur, du vérificateur, de l'oracle ni de l'interpréteur de référence n'est modifié par ce document. Rédaction : rôle
formal-architect, 14/12/2026, sur la branche `claude/n04-preference` (main 6c9eadb). Cadre : option 1 validée par la
propriétaire le 14/12, sous les conditions rappelées au § 0.

Données et scripts de l'analyse préalable : `/home/user/donnees/bancs_phase1/v3/politique_preference_analyse/`
(`SHA256SUMS.txt`). Étude de départ : `/home/user/donnees/bancs_phase1/v3/etude_hypotheses_kic/` (K 90cfde6d, code
3eccd53 ; les fichiers du noyau, du codage, du vérificateur et de la référence sont identiques entre 3eccd53 et 6c9eadb).

---

## 0. Le cadre et les quatre notions

Les conditions de la propriétaire demandent de séparer quatre notions. Elles sont définies ici, et chacune a un seul
lieu dans le code.

| notion | définition | où elle se décide | ce que la politique en fait |
|---|---|---|---|
| **validité** d'une preuve | la preuve satisfait la forme du § 4 de NOYAU 0.4 et les contrôles V1 à V7 | `verificateur.pl`, indépendamment du moteur | rien : elle ne la lit pas et ne la change pas |
| **coût en hypothèses** | pour un candidat (un appui et son sens témoin), `L` = le nombre de ses hypothèses (`hypotheses_d_appui/5`) | `satisfaction.pl`, `candidats_d_atome/5` | rien : `L` reste la clé primaire, posée par le noyau |
| **préférence** | un ordre entre candidats de même `L`, sans retrait | le module de politique (§ 3) | c'est elle |
| **plausibilité** linguistique et contextuelle d'un sens | un jugement sur le sens que le texte veut | aucun lieu dans le noyau ; des règles de mesure (RG1 à RG4) et l'annotation manuelle | aucune : le rang n'est pas une plausibilité, encore moins une probabilité de pertinence contextuelle |

Une préférence, au sens de `docs/INTERPRETATIONS_ADMISSIBLES.md` (§ 4.1, § 4.4, § 5.5), est un ordre. Elle ne retire
rien. Elle n'établit rien et ne réfute rien. Elle n'est jamais le fondement d'une preuve : elle peut figurer comme
information, **hors de la preuve**. Ce document en tire deux règles de conception : la politique ne rend qu'une clé
d'ordre (§ 3), et son nom n'entre pas dans le terme `preuve/6` (§ 5).

---

## 1. Les faits : où l'ordre standard des termes décide (partie A.1)

### 1.1 Le critère de sélection exact

Pour une substitution σ et une sélection Sel, soient A₁, …, Aₙ les atomes de Sel, dans l'ordre de Sel (l'ordre des
chemins dans la formule, pas un ordre d'identifiants).

1. **Les candidats d'un atome** (`candidats_d_atome/5`, `satisfaction.pl` l. 897-900). Ce sont les couples (appui, S0)
   admissibles :
   - un appui de l'auteur ;
   - non contesté ;
   - dont la lecture au sens S0 n'est pas niée de façon certaine (`appui_sain/4`) ;
   - et seulement si l'atome lui-même n'a pas d'appui négatif certain.

   Chaque candidat c a ses hypothèses H(c), triées sans doublon, et son coût L(c) = |H(c)|. La liste est rangée par
   `msort` sur `(L-H)-Appui`, donc par L, puis par l'**ordre standard** de H, puis par l'ordre standard de l'appui. L'appui
   contient le lien, donc S0 et le chemin.
2. **La combinaison retenue** (`retenus_conjoints/7` et `choix_conjoint/7`, l. 894-905). C'est la **première combinaison
   compatible** (INC-1 à INC-4, avec les hypothèses des contraintes Hc). La recherche est un parcours en profondeur dans
   l'ordre lexicographique des atomes. Il abandonne un préfixe incompatible. `once/1` garde la première solution.
3. **La classe** (`certifiable/5`, l. 869-875). C'est `vraie` si Hc ∪ ⋃ H(cᵢ) est vide, sinon `sous_hypotheses(Hs)`.
4. **La preuve** (`preuve/6`, l. 1129-1138). Elle refait `retenus_conjoints` : ce sont les mêmes appuis, si l'ordre est le
   même.

**Constat 1 : ce critère n'est pas une minimisation d'un coût global.** Le parcours prend, pour A₁, le premier candidat
qui a une complétion compatible, puis il continue. À L égal pour A₁, l'ordre standard décide. Or ce choix peut forcer,
par INC-1, un candidat plus cher pour A₂. Le nombre total d'hypothèses de la preuve dépend donc des identifiants.

**Contre-exemple minimal, exécuté** (`contre_exemple/ce_cout.pl`, sortie `contre_exemple_cout.txt`) :
- Un mot `w` a trois sens attestés : s1, s2, s3. Deux concepts : t1, t2. La requête est
  `et([type(x, t1), type(x, t2)])`, sur une seule entité `e1` de mot `w`.
- Dans kA, `sous(s1,t1)`, `sous(s2,t1)` et `sous(s2,t2)` sont attestés, et `sous(s1,t2)` est une hypothèse.
- kB est le même K, où s1 et s2 sont **renommés l'un en l'autre**.

| K | statut | témoins | hypothèses | verdict |
|---|---|---|---|---|
| kA | `etablie_sous_hypotheses` | s1, s1 | 3 (`sens_suppose` ×2, `connaissance(sous(s1,t2))`) | accepte |
| kB (kA renommé) | `etablie_sous_hypotheses` | s1, s1 | 2 (`sens_suppose` ×2) | accepte |
| kA, preuve témoin s2 construite à la main | — | s2, s2 | 2 | accepte |

Pour A₁, s1 et s2 ont le même coût (L = 1). Le noyau prend s1, parce que `[s1,t1] @< [s2,t1]`. INC-1 l'oblige ensuite à
prendre s1 pour A₂, où il coûte 2 au lieu de 1. **Le critère historique n'est pas invariant par renommage des sens** :
deux K isomorphes donnent des preuves de 3 et de 2 hypothèses. Le statut, lui, ne change pas (§ 6.1).

Conséquence pour la condition « on ne modifie pas le critère de minimisation » : le seul critère de coût que le noyau
applique est **L par candidat, en clé primaire**. Un départage pur garde cette clé, mais il ne garde pas, en général, le
nombre total d'hypothèses de la preuve, que le critère historique ne garde pas non plus. Il faut choisir laquelle de ces
deux notions est le « coût » à préserver. Cette décision revient à la propriétaire (Q2, § 10).

### 1.2 Le relevé, composant par composant

La colonne « politique » indique si la politique proposée (§ 3) touche le point : **oui** seulement pour le n° 8.

| n° | lieu | ce que l'ordre standard décide | effet | politique |
|---|---|---|---|---|
| 1 | `satisfaction.pl` l. 315, `sens_calcul` : `sort/2` des nœuds de `K:sens/4` | l'ordre des sens d'un mot | l'ordre de la liste `liens_pos` (l. 479, 487, 488), donc l'ordre d'énumération des appuis (`lien_pos/7`, l. 582), donc l'ordre des solutions de `appui_core/8`, du mémo `appui_` et des arbres ; l'ordre des chemins d'une couverture (format fixé, V3 le contrôle par `nth1`) | non |
| 2 | l. 376, `pas_calcul` : `sort/2` des successeurs | l'ordre d'empilement de Dijkstra | aucun sur le résultat : la clé du tas `c(C, Len, P)` est totale | non |
| 3 | l. 392-396, `chemin_canon` : `msort` de `c(C1, Len, P)` ; tas l. 420-435 | **le chemin canonique** : à nombre de faits non certains et longueur égaux, l'ordre standard de la liste des nœuds | quels faits incertains deviennent hypothèses (leur nombre ne change pas) ; spécifié au § 3.1 de NOYAU 0.4 et reproduit par la référence et l'oracle | non |
| 4 | l. 297, 483, 486, 499 : `sort/2` des faits et des hypothèses | des ensembles (doublons fusionnés) | aucun choix | non |
| 5 | l. 477-491, R1 ou R2 | rien : `NP =:= NS` ne dépend pas de l'ordre ; en R1, tous les S0 ont les mêmes hypothèses | — | non |
| 6 | l. 803-807, `choisir` : `keysort` sur le nombre d'appuis | l'atome développé d'abord (à égalité : ordre de la formule) | l'ordre d'exploration des arbres, pas leur ensemble | non |
| 7 | l. 829, 839, 855-866 : `distinct/2`, `findall`, `sort/2` | l'ordre de découverte des substitutions | aucun sur l'ensemble en calcul complet ; **sous budget ou échéance, quelles certifications précèdent l'interruption** | non |
| 8 | l. 899-900, `candidats_d_atome` : `msort` de `(L-H)-Appui` | **le sens témoin et l'appui retenus à coût égal** | les appuis, les témoins et les hypothèses de la preuve ; le nombre total d'hypothèses (constat 1) | **oui** |
| 9 | l. 896, 902-905, `once(choix_conjoint)` | **la première combinaison compatible** | avec le n° 8, la preuve d'une substitution | indirect (l'ordre change, pas le parcours) |
| 10 | l. 725-733, `etablie_saine`, `nombre_sain` : `msort` de `(L-H)-(E1-E2)` | l'entité citée par `distincts` et `nombre`, à égalité (identifiants du graphe) | les hypothèses d'existence de la preuve | non (hors du champ : ce ne sont pas des sens) |
| 11 | l. 176, `representant` : `min_member` | le représentant d'une classe (identifiant du graphe) | les valeurs de σ | non |
| 12 | l. 1099, `statut_certifie` : `sort/2` des `preuve/6` | **l'ordre des preuves rendues** (point 11 du contrat) ; « la première preuve » de l'étude est la première dans cet ordre | quelle preuve est vérifiée la première | non (l'ordre reste standard : Q6) |
| 13 | l. 211-274, tables `t_*` (`cache/4`) | rien : une clé close donne une valeur unique, écrite entière | — | non : la politique n'écrit dans aucune table |
| 14 | l. 571-578, mémo `appui_` (trie par document) | rien : mêmes solutions, même ordre | — | non |
| 15 | l. 651-658, `compter/1`, et l. 88, `budget(300000)` | rien d'ordre ; le budget compte chaque solution rendue par `appui/6` | **aucun appel compté dans `choix_conjoint`** ; le seul appel compté de la certification est `\+ appui(…, neg, …)` (l. 898), fait avant le rangement | non (§ 6.2) |
| 16 | l. 661-664, 1051-1058, `controler_echeance` | rien d'ordre ; l'échéance n'est contrôlée que dans `compter/1` et au début d'une requête | le parcours `choix_conjoint` n'est **pas** interruptible par l'échéance (seulement par la garde dure de la commande) | non (§ 6.3) |
| 17 | l. 1064-1070, `noter_interrompue` | les preuves des certifications faites avant l'interruption (Q3) | leur contenu suit le n° 8 | indirect |
| 18 | l. 1165-1168, `atteignables/4` (tabulée) | parcours en largeur dans l'ordre des **clauses** de `sous/2` (pas l'ordre standard) | lien de 0.3 seulement (`lien_pos/5`, option X2 du lecteur) ; le moteur 0.4 ne s'en sert pas | non |
| 19 | `codage.pl` l. 182-188, `candidates` : `sort/2` des notations | l'ordre des requêtes dans `satisfaire_lot/5` | sous une échéance commune, les dernières requêtes sont les plus exposées à l'interruption | non |
| 20 | `codage.pl` l. 300-309, `statut` : `forall(member(P, Ps), verifier(…))` | l'ordre de vérification (celui du n° 12) ; arrêt à la première preuve rejetée | sous `verification_limite` (commande), quelles preuves sont `non_verifie` | indirect |
| 21 | `codage.pl` l. 276, `hypotheses_des_preuves` (passe `derivations(oui)`, jamais demandée par la commande) | les dérivations citées par les preuves | le détail `derivation(Hs, Ps)` ou `derivation(toutes(Ds), Ps)` | indirect |
| 22 | `verificateur.pl` | rien : il accepte tout chemin valide (l. 256-262), tout S0 de Sens dans une couverture (l. 300-308), des hypothèses égales à celles qu'exigent les appuis cités (V5, l. 169-176), INC-1 à INC-4 (l. 448 sq.) ; il ne contrôle ni la minimalité, ni le chemin canonique, ni le témoin retenu | une preuve d'un autre témoin admissible est acceptée (contrôlé : tableau du constat 1, § 6.4) | non |
| 23 | `verificateur.pl` l. 136 : `Vs = [noyau(Vn), connaissances(Vk), graphe(H), _]` | rien d'ordre ; la liste des versions d'une preuve a **exactement quatre** éléments | ajouter la politique dans `preuve/6` ferait rejeter toutes les preuves : le § 5 la met hors de la preuve | — |
| 24 | `oedipamaas.pl` l. 263, 826-831, 946 ; défauts : budget 300 000 appuis par requête, délai 30 000 ms par document, garde dure 2 × délai + 5 000 ms | l'échéance du document est passée à `coder/5` ; la vérification n'est plus commencée après elle (`noter_verdict/3`) | rien d'ordre ; le temps décide | indirect (§ 6.3) |

Le nombre de preuves rendues n'est plafonné nulle part. Il y a une preuve par substitution certifiée. Pour `etablie`,
seules les preuves vraies sont rendues. Le plafond reste une question ouverte du bilan (§ 4.D de
`docs/BILAN_NOYAU_0_4.md`).

---

## 2. Les faits : les alternatives de l'étude ont-elles le même coût ? (partie A.2)

### 2.1 La méthode

**Le coût différentiel.** Entre deux sens témoins S0 et S0′ d'un même appui (même atome, même occurrence, même clé
(LT, LQ, Cat, W, T)), seules les hypothèses de connaissance du lien changent (`HypsK`, champ `nh` de
`rejeu/alternatives.jsonl`). Les autres ne dépendent pas de S0 :
- `sens_suppose(O, W, T)` et `sens_inventorie(O, W)` ;
- les négations possibles de l'atome, de l'assertion avec son mot, du porteur et de l'événement (`hypothese_d_appui/5`,
  l. 993-1006) ;
- en R1, les hypothèses de connaissance elles-mêmes, qui sont communes à tous les S0 (l. 483-487).

Donc L(S0′) − L(S0) = nh(S0′) − nh(S0). Le script `scripts/cout_egal.py` le calcule sur la preuve « possible de rang
minimal » de l'étude (`q4d_ordre_par_rang_cumule.json`), retrouvée parmi les preuves rejouées. Il calcule aussi le
nombre total d'hypothèses après substitution des témoins. Contrôle : les faits de connaissance recalculés égalent ceux
de la preuve, 50/50.

### 2.2 Les résultats

**Français, 19 conclusions** (`cout_egal.json`) :

| | nombre |
|---|---|
| conclusions où la preuve de rang minimal change au moins un sens | 19 |
| au **même coût** pour chaque appui (et même total d'hypothèses) | **12** |
| plus chères d'une hypothèse (un appui à L + 1) | **7** : co-014 base, 2, 3, 4, 5 (« tombe » : 103455033 → 102921884, `inclus(102921884, 103455033)` en plus) ; ep-002 #2, #5 (« voilier ») |
| moins chères | 0 |

**Anglais, 31 conclusions** : la preuve de rang minimal est celle du noyau dans 31 cas sur 31. Il n'y a aucun
changement de sens, donc rien à départager.

### 2.3 Ce qu'atteindrait un départage pur

Un départage pur ne prend pas le sens de rang minimal global. Il prend le sens de plus petit rang **dans le groupe
d'égalité**, c'est-à-dire parmi les sens de même coût pour chaque appui de l'occurrence. Le script
`scripts/simulation_departage.py` (sortie `simulation_departage.json`) le simule. Sa règle :
- si le sens de rang minimal de l'étude est dans le groupe, c'est lui ;
- si le groupe ne contient que le sens du noyau, c'est le sens du noyau, dont la classe est dans `q1_preuves_par_conclusion.json`.

Le choix est ainsi déterminé pour toutes les occurrences des 19 conclusions.

- **12 conclusions** : le sens de rang minimal est dans le groupe d'égalité ; 11 d'entre elles sont « tout plausible »
  selon RG3 (dc-022 #1 ne l'est pas).
- **co-014 (5 conclusions)** : le groupe de « tombe » ne contient que 103455033, le sens du noyau. Ce sens est déjà
  plausible : le lemme « tomb » y a le numéro de sens 1 dans WordNet, `tomb%1:06:00:: 03455033 1 6`. Le sens de l'étude
  (102921884) avait été choisi entre deux rangs égaux par l'ordre des chaînes. Avec « ange » et « veiller » au rang
  minimal, qui sont de même coût, la preuve est tout plausible.
- **ep-002 #2 et #5** : « voilier » garde son sens (plausible). « foudre » et « frapper » prennent le sens de l'étude,
  qui n'est pas tout plausible. Ces deux conclusions ne sont toujours pas tout plausibles.

**Décompte :**

| langue | conclusions | tout plausible (RG3) par un départage pur | demandent de changer la minimisation |
|---|---|---|---|
| fr | 19 | **16** | **0** |
| en | 31 | non concernées : 0 changement possible (26 tout plausibles, comme aujourd'hui) | 0 |

Le 16/19 de l'étude reste atteignable à coût égal **par candidat**. Aucun des 16 cas ne demande de modifier le critère
de minimisation. Les 7 alternatives plus chères n'apportent rien en termes de RG3.

### 2.4 Les limites, et le rejeu qui les lèverait

Ce décompte est une simulation, pas une démonstration. Trois réserves :
1. **INC-2 à INC-4 ne sont pas contrôlées** pour les nouveaux témoins. INC-1 l'est par construction : un sens par
   occurrence, commun à ses appuis.
2. **Le parcours réel** peut s'écarter de la simulation. Dans ces 19 conclusions, aucune occurrence dépendante du sens
   n'est citée par deux atomes (contrôle fait). Mais un atome peut avoir des candidats sur d'autres occurrences (d'autres
   membres de sa classe), de même L et de rang plus petit.
3. **RG3 est circulaire** pour juger cette politique. Il classe par le rang même que la politique minimise. « 16/19 tout
   plausible selon RG3 » mesure la cohérence de la politique avec sa propre définition, pas la qualité des sens (§ 9, M1).

**Le rejeu qui lèverait les réserves 1 et 2.** Il n'a pas été lancé : il demande l'index des rangs pour toutes les
alternatives (§ 4) et K, qui pèse 2,7 Go. Sa forme :
- un module de mesure hors du dépôt, comme `rejeu_preuves_v1_lancee.pl`, qui remplace **en mémoire**
  `satisfaction:candidats_d_atome/5` par le rangement `(L, clé de rang, H, Appui)`, sans modifier aucun fichier ;
- K `iconclass_04_3dbbbbf` (empreinte 90cfde6d…), `swipl --stack-limit=3g`, `ulimit -v 7300000`, un seul chargement ;
- les 50 paires de `entree_paires.json`, sous `historique` puis sous la clé de rang, avec `budget(inf)` et sans
  échéance ;
- les sorties, par paire :
  - le statut ;
  - toutes les preuves ;
  - les témoins par occurrence ;
  - |Hs| et le vecteur des L ;
  - le verdict de `verificateur:verifier/6` sur chaque preuve ;
  - le nombre d'appels à `compatibles/5` ;
- les critères :
  - statuts identiques (sinon escalade) ;
  - tout verdict `accepte` ;
  - la liste des conclusions tout plausibles recalculée, d'abord avec RG3, ensuite avec la classification manuelle.

Le même outil, sur les 600 textes de `vertical/textes.json`, fait la phase B du plan de mesure (§ 9).

---

## 3. Les faits : l'oracle et la référence (partie A.3)

- **L'interpréteur de référence** (`satisfaction_reference.pl`) range les candidats par `msort` sur
  `(L-Hs)-cand(Appui, …)` (l. 533-542). Il prend **la première combinaison compatible** dans l'ordre lexicographique des
  atomes (l. 552-558 : toutes les combinaisons énumérées, puis la première qui passe). C'est le même critère que le
  moteur. Sa vue contient `cert(sous_hypotheses(Hs), S, Sel)`, donc les hypothèses du témoin choisi. Le moteur doit la
  reproduire exactement.
- **L'oracle 0.4** (`tests/oracle/oracle_noyau_04.py`) range par `Cand.rang() = (len(hs), ko(hs), ko(appui))`
  (l. 579-581), l'ordre standard de Prolog. Il prend la première combinaison (`choix="premier"`, l. 956-993). Il a aussi
  un mode diagnostique `choix="min"`, la combinaison la moins chargée, et la mesure `ecart_choix` (l. 2250).
  Relancée ici sur 2 000 cas aléatoires (`ecart_choix_2000.txt`) : **0 statut change, 2 cas changent
  d'hypothèses**.
- **L'oracle 0.3** (`oracle_noyau.py`, l. 858-874) prend la combinaison de moins d'hypothèses. Sa docstring pose déjà ce
  que le § 6.1 démontre : « le statut ne dépend que de l'existence d'une combinaison, et de celle d'une combinaison sans
  hypothèse ».
- **Le différentiel** compare les ensembles de preuves entiers, puis leur ordre (point 11 du contrat).

**Faut-il les modifier ?** Non, pour les garanties.
- Les statuts, l'ensemble des substitutions certifiables et leur classe (vraie ou sous hypothèses) ne dépendent pas de
  la politique (§ 6.1). La référence et l'oracle restent les juges de ces trois objets, sous toute politique.
- La référence reste le juge **complet** (preuves comprises) de la seule politique `historique`.
- Sous une autre politique, le différentiel ne compare que la projection (§ 8.2).

Pour vérifier que la politique choisit bien ce qu'elle dit, il faut une voix indépendante. Deux options :
- un vérificateur de choix écrit dans les tests, en force brute, à partir de ce document (proposé, § 8.2, T9) ;
- ou une extension de l'oracle 0.4 par un paramètre de politique. C'est une modification d'un composant critique,
  hors du périmètre de la v1.

La propriétaire n'a rien à trancher ici. L'orchestrateur choisit entre les deux options.

---

## 4. L'interface

### 4.1 Le module de politique

Nouveau module Prolog `oedipamaas/socle/preference.pl`. Il ne dépend ni de `satisfaction`, ni de K, ni du graphe : il
n'importe que l'index des rangs.

```prolog
% le registre : chaque politique, sa version (un entier), ses données
politique(historique,            1, aucune).
politique(rang_traduction_cumule, 1, index(rangs_sens)).

% préparer une politique pour un processus : charge et contrôle ses données (une fois), ou lève une erreur ;
% Description est ce que la sortie affiche (§ 5)
preparer_politique(+Nom, +Base, -Description)

% la clé de préférence d'un candidat admissible
cle_candidat(+Nom, +Contexte, +Candidat, -Cle)
    Contexte  ctx(LT, LQ)                       les langues du texte et de la requête (extensible : § 4.4)
    Candidat  candidat(Atome, Appui, Hyps, L)   l'atome instancié, l'appui (avec son lien, donc S0 et le chemin),
                                                ses hypothèses triées, leur nombre
    Cle       un terme clos
```

**Le contrat de `cle_candidat/4`.** Le noyau ne fait confiance à aucun de ces points sans les tester (§ 8) :
1. **Totale et déterministe.** Elle a exactement une solution pour tout candidat, et la même à chaque appel.
2. **Close.** La clé est un terme clos. Sinon, le noyau lève `politique_cle_non_close(Nom, Candidat)`. Il n'y a aucun
   repli.
3. **Pure.** Elle n'a aucun effet de bord. Elle n'appelle ni K, ni `satisfaction`, ni `appui/6`, ni `compter/1`. Elle
   ne lit pas le graphe : en v1, `Contexte` n'en porte pas.
4. **Sans retrait.** Elle ne rend qu'une clé. Elle ne voit ni ne rend de liste, et ne peut donc rien retirer.
5. **Sans exception rattrapée.** Une exception remonte telle quelle, comme une erreur. Elle n'est jamais remplacée par
   l'ordre historique.
6. **Domaine : la politique n'est jamais consultée pour un atome `nom`** (G1, décision F-26 (b) de la propriétaire,
   15/12 ; § 12.3). `cle_candidat/4` n'est appelée que pour un candidat dont l'atome lié n'est pas `nom(_, _)` (donc un
   atome `type`, `propriete`, `evenement`, `role`, `relation` ou `genre`). Pour un atome `nom(_, _)`, le noyau range
   les candidats par `msort` de la liste des candidats admissibles (l'ordre historique), quelle que soit la politique ;
   la politique ne voit ni ne peut influencer ce rangement : une politique qui lèverait une exception, rendrait une clé
   non close ou une clé qui varie sur un candidat de `nom` n'est pas appelée pour lui. Les points 1 à 5 valent pour les
   seuls candidats que le noyau lui présente. La restriction est une propriété de l'interface, vérifiée par un test
   (`tests/plunit/test_preference_g1.pl`), et non plus seulement un contrôle des politiques de production (G3).

### 4.2 L'appel dans le noyau, et lui seul

Le noyau appelle la politique en **un seul point** : le rangement des candidats d'un atome, l. 899-900. Les deux
appelants, `certifiable/5` et `preuve/5`, passent par lui. Spécification de la modification (à implémenter après
approbation) :

> **Complété le 15/12 (G1, § 12.3).** Le point d'appel est `candidats_d_atome/5` ; il ne demande **aucune clé** pour un
> atome lié `nom(_, _)`. Le pseudo-code ci-dessous est l'état du 14/12, conservé ; la branche ajoutée par G1 est donnée
> après lui.

```prolog
candidats_d_atome(K, M, S, A, Ai-Cs) :-
    lie(A, S, Ai), \+ appui(K, M, Ai, neg, _, _),
    findall((L-Hs)-Ap, ( appui_sain(K, M, Ai, Ap), hypotheses_d_appui(K, M, Ai, Ap, Hs), length(Hs, L) ), Cs0),
    Cs0 \== [],
    M:preference(Pol),
    (   Pol == historique
    ->  msort(Cs0, Cs)                                   % le code actuel, inchangé
    ;   M:langues(LT, LQ),
        findall(c(L, Cle, Hs, Ap),
                ( member((L-Hs)-Ap, Cs0), preference:cle_candidat(Pol, ctx(LT, LQ), candidat(Ai, Ap, Hs, L), Cle0),
                  ( ground(Cle0) -> Cle = Cle0 ; throw(error(politique_cle_non_close(Pol, Ap), _)) ) ),
                Ks0),
        msort(Ks0, Ks),                                  % L d'abord : posé par le noyau, pas par la politique
        findall((L-Hs)-Ap, member(c(L, _, Hs, Ap), Ks), Cs)
    ).
```

**Remplacé le 15/12 par G1.** Entre `Pol == historique` et la branche des clés, le noyau ajoute :

```prolog
    ;   Ai = nom(_, _)
    ->  msort(Cs0, Cs)        % G1 : jamais de clé pour un atome nom ; l'ordre historique, quelle que soit la politique
```

Pour un atome lié `nom(_, _)`, tous les `Ai2` issus de `atome_par_cle/2` sont des `nom(R, [Kq])` : le rangement est le
même que sous `historique`, et `preference:cle_candidat/4` n'est jamais appelée pour lui.

Ce que le noyau garantit seul, quelle que soit la politique :
- **L reste la clé primaire.** La politique ne départage qu'à L égal.
- **Le rangement est une permutation de la liste des candidats admissibles.** Il n'y a ni ajout, ni retrait.
- **L'ordre des candidats d'un atome `nom` est l'ordre historique** (G1, ajouté le 15/12) : la politique n'y est pas
  consultée.
- **L'ordre historique départage les clés égales.** Le rangement reste total et déterministe. Une politique constante
  redonne exactement l'ordre historique.
- **La politique est fixée pour toute la requête** par `M:preference/1`. Elle l'est donc pour `certifiable` et
  `preuve`, qui doivent faire le même choix. Sinon, les hypothèses de la classe ne seraient pas celles des appuis cités,
  et V5 rejetterait la preuve.

La politique ne s'applique **ni** à `liens_pos` (n° 1 et 3 du § 1.2), **ni** aux tables, **ni** à l'énumération des
arbres. Elle n'entre pas dans la clé d'une table, n'est écrite dans aucune, et ne change aucun ordre d'énumération.
C'est la condition des propositions 2 et 4 du § 6.

### 4.3 La transmission

- **Noyau.** `satisfaire/5`, `satisfaire_lot/5` et `solutions_classees/5` acceptent l'option `preference(Nom)`, où Nom
  est enregistré dans `politique/3` ; sinon, erreur `options_invalides`. Sans l'option, la politique est `historique`.
  `resoudre/6` et `solutions_classees_/6` posent `M:preference(Nom)`, comme `M:echeance/1`.
- **`codage:coder/5`.** Il accepte et transmet `preference(Nom)`.
- **La commande.** Elle accepte `--preference NOM` (§ 5). Elle appelle `preparer_politique/3` une fois, au chargement,
  avant le premier document et hors délai.
- **La référence et l'oracle** ne reçoivent pas l'option et ne changent pas (§ 3).

### 4.4 L'extension à d'autres méthodes

L'interface est une clé par candidat. Les méthodes à venir s'y logent sans toucher au noyau. Exemples : un rang de
fréquence, une préférence sélectionnelle mesurée, un modèle de désambiguïsation hors ligne, dont les scores sont
précalculés et versionnés comme l'index. Deux extensions sont prévues :
- **`Contexte` est un terme extensible.** Une méthode contextuelle pourra recevoir une vue en lecture seule des
  assertions du document, par un champ ajouté, par exemple `ctx(LT, LQ, [document(G)])`. Les politiques ignorent les
  champs inconnus. Cet ajout est une nouvelle version de l'interface ; il ne change aucune politique existante.
- **Une politique de combinaison** (§ 7.6, v2) demanderait un second point d'appel, distinct, qui ordonne les
  combinaisons compatibles de même vecteur de coûts. Elle n'est pas dans la v1 (Q4).

Une méthode ne peut ni ajouter, ni retirer de candidats, ni changer L : l'interface ne le permet pas.

**Une méthode ne peut ranger ni les noms ni les individus** (G1, 15/12 ; § 4.1, point 6). Le noyau ne lui demande aucune
clé pour un candidat d'atome `nom(_, _)`, le seul atome d'identité (NOYAU 0.4, § 6) ; une méthode future, contextuelle
ou statistique, n'y a pas de prise, et un rang sur les individus ou les noms propres demanderait de changer le contrat
de l'interface (donc une décision de la propriétaire), non un nouvel enregistrement.

---

## 5. La configuration et le versionnage

**Le choix.** Il se fait par un réglage de la commande, `--preference historique|rang_traduction_cumule`, valable pour
tout le lot. Il n'y a pas d'option par document : un lot reste homogène et ses mesures restent comparables. Il n'y a pas
non plus de variable d'environnement : un réglage qui change la sortie se dit sur la ligne de commande. Le manifeste du
lot (`SORTIE.manifeste.json`) l'enregistre.

**La valeur par défaut** est une question pour la propriétaire (Q1, § 10). **Proposition : `historique`** tant que les
mesures du § 9 ne sont pas faites et relues.

**Le versionnage dans la sortie.** Chaque ligne porte un champ `versions.preference`. Exemple avec l'index :

```json
{"politique": "rang_traduction_cumule", "version": 1,
 "index": {"fichier": "rangs_sens.pl", "sha256": "…", "definition": 1, "code": "<Global de rangs_sens.code.empreinte>",
           "ressources": [{"nom": "wordnet30", "sha256": "…"}, {"nom": "dbnary_fr", "version": "…", "sha256": "…"}],
           "parametres": {"casse": "exacte", "pos_dbnary": {"n": ["nom", "nompr"], "v": ["verb"], "a": ["adj"], "r": ["adv"]}}}}
```

Pour `historique` : `{"politique": "historique", "version": 1, "index": null}`.
- C'est un champ facultatif du protocole 1.1, comme `versions.reglages.index_perime` (le contrôle de `valider_ligne` et
  `test_protocole.pl` à étendre). Une montée en 1.2 est à décider par l'orchestrateur.
- La version d'une politique augmente dès que change sa clé, la définition de ses données, le traitement des valeurs
  absentes ou ses départages. L'index a sa propre version de définition.

**Pas dans la preuve.** Le terme `preuve/6` ne porte pas la politique. Trois raisons :
- `docs/INTERPRETATIONS_ADMISSIBLES.md` § 5.5 : une préférence n'est jamais un fondement ;
- le vérificateur exige quatre versions exactement (l. 136) ;
- la validité d'une preuve ne dépend pas de la politique.

Pour reproduire une preuve, il faut `versions.preference`, K et la base, qui sont tous dans la ligne.

---

## 6. Les garanties

Notations. Cᵢ est la liste des candidats de Aᵢ. Une combinaison γ = (c₁, …, cₙ) est **atteignable** si chacun de ses
préfixes (c₁, …, cₖ) passe `compatibles/5` avec Hc. Le parcours ne rend que des combinaisons atteignables, et la
première dans son ordre. <ₕ est l'ordre historique, <ₚ l'ordre d'une politique p : (L, clé, H, Appui). γₕ et γₚ sont
les combinaisons rendues.

### 6.1 L'équivalence sémantique en calcul complet

> **Correction (15/12).** Les lemmes 1 et 2 et les propositions 2 et 3 de la version du 14/12 étaient faux sous la
> forme « pour toute politique qui garde L en clé primaire » : depuis INC-5 étendue (sur les appuis de nom) et INC-6
> (sur la combinaison entière), des candidats de L = 0 sans aucune hypothèse peuvent être incompatibles, et le parcours,
> qui rend la première combinaison atteignable, peut alors rendre une combinaison sous hypothèses alors qu'il en existe
> une sans hypothèse. L'étude formelle du 15/12 (note `etudes/preference/formel_classe_pref/NOTE.md` du dossier de
> données, avec ses scripts et relevés ; hors de la branche de code) a établi les énoncés corrigés ci-dessous. Ils répondent à la question de la propriétaire : INC-5 et
> INC-6 invalidaient **la preuve**, et la propriété « pour toute politique » ; ils n'invalident **pas** la propriété pour
> `rang_traduction_cumule`, dont la classe est celle de `historique` (proposition 2). L'incomplétude du parcours
> (§ 6.1 bis) est sûre et préexiste sous `historique`, sur main. Aucun invariant de sûreté n'a été modifié.

**Notations.** N : les atomes `nom(_, _)` de la sélection ; F : les autres, lexicaux (X) ou rôles. Un candidat de L = 0
est dit *nul*. V : les combinaisons atteignables qui passent INC-6 ; Z : celles de V qui sont nulles partout.

**Proposition 1 (existence).** Pour toute politique, (σ, Sel) est certifiable sous p si et seulement s'il l'est sous
historique.

*Preuve.*
- Les listes Cᵢ ont les mêmes éléments sous p et sous h : seul leur ordre change.
- L'ensemble des combinaisons atteignables ne dépend que des éléments des Cᵢ et de l'ordre des atomes, qui ne change
  pas.
- Le parcours en profondeur, sous `once/1`, réussit si et seulement si cet ensemble est non vide.

Cette preuve n'utilise pas la monotonie des incompatibilités. ∎

**Lemme 1 (les candidats nuls).**
- Un candidat nul d'un atome lexical est une couverture R1, d'exhaustivité certaine et sans hypothèse de connaissance.
  Tous les témoins S0 ∈ Sane(O) de son occurrence O donnent un candidat nul du même atome (re-témoignage).
  Sane(O) = {S0 ∈ Sens(W) : `lecture_possible`} ne dépend que de l'assertion O reformée avec son mot (`base/3`) : il est
  le même pour tous les atomes qui citent O.
- Un candidat nul d'un atome `nom` est une `designation/3` R1 sous exhaustivité certaine, à chaînes certaines.
- Un candidat nul de rôle est un `egal` sans négation possible de son événement.
- Aucune prémisse d'un candidat nul n'est niée de façon certaine sous aucun ensemble P de faits promus. Une négation
  certaine sous P est déjà une négation, certaine ou possible, sous ∅, qui écarterait le candidat ou lui ajouterait une
  hypothèse.

**Lemme 2 (factorisation).** Si Hc = [], une combinaison nulle est dans V si et seulement si :
- ses candidats lexicaux satisfont INC-1 ;
- ses candidats de nom satisfont INC-5 (étendue) et INC-6.

INC-3, INC-4 et INC-5 (sur les hypothèses) sont muettes. Donc Z = Z_F × Z_N, et Z_F n'est pas vide si et seulement si
chaque atome de F a un candidat nul.

**Lemme 3 (monotonie et inertie).** INC-1 à INC-5 (étendue comprise) sont croissantes dans les appuis et les
hypothèses de la combinaison. INC-6 ne lit que les candidats de nom. Un candidat nul hors `nom` n'ajoute aucune
contrainte, sauf INC-1.

**Lemme 4 (découplage).** Après un préfixe nul prolongeable dans Z, le fait qu'un candidat d'un atome `nom` se
prolonge dans V ne dépend que de la partie `nom` du préfixe.

**Proposition 2 (classe).** Soient deux politiques qui gardent L en clé primaire et rangent de la même façon les
candidats de chaque atome `nom`. Alors elles rendent la même classe pour chaque solution certifiable. En particulier,
c'est le cas de toute politique dont la clé est constante sur les candidats d'atomes `nom`, comme
`rang_traduction_cumule`, qui y rend `r(0,0)` : elle rend la classe de `historique`. De plus, la classe est vraie si
et seulement si les trois conditions suivantes tiennent :
- Hc = [] ;
- chaque atome hors `nom` a un candidat nul ;
- le parcours réduit aux atomes `nom` rend une combinaison nulle.

*Preuve* : par récurrence sur les atomes (théorème 1 de la note formelle). Les deux parcours restent prolongeables dans
Z, avec la même partie `nom`, tant qu'ils ne quittent pas Z (lemmes 1, 2 et 4) ; ils en sortent ensemble. ∎

**Proposition 2 bis (limite).** *(Depuis le 15/12 elle ne vaut plus que pour un noyau sans G1 : sous G1, aucune politique ne
peut varier sur les candidats d'un atome `nom`. Le contre-exemple reste un fait sur `historique` et sur l'ancien contrat.)*
Pour une politique dont la clé varie sur les candidats d'un atome `nom`, la proposition
2 est fausse. Contre-exemple exécutable (`ce_incompletude.pl`) : un atome `type` et deux atomes `nom` ; la politique de
test « préfère n2 » rend `etablie` là où `historique` et `rang_traduction_cumule` rendent `etablie_sous_hypotheses`,
toutes les preuves étant acceptées par le vérificateur.

**Proposition 3 (statuts en calcul complet).** Sous `budget(inf)` et sans échéance, `satisfaire/5` rend le même statut,
et `solutions_classees/5` la même projection {(σ, classe)} et les mêmes `Cmin`, `NCmin` et `Fmin`, sous toute politique
qui garde L en clé primaire et range les candidats des atomes `nom` dans l'ordre historique, donc sous
`rang_traduction_cumule`.

*Preuve.*
- Les arbres et la valeur de Belnap n'appellent pas `candidats_d_atome`.
- L'ensemble des `cert` est fixé, à ses hypothèses près, par les propositions 1 et 2.
- `NCmin` ne lit que les σ des `cert`.
- Le tableau des statuts ne lit que l'existence d'une `cert` vraie et d'une `cert`. ∎

Sous budget seul, la proposition 5 donne le même résultat.

**La garantie imposée depuis le 15/12 : G1, par l'interface (décision F-26 (b) de la propriétaire ; § 12.3).** Le noyau ne
demande aucune clé de préférence pour un candidat d'atome `nom(_, _)` : leur ordre est toujours l'ordre historique
(`msort` des candidats), quelle que soit la politique (§ 4.1, point 6). La condition des propositions 2 et 3 (la
politique range les candidats des atomes `nom` dans l'ordre historique) est donc vraie **pour toute politique**, de
production ou non, par construction ; la proposition 2 bis (limite) ne s'applique plus à aucune politique admise par
l'interface. G3 reste un **contrôle supplémentaire** : la clé de `rang_traduction_cumule` est constante sur des
candidats de nom et ne dépend que de `lien_lexical/3` (tests `cl_g3`), et le test `pref_g1` vérifie que la politique
n'est jamais appelée sur un nom.

**Ancien texte, conservé (remplacé le 15/12 par G1) : G3, par les tests.** La condition exacte des propositions
2 et 3 est que la politique range les candidats des atomes `nom` dans l'ordre historique. Elle est garantie pour les
politiques de production par des tests : la clé de `rang_traduction_cumule` est constante sur des candidats de nom
générés, et ne dépend que de `lien_lexical/3` (contrôle statique). Une politique future qui rangerait des noms ou des
individus (§ 4.4) sortirait du domaine des propositions 2 et 3 et devrait être requalifiée. Deux options plus fortes
sont portées au bilan comme arbitrages de la propriétaire : G1 (le noyau ne demande aucune clé pour un candidat
d'atome `nom` ; restreint le contrat de l'interface) et le changement du parcours (§ 6.1 bis). *(G1 a été décidée le
15/12 : voir le paragraphe qui précède ; le changement du parcours reste ouvert.)*

#### 6.1 bis L'incomplétude de la première combinaison

Le critère de NOYAU, § 4.3 (la première combinaison admissible dans l'ordre lexicographique des atomes) n'est pas
complet pour la classe depuis INC-5 étendue et INC-6. Le parcours prend, pour chaque atome dans l'ordre de la
sélection, le premier candidat qui a une complétion ; ce n'est le minimum ni du vecteur des L, ni de leur somme, ni du
nombre d'hypothèses. Avec au moins deux atomes `nom` couplés par INC-5 étendue ou INC-6, et un candidat avec
hypothèse qui échappe au conflit (typiquement `designation_par_cle`), il peut rendre `sous_hypotheses` alors qu'une
combinaison sans hypothèse existe.

- **L'écart est sûr.** La preuve rendue est toujours valide et acceptée par le vérificateur ; la classe `vraie` n'est
  rendue que pour une preuve sans hypothèse. Jamais une preuve fausse, jamais une conclusion plus forte que sa preuve.
- **Ce qui en dépend :** la classe des certifications, le statut (`etablie` contre `etablie_sous_hypotheses`) et, au
  codage, `etabli` contre `conditionnel`. Sous `historique`, le statut dépend de l'ordre des identifiants des
  occurrences de noms : échanger les identifiants n1 et n2 fait passer un cas de « sous hypothèses » à `etablie`
  (`ce_renommage.pl`).
- **Ce qui n'en dépend pas :** la négation (valeurs de Belnap, réfutations, contradictions), l'existence des
  certifications, `NCmin` et le budget.
- **La référence et l'oracle 0.4** (mode « premier ») appliquent le même critère que le moteur : ils s'accordent avec
  lui. La mesure `ecart_choix` (premier contre min) ne voit pas ce motif ; son générateur ne produit pas deux atomes
  `nom` couplés avec un candidat qui échappe à INC-5 (relancée sur 1 434 cas de tranche 2 : 0 écart).
- **Rendre le parcours complet** (critère A, « deux phases » : la première combinaison sans hypothèse s'il en existe,
  sinon la première combinaison) changerait `historique` sur ces seuls cas, au prix d'au plus deux fois le parcours
  exhaustif actuel, et demanderait la même modification de la référence et de l'oracle. C'est un arbitrage de la
  propriétaire, porté au bilan.
- **Fréquence mesurée (15/12).** 0 cas incomplet sur 13 415 cas exécutables sans K Iconclass (oracle de tranche 2, trois
  graines, dont 1 404 certifications à au moins deux noms ; harnais ; générateur), avec la vérification exacte de
  l'existence d'une combinaison sans hypothèse (contrôle positif : 1 cas sur `ce_incompletude`). La fréquence sur les
  bancs de développement réels, qui demandent K Iconclass, n'est **pas** mesurée. Le générateur dédié des tests (T3a)
  atteint le motif : 5 incomplétudes de `historique` sur 150 cas.
- **Le test de la clé de rôle est vide** : un atome `role` n'a qu'un candidat par σ (lien `egal`) ; aucun cas réel n'en a
  deux. La politique adverse à clé de rôle de T3a ne départage donc rien.

**Proposition 4 (ce qui n'est pas invariant).** Les hypothèses `Hs` d'une solution sous hypothèses, ses témoins, ses
appuis et son nombre total d'hypothèses dépendent de la politique, et, sous historique, des identifiants (constat 1).
Sous `historique` même, le statut dépend de l'ordre des identifiants des occurrences de noms (§ 6.1 bis), et pas
seulement les hypothèses.

Le nombre total d'hypothèses peut monter ou descendre. Les natures aussi peuvent changer, par exemple une
`connaissance_contestee` qui apparaît ou disparaît. L'ordre des preuves rendues change avec leur contenu.

**Contrôles exécutés** (`invariance_72_cas.txt`). Le rangement de `candidats_d_atome/5` a été remplacé, **en mémoire**,
par quatre départages adverses à L fixé : l'ordre inverse, et trois hachages. Sur les 72 cas de tranche 1 du harnais :
- statuts et projections identiques, 72/72 pour chaque départage ;
- aucune preuve rejetée.

Le même remplacement, sur le contre-exemple, fait passer kA de 3 à 2 hypothèses et kB de 2 à 3
(`controle_jouet.txt`) : le remplacement agit bien.

#### 6.1 ter La minimisation est locale, non globale (15/12, décision F-19 (a), provisoire)

**La décision.** Le 15/12, la propriétaire a retenu l'option (a) de Q2 (§ 10), **à titre provisoire** : le coût qui ne
doit pas changer est le coût par candidat, L en clé primaire. Registre : `docs/REGISTRE_DECISIONS.md`, F-19. Options
et motifs : `docs/BILAN_NOYAU_0_4.md`, § 4.F, F-19 et F-20. La décision demande deux choses : documenter que la
minimisation actuelle est **locale et non globale**, avec les variations du nombre total d'hypothèses observées dans
M3 ; et n'introduire **aucun second parcours coûteux** sans une démonstration de son intérêt scientifique ou
opérationnel. Cette sous-section fait la première, et enregistre la seconde.

**L'énoncé exact.** On reprend les notations du § 6.1 : Cᵢ, les candidats de l'atome Aᵢ ; V, les combinaisons
atteignables qui passent INC-6. ≺ᵢ est l'ordre de Cᵢ : (L, clé de la politique, H, Appui-Atome de la clé) sous une
politique autre que `historique`, pour tout atome Aᵢ (sur la branche principale : l'interface demande la clé même pour les
atomes `nom` ; après G1 (F-26, PR #45, fusionnée le 16/12), pour tout atome hors `nom`), et (L, H, Appui) sinon, ce qui est le
cas de `historique`. Le dernier départage est le couple `Appui-Atome` de la clé, non l'appui seul ; c'est sans effet hors
des atomes `nom` à plusieurs clés. Le parcours rend γ* = (c*₁, …, c*ₙ), défini
atome par atome dans l'ordre de la sélection :

> c*ₖ est le plus petit candidat de Cₖ, pour ≺ₖ, tel qu'une combinaison de V prolonge (c*₁, …, c*ₖ₋₁, c*ₖ).

γ* est donc le minimum lexicographique de V pour la suite des ordres ≺₁, …, ≺ₙ.

- **Ce qui est minimisé, localement.** Le préfixe (c*₁, …, c*ₖ₋₁) une fois fixé, L(c*ₖ) est minimal parmi les candidats
  de Aₖ qui ont une complétion. C'est le seul critère de coût que le noyau applique.
- **Ce qui ne l'est pas.** Soit Hs = Hc ∪ ⋃ H(c*ᵢ), triées sans doublon. γ* ne minimise sur V ni |Hs|, ni la somme des
  L, ni le vecteur (L(c₁), …, L(cₙ)) dans l'ordre lexicographique. Le contre-exemple du constat 1 (§ 1.1) le montre
  pour les trois. Dans kA, γ* prend s1 pour les deux atomes : vecteur (1, 2), somme 3, |Hs| = 3. Or la combinaison qui
  prend s2 pour les deux est dans V : vecteur (1, 1), somme 2, |Hs| = 2, et le vérificateur l'accepte.
- **Ce qui en dépend.** |Hs|, les natures des hypothèses, les témoins et les appuis de la preuve rendue dépendent des
  identifiants (renommage de kA en kB, § 1.1) et de la politique (proposition 4).
- **Ce qui n'en dépend pas.** La valeur de Belnap, les réfutations et les contradictions n'appellent pas le choix des
  candidats. L'existence d'une certification ne dépend pas de l'ordre (proposition 1). En calcul complet, le statut et la
  classe ne changent pas d'une politique à l'autre **dans le domaine des propositions 2 et 3** (L en clé primaire, et
  candidats des atomes `nom` rangés dans l'ordre historique ; sur la branche principale, ce domaine n'est garanti que
  par les tests de G3, et G1, depuis la fusion de la PR #45 le 16/12, le garantit structurellement). Hors de ce domaine, la
  proposition 2 bis donne un contre-exemple. L'incomplétude de la
  classe sous `historique` (§ 6.1 bis) est une question distincte, tranchée à part (F-26 : critère A non implémenté,
  fréquence à mesurer d'abord). Le présent constat porte sur le nombre d'hypothèses d'une solution sous hypothèses.

**Les variations observées dans M3 (15/12).** Source : bilan, F-20, « Constat 1 confirmé ». M3 compare deux minima
locaux, ceux de `historique` (H) et de `rang_traduction_cumule` (R), solution par solution :

| langue | solutions dont \|Hs\| change | hausses | baisses | natures différentes (en production) |
|---|---|---|---|---|
| fr | 59 | 19 | 40 | 59 |
| en | 12 | 7 | 5 | 13 |

- Le bilan ne donne pas trois éléments : le nombre de solutions comparées, le régime (calcul complet ou production) des
  comptes de |Hs|, et le sens explicite de la comparaison (la lecture attendue est une hausse sous R par rapport à H ; supposition non vérifiée).
  Ils ne sont pas disponibles dans le dépôt. Les chiffres du tableau viennent du bilan (F-20), non du fichier
  `…/mesure_preference_c5f8ca7/RESULTATS.md`, que le bilan cite sous `/home/user/donnees/bancs_phase1/v3/` : ce fichier
  est absent de l'environnement et de la branche de données (perdu ; bilan, « Constat de conservation », et vérification
  du 15/12), donc non relisible.
- Ces écarts ne disent pas à quelle distance chaque politique est du minimum global : ni H ni R ne le calcule, et M3 ne
  le mesure pas.
- Ils ne touchent aucun statut : en calcul complet, la condition dure est tenue (bilan, F-20 ; § 9, M2) pour les deux
  politiques comparées, qui sont dans le domaine des propositions 2 et 3.
- Le bilan recommandait (a), et la garde de coût (b) « seulement si M3 montre des hausses de |Hs| ». M3 en montre
  (19 en fr, 7 en en). La propriétaire a retenu (a), à titre provisoire.

**Pas de second parcours coûteux sans intérêt démontré (F-19).** Trois dispositifs demandent un second parcours par
solution, ou une énumération : la garde de coût de Q2 (b), la v2 « de combinaison » du cumul (§ 7.6, Q4) et le critère A
du § 6.1 bis (au plus deux fois le parcours exhaustif actuel). Aucun n'est introduit sans une démonstration de son
intérêt scientifique ou opérationnel. Le critère A relève en outre de F-26, qui dit de ne pas l'implémenter. Une
minimisation globale (de |Hs|, de la somme ou du vecteur des L) demanderait de comparer les combinaisons de V au lieu
de s'arrêter à la première. Elle changerait la minimisation elle-même, ce que la condition du 14/12 exclut (§ 10, Q2).
L restant la clé primaire, la décision ne change ni le code, ni la référence, ni l'oracle.

### 6.2 L'équivalence sous budget (sans échéance)

**Proposition 5.** Sous `budget(N)`, sans échéance, la suite des appels à `compter/1` est la même sous toute politique.
La date d'épuisement est donc la même, la projection des `cert` trouvées avant elle aussi, et le statut aussi, règle
D32 comprise.

*Preuve.*
- `compter/1` n'est appelé que par `appui/6` (l. 554).
- Dans la certification, le seul appel à `appui/6` est `\+ appui(K, M, Ai, neg, _, _)` (l. 898). Il vient avant le
  rangement, dans l'ordre fixe des atomes.
- `appui_sain/4`, `hypotheses_d_appui/5`, `compatibles/5` (INC-3 par `appui_/7`, INC-4 par `appui_p/8`) et
  `classe_neg/8` n'appellent que des prédicats non comptés.
- La clé de politique n'appelle rien du noyau (contrat, point 3).
- Les arbres, la valeur, les contradictions et les réfutations ne dépendent pas de la politique. ∎

Cette proposition tient **si et seulement si** la politique n'est appliquée qu'au rangement des candidats. Appliquée à
`liens_pos`, elle changerait l'ordre d'énumération des appuis, donc la date d'épuisement : c'est exclu au § 4.2.

### 6.3 L'équivalence opérationnelle sous délai : non garantie

Sous une échéance (le délai doux de la commande) ou une garde dure, le résultat dépend du temps. L'affirmation « les
statuts ne changent pas par construction » est **fausse** dans ce régime. Les effets possibles :

| effet | mécanisme | conséquence possible |
|---|---|---|
| E1. le temps du parcours conjoint | un autre ordre explore un autre nombre de préfixes avant la première combinaison compatible ; `choix_conjoint` n'appelle pas `compter/1` et n'est donc pas interruptible par l'échéance | un document passe (ou ne passe plus) la garde dure : erreur `delai_depasse`, sans code |
| E2. le coût de la clé | une recherche dans l'index par candidat (indexation sur le premier argument : temps constant attendu) | un faible surcoût, à mesurer |
| E3. le chargement de l'index | lecture du `.qlf` au démarrage, mémoire | temps de chargement, empreinte mémoire |
| E4. l'échéance du noyau | les instants des appels à `compter/1` changent (E1, E2) | une requête interrompue à un autre point : `incomplet` contre `etablie`, ou l'inverse ; d'autres `preuves_avant_interruption` |
| E5. la vérification | d'autres preuves, dans un autre ordre (n° 12, 20) ; la vérification n'est plus commencée après l'échéance | d'autres preuves `non_verifie`, `verification_sautee` ; un code `conditionnel` qui devient `incomplet` (via `rejete_par_le_verificateur` puis `reclasser/3`), ou l'inverse |
| E6. les tables et le mémo | aucun : la politique n'y écrit pas et n'entre dans aucune clé ; le mémo des verdicts est indexé par l'empreinte de la preuve (de nouvelles preuves, de nouvelles entrées) | — |
| E7. le nombre de preuves | inchangé : une par substitution certifiée | « la première preuve » (ordre standard) change de contenu |
| E8. la passe des dérivations | les dérivations citées dépendent des appuis cités | autre détail ; jamais demandée par la commande |

Un document que ni le délai ni la garde n'interrompent sous aucune des deux politiques a les mêmes statuts (propositions
3 et 5). Pour les autres, la mesure (§ 9, M5) compte les écarts et en garde la liste.

### 6.4 Les sept garanties de la propriétaire

Chacune est énoncée pour la conception du § 4 : une clé par candidat, L en clé primaire posé par le noyau, un seul
point d'appel.

1. **Ne jamais transformer une conclusion conditionnelle en inconditionnelle.**
   - *Ancien texte, remplacé le 15/12 par G1 :* « C'est la proposition 2, pour toute politique admise : une politique
     admise range les candidats des atomes `nom` dans l'ordre historique (garantie G3 du § 6.1, contrôlée par les tests
     pour `rang_traduction_cumule`), et sa classe `vraie` est alors celle de `historique`. La proposition 3 en tire la
     même chose pour le statut `etablie` contre `etablie_sous_hypotheses`. Une politique qui rangerait les noms n'est
     pas admise sans requalification (proposition 2 bis). Sous délai, une requête peut être interrompue autrement (E4).
     Mais la règle D32 (§ 3.4 (c) de NOYAU 0.4) ne rend `etablie` que pour une solution vraie, entièrement certifiée,
     sous toute politique. »
   - *Texte nouveau (15/12) :* C'est la proposition 2, pour toute politique : le noyau range les candidats des atomes `nom` dans l'ordre historique, sans consulter la politique
     (garantie G1 du § 6.1, dans le contrat de l'interface ; G3, contrôlée par les tests pour `rang_traduction_cumule`,
     reste un contrôle supplémentaire), et sa classe `vraie` est alors celle de `historique`. La proposition 3 en tire la même chose pour le statut `etablie` contre
     `etablie_sous_hypotheses`. Une politique ne peut plus ranger les noms (G1) : l'interface ne le permet pas
     (proposition 2 bis). Sous délai, une requête peut être interrompue autrement (E4). Mais la règle D32 (§ 3.4 (c)
     de NOYAU 0.4) ne rend `etablie` que pour une solution vraie, entièrement certifiée, sous toute politique.
2. **Ne jamais supprimer une hypothèse nécessaire.**
   - Les hypothèses d'une preuve sont exactement celles qu'exigent ses appuis cités (`hypotheses_d_appui/5`). V5 les
     recalcule et exige l'égalité. La politique ne touche pas à ce calcul.
   - Une hypothèse qui disparaît en changeant de témoin (le `connaissance(sous(s1,t2))` du constat 1) appartenait à
     l'autre témoin. Elle n'est pas nécessaire à la preuve rendue.
   - Une hypothèse commune à tous les témoins admissibles est dans toute preuve. Exemples : `sens_suppose`, les
     négations possibles, les hypothèses de connaissance d'une couverture.
3. **Ne jamais rendre admissible une preuve invalide.**
   - La politique ne crée aucun candidat : l'interface ne rend qu'une clé.
   - Toute combinaison rendue passe `compatibles/5` à chaque préfixe.
   - Le vérificateur, inchangé, contrôle chaque preuve sans rien savoir de la politique.
4. **Ne jamais autoriser des hypothèses incompatibles.** `compatibles/5` (INC-1 à INC-4, Hc compris) s'applique à
   chaque préfixe, dans tout ordre (proposition 1). V6 le recontrôle.
5. **Ne jamais modifier la sémantique de la négation.** La politique n'est appelée qu'après le filtrage par
   `appui_sain/4`. Elle n'est appelée ni par `appui_core` négatif, ni par `classe_neg/8`, `valeur/5`, `conteste/4` ou
   `lecture_possible/4`. Les valeurs de Belnap, les réfutations et les contradictions ne la voient pas.
6. **Ne jamais modifier les conditions de certification.**
   - Ce qui est certifiable ne change pas (proposition 1). La classe ne change pas pour toute politique admise
     (proposition 2).
   - Le budget non plus (proposition 5).
   - Le vérificateur et D32 sont inchangés.
   - Ce qui change, c'est **quelle** preuve atteste une solution : ses témoins et ses hypothèses (proposition 4).
7. **Ne jamais écarter définitivement une interprétation seulement parce que son rang est défavorable.**
   - Aucun candidat n'est retiré de Cᵢ.
   - Chaque substitution certifiée a sa preuve, comme sous historique, qui ne rend lui aussi qu'un témoin par
     substitution.
   - Le rang n'est lu que par `cle_candidat/4`, et `cle_candidat/4` n'est appelée qu'en ce point (test statique T8). Il
     ne sert à aucun filtre, ni dans le codage, ni dans l'index des requêtes candidates, ni dans la présentation.
   - Rien n'est mémorisé du choix : une autre politique, ou `historique`, retrouve tout autre témoin admissible.
   - Le § 4.4 de `INTERPRETATIONS_ADMISSIBLES.md` demande que « les concurrentes [soient] rapportées ». La v1 n'ajoute
     pas ce rapport ; la question est Q5.

**Une garantie demande un contrôle externe : le vérificateur doit accepter toute combinaison compatible.** Le statut
du **codage** (`conditionnel`, `etabli`) exige que le vérificateur accepte chaque preuve. Une politique produira des
combinaisons que le noyau n'a jamais rendues jusqu'ici. Si le vérificateur en rejetait une, ce serait une divergence
latente entre le moteur et le vérificateur, et non un effet de la politique. Le cas relèverait de l'escalade. Le test T6
la cherche : il vérifie **toutes** les combinaisons compatibles, pas seulement la combinaison rendue.

**Aucune des sept garanties n'exige plus qu'un départage pur.** Il n'y a pas d'escalade sur ce point.

---

## 7. La baseline et la première politique

### 7.1 `historique`, version 1

C'est l'ordre actuel : `msort` de `(L-H)-Appui`, la première combinaison compatible. Sous `historique`, le noyau exécute
**le code actuel, inchangé** (§ 4.2, première branche). Il n'y a pas d'appel de clé, pas d'index, pas de chargement.

Est identique, bit pour bit, à la sortie de 6c9eadb :
- chaque résultat du noyau : statut, éléments, `preuve/6` ;
- chaque ligne de la commande, au champ `versions.preference` près ;
- le manifeste.

Le test T1 le contrôle. Sous `historique`, l'index n'est ni lu ni contrôlé : son absence n'est pas une erreur.

### 7.2 `rang_traduction_cumule`, version 1 : la clé

Pour un candidat `candidat(Ai, appui(_, _, _, Lien), _, _)` :
- si le lien est lexical (`couverture(W, S0, _)` ou `chemin(W, [S0|_])`), et Cat la catégorie de l'atome
  (`categorie/3`), alors la clé vaut `r(0, R)` si l'index donne `rang_sens(LT, Cat, W, S0, R, _)`, et `r(1, 0)` sinon ;
- si le lien n'est pas lexical (`cle`, `alias`, `egal`), la clé vaut `r(0, 0)`. Elle est sans effet : tous les
  candidats d'un tel atome sont non lexicaux.

Les témoins d'une couverture sont rangés comme ceux d'un chemin. Tous les S0 d'une couverture ont le même L, et ce
choix ne change rien à la conclusion. Il fixe le témoin affiché et, par INC-1, celui des autres liens de l'occurrence
(Q8).

### 7.3 La signification exacte du rang

**Français** : `rang_trad(W, Cat, S)`.
- C'est le plus petit **numéro de sens WordNet 3.0** (`index.sense`, champ `sense_number`) d'un lemme anglais e tel que :
  1. e est une traduction de W dans DBnary-fr : une `dbnary:Translation` de `targetLanguage` `lexvo:eng`, rattachée à
     une entrée française d'étiquette W, de partie du discours dans `pos_dbnary(Cat)` ;
  2. e est un lemme du synset S, en correspondance **exacte, casse comprise**, après remplacement de « _ » par une
     espace.
- S'il n'y a aucun tel e, le rang est absent.
- Les blancs de bord de la forme de traduction e (tout caractère Unicode White_Space, dont l'espace insécable U+00A0) sont rognés avant
  l'appariement aux lemmes ; ses blancs intérieurs sont gardés, et une forme de blancs seuls n'apparie rien.
- Exemple : « tombe » traduit par « tomb », lemme de 103455033 de numéro 1, donne le rang 1. « angel » ne correspond pas
  au lemme « Angel » de la chute d'eau, d'où un rang absent.

**Anglais** : `rang(W, Cat, S)`.
- C'est le numéro de sens de W lui-même dans S (`index.sense` ; les clés de WordNet sont en minuscules, donc la
  correspondance ignore la casse).
- Il est absent si W n'est pas un lemme de S.

**Ce que le rang dit.**
- Le numéro de sens ordonne les sens d'un lemme anglais par compte d'annotation décroissant dans SemCor (`tag_cnt`).
- Les sens jamais annotés (`tag_cnt` = 0) suivent l'ordre du lexicographe.
- Le rang 1 désigne donc **le sens le plus annoté de la traduction anglaise** (ou du mot anglais), dans un corpus
  d'anglais américain du milieu du XXe siècle.

**Ce qu'il ne dit pas.**
- Ce n'est **pas** la fréquence du sens du mot français.
- Ce n'est **pas** une probabilité, ni une mesure de pertinence contextuelle ou iconographique.
- Ce n'est **pas** une plausibilité. `INTERPRETATIONS_ADMISSIBLES.md` § 4.3 : « La fréquence et le premier sens »
  n'est pas une exclusion.

### 7.4 Les différences entre langues

| | fr | en |
|---|---|---|
| ressources | DBnary-fr (traductions) et WordNet 3.0 | WordNet 3.0 seul |
| ce qui est rangé | le sens de la **traduction** dans le synset | le sens du **mot lui-même** |
| casse | exacte (fixée par l'étude) | ignorée (clés minuscules de WordNet) |
| absences attendues | fréquentes : sens fondés par WOLF seul sans traduction alignée ; verbes et adjectifs moins traduits ; nœuds hors WordNet (`ouvert(…)`, `aat:…`) ; replis `mot(L, W)` | rares : nœuds hors WordNet et replis |
| effet mesuré (étude) | 19 conclusions sur 19 changent de témoin | 0 sur 31 |

Les rangs des deux langues ne sont **pas comparables entre eux**. La politique ne compare que les candidats d'un même
atome, qui ont la même langue LT, et le cumul se rapporte par langue. Pour une autre langue, aucun rang : la politique
s'y réduit à l'ordre historique, et la sortie le dit (§ 7.7).

### 7.5 Les sens sans rang, les égalités, les données manquantes

- **Un sens sans rang** a la clé `r(1, 0)`. Il vient après les sens rangés de même L, et reste candidat : il est retenu
  dès qu'aucun sens rangé de même coût n'a de complétion compatible. **L'absence de rang n'est jamais un indice
  d'invalidité** : elle ne retire rien, ne change pas L et ne compte nulle part ailleurs. Le choix de la placer en
  dernier est une préférence, donc une décision (Q3).
- **Des rangs égaux**, par exemple deux sens de rang 1, sont départagés par l'ordre historique, c'est-à-dire par
  l'ordre standard des hypothèses puis de l'appui, donc par les identifiants. Ce résidu d'arbitraire est déclaré et
  compté (§ 9, M3).
- **Les données manquantes** se distinguent ainsi :
  - pas d'entrée pour (L, Cat, W, S0) : sens sans rang ;
  - index absent, illisible ou périmé (§ 7.7) **alors que la politique le demande** : erreur au démarrage, code 2. On ne
    se replie jamais sur `historique` ;
  - langue sans index : sens sans rang, et la sortie le compte.

### 7.6 Le cumul

**Le cumul rapporté** d'une preuve est le couple (u, Σ), comparé dans l'ordre lexicographique :
- les termes portent sur les occurrences **dépendantes du sens** de la preuve, c'est-à-dire celles qui ont au moins un
  lien `chemin` ;
- chaque occurrence compte une fois (INC-1 : un seul témoin) ;
- u est le nombre de témoins sans rang, Σ la somme des rangs des autres ;
- les occurrences en couverture seule n'y entrent pas : leur témoin ne porte pas la conclusion.

Ce couple remplace la convention de l'étude, qui comptait 99 pour un rang absent.

**Ce que la v1 minimise.** La sélection reste le parcours du noyau. Elle rend donc le minimum **lexicographique**, atome
par atome dans l'ordre de Sel, de (L, clé). Ce n'est pas, en général, le minimum de (u, Σ).

**Proposition 6.** Supposons qu'aucune incompatibilité ne lie les choix de deux atomes : pas d'occurrence dépendante du
sens citée par deux atomes, ni d'interaction INC-2 à INC-4. Alors chaque occurrence reçoit, dans son groupe de coût
minimal, le témoin de plus petite clé. Le cumul (u, Σ) est alors minimal parmi les combinaisons de même vecteur de
coûts.

*Preuve.*
- Sans lien entre atomes, le parcours ne revient jamais en arrière : chaque atome prend son premier candidat.
- Chaque terme de (u, Σ) est minimisé séparément. Minimiser (uₒ, rₒ) sur chaque occurrence minimise la somme dans
  l'ordre lexicographique. ∎

Dans les 19 conclusions françaises, l'hypothèse sur les occurrences partagées est vérifiée (§ 2.4). Hors de ce cas, la
v1 est un départage local et le nom « cumulé » désigne la mesure rapportée. Une v2 « de combinaison », qui minimiserait
(u, Σ) parmi les combinaisons compatibles de même vecteur de coûts que celui de la v1, demanderait une énumération et un
second point d'appel (Q4).

### 7.7 L'index des rangs : construction, provenance, fraîcheur

**Le produit.** `BASE/rangs_sens.pl` et son `.qlf`. Il contient :
- des faits `rang_sens(Langue, Cat, Mot, Noeud, Rang, Base)`, où Base vaut `trad(E)` (fr : le lemme anglais qui
  réalise le minimum) ou `lemme` (en) ;
- un en-tête `index_rangs(definition(1), parametres([…]), ressources([…]), convention_noeuds(wn30_pos_offset),
  couverture([…]))`.

Le champ `couverture` donne, par langue et par catégorie, le nombre d'entrées. Il est informatif : c'est une mesure,
pas un critère.

**Indépendant de K.** L'index est fait des ressources seules, sur tout le vocabulaire qu'elles couvrent :
- **Mot** est formé par **la même fonction** que le mot de `sens/4` dans le constructeur de K (le prédicat du
  constructeur est appelé, pas recopié) ;
- **Noeud** suit la convention de K pour les synsets de WordNet 3.0 (préfixe de catégorie et décalage). La commande
  refuse un index dont la convention n'est pas celle du K chargé ;
- la couverture des sens du K effectivement chargé est une mesure (§ 9, M0), pas une dépendance.

L'option d'un index lié à K est examinée à la question Q7.

**Le constructeur, en Prolog.** `outils/preference/construire_rangs.pl` réutilise les lecteurs existants :
- `oedipamaas/k/importer_dbnary.pl`, qui lit déjà les traductions fr→en en flux ;
- `oedipamaas/k/importer_wordnet.pl`, ou une lecture d'`index.sense` à ajouter au même module.

Il n'y a donc **aucune justification Python à écrire**. Si l'implémenteur jugeait Python nécessaire, la justification
écrite et l'accord de l'orchestrateur précéderaient le code (`docs/ARCHITECTURE_LANGAGES.md`, § 5). Le départage dans le
moteur reste en Prolog.

**La provenance et la fraîcheur.**
- **L'empreinte.** Le constructeur écrit `BASE/rangs_sens.code.empreinte` (`code_produit/7`, `empreinte_code.pl`) : le
  sha256 du produit, des sources du dépôt chargées et des entrées de la base. Les paramètres y sont : casse, `pos_dbnary`,
  normalisation, version de la définition. La casse `exacte` porte sur la forme anglaise de la traduction dont les blancs de bord
  (Unicode White_Space) ont été rognés avant l'appariement aux lemmes (§ 7.3).
- **Les ressources.** Leur identité (nom, version ou date du dump, sha256 des fichiers lus) est dans l'en-tête et dans
  les paramètres de l'empreinte. Ces ressources sont hors de la base.
- **Le contrôle au chargement.** `preparer_politique/3` appelle `empreinte_code:controler_produit/4` pour
  `rangs_sens` : il compare le code du dépôt et le produit. S'il est périmé, il lève `index_perime([rangs_sens-Raison],
  Texte)` (code 2), avec la commande de reconstruction. La dérogation `OEDIPAMAAS_INDEX_PERIME=accepter` reste la seule,
  et elle est marquée dans la sortie.
- **Le contrôle des ressources.** Le sha256 des ressources n'est pas recalculé à chaque lancement : les ressources ne
  sont pas distribuées avec la base. Il l'est à la construction et dans la CI, contre le manifeste des ressources
  (`outils/ressources/manifeste.py`).
- **La chaîne des requêtes.** L'index est un produit **à part** : sous `historique`, il n'est ni chargé ni contrôlé.
  La chaîne `libelles_lus → definitions_index → requetes_index` est inchangée.

### 7.8 Les biais des ressources

Ce que le rang favorise ou défavorise. Chaque point est à mesurer (§ 9), aucun n'est corrigé dans la v1.
1. **SemCor** : l'anglais américain, de genres généraux, des années 1960. Les sens religieux, mythologiques,
   héraldiques et iconographiques y sont rares. « crown » et « cloak » ont un premier sens qui n'est pas celui d'une
   scène (`INTERPRETATIONS_ADMISSIBLES.md` § 4.3).
2. **`tag_cnt` = 0** : au-delà des sens annotés, le numéro suit l'ordre du lexicographe. Il est presque arbitraire.
   L'index garde `tag_cnt` pour la mesure.
3. **Le rang de la traduction n'est pas celui du mot français.** « grâce » et « charge » prennent l'ordre des sens de
   leurs traductions anglaises.
4. **DBnary** :
   - les traductions sont souvent attachées à l'entrée et non au sens ;
   - sa couverture est inégale (les noms bien mieux que les verbes et les adjectifs) ;
   - des traductions manquent ou sont fautives.
5. **WOLF** : un sens fondé par WOLF seul, sans traduction DBnary alignée, est sans rang, donc défavorisé. L'étude
   montre que ce n'est pas un bon indice d'absurdité : 19 des 28 sens jugés absurdes ont les deux provenances.
6. **La casse et les noms propres** : « Angel » (la chute d'eau) contre « angel ». La correspondance exacte évite ce cas
   en français, mais elle écarte aussi des traductions légitimes à majuscule.
7. **Les expressions polylexicales** et les formes fléchies, qui sont mal traduites ou mal alignées.
8. **La granularité de WordNet** : des sens très proches ont des rangs différents, et un départage entre eux n'a pas de
   portée sémantique.

---

## 8. Le plan de tests

Les tests viennent de ce document. Ils sont écrits par un autre agent que l'implémenteur. Aucun test existant n'est
modifié ni désactivé.

### 8.1 La baseline

- **T1 (bit pour bit).**
  - La suite plunit et les oracles passent sans modification, avec le défaut et avec `--preference historique`
    explicite.
  - Sur un lot de référence de la commande (par exemple les 600 textes de `vertical`, `budget(inf)`, sans délai, ou un
    délai assez grand pour qu'aucun document ne soit interrompu), les lignes sont identiques à celles de 6c9eadb, octet
    pour octet, hors `versions.preference`.
  - Les termes `preuve/6` sont identiques.

### 8.2 Les tests différentiels (historique contre politique)

Les jeux :
- les 72 cas de tranche 1 (`cas_0_4.pl`) ;
- le générateur (`t_gen.pl`, `test_noyau_generatif.pl`) ;
- les cas aléatoires de l'oracle (`cas_aleatoires_04`) ;
- les 50 paires de l'étude ;
- les bancs de développement `bancs_phase1/v3`, jamais les références scellées.

- **T2 (calcul complet).** Sous `budget(inf)` et sans échéance :
  - statut identique ;
  - projection {(σ, classe)} identique ;
  - `Cmin`, `NCmin`, `Fmin` identiques ;
  - toute preuve acceptée par `verificateur:verifier/6` ;
  - Δ|Hs|, Δ du vecteur des L et Δ des natures enregistrés. Un écart n'est pas un échec, c'est une mesure (proposition 4).
- **T3 (politiques adverses, de test seulement).** `inverse`, `hache(Graine)` pour au moins cinq graines, et `constante`.
  - Les mêmes contrôles que T2. Ces politiques varient aussi sur les candidats des atomes `nom` : sur les jeux
    cas72, gen et toy, l'identité des statuts et des classes est une assertion de **régression** sur ces jeux, et non
    une conséquence de la proposition 2 (révision du 15/12) (ancien texte, remplacé le 15/12 par G1).
  - **T3, après G1 (15/12, § 12.3).** Sous G1, aucune politique ne range les candidats des atomes `nom` : l'identité des
    statuts et des classes sur cas72, gen et toy **est** désormais une conséquence de la proposition 2 (proposition 2
    avec G1). Les tests sur ces jeux restent des assertions de régression (ils passent aussi contre un noyau sans G1, car
    aucun candidat de nom n'y atteint la politique) ; seuls le générateur sensible et les contre-exemples discriminent
    G1.
  - **T3a (assertion, 15/12).** Des politiques adverses dont la clé ne varie que sur les candidats lexicaux, ou que
    sur les rôles, laissent statut, projection, `Cmin`, `NCmin` et `Fmin` identiques, y compris sur un générateur qui
    atteint les cas sensibles (deux atomes `nom` couplés par INC-5 étendue ou INC-6) : c'est l'épreuve directe des
    propositions 2 et 3.
  - **T3b (15/12).** Le contre-exemple de la proposition 2 bis et celui du renommage (§ 6.1 bis) sont des tests
    unitaires qui documentent la limite ; G3 : la clé de `rang_traduction_cumule` est constante sur des candidats de nom
    générés et ne dépend que de `lien_lexical/3` (ancien texte, remplacé le 15/12 par G1).
  - **T3b, après G1 (15/12).** La limite est maintenant documentée contre un noyau sans G1 reconstitué en mémoire, dans
    le test seulement (`cl_sans_g1/1` de `test_preference_classe.pl`, § 12.3) : les tests de sensibilité `_sans_g1`
    montrent qu'une politique à clé de nom change la classe sans G1, et leurs jumeaux `_sous_g1`, sous le noyau réel,
    montrent qu'elle ne la change plus. G3 reste un contrôle supplémentaire.
  - `constante` redonne **exactement** les preuves de `historique`.
  - Ces politiques ne sont enregistrées que dans les tests, jamais dans `politique/3` de production.
- **T6 (complétude du vérificateur relativement au moteur).** Pour chaque solution certifiée des jeux de T2, on énumère
  **toutes** les combinaisons compatibles (en force brute, outil de test), on construit leur preuve, et on vérifie
  qu'elle est acceptée. Un rejet est une divergence moteur-vérificateur : escalade, pas une correction du test.
- **T7 (budget).** Pour une gamme de petits budgets, de 1 au budget qui suffit, et sans échéance :
  - statuts et projections identiques entre `historique`, `rang_traduction_cumule` et les politiques adverses ;
  - le compteur `M:compteur/1` en fin de requête est identique (proposition 5).
- **T9 (le choix est le bon).** Un vérificateur de choix indépendant, écrit d'après le § 1.1 et le § 4.2, contrôle que
  γₚ est la première combinaison atteignable dans l'ordre (L, clé, H, Appui), par énumération exhaustive sur les petits
  cas.

### 8.3 Les tests métamorphiques

- **T4 (permutation des identifiants de sens).**
  - On applique une bijection π aux nœuds-sens de K : faits `sens/4`, `sous/2`, `inclus/2`, `exhaustif/1` et leurs
    fondements. On la restreint aux nœuds qui ne sont ni intermédiaires ni extrémités d'un autre chemin, pour ne pas
    toucher aux égalités de chemin canonique (n° 3 du § 1.2).
  - L'index est transporté par π, à rangs fixés.
  - Attendu : **sous toute politique**, les statuts sont invariants.
  - Attendu **sous `rang_traduction_cumule`, quand les rangs sont deux à deux distincts dans chaque groupe d'égalité** :
    la preuve de π(K) est π(la preuve de K).
  - Le contre-exemple kA/kB du constat 1 devient un cas unitaire. Il **documente** que `historique` n'est pas
    équivariant (3 contre 2 hypothèses), et que `rang_traduction_cumule`, avec rang(s2) < rang(s1) transporté, l'est.
- **T5 (transformation des rangs).**
  - Une transformation strictement croissante des rangs laisse le choix inchangé.
  - Retirer l'entrée d'un sens ne change que les choix où ce sens était retenu, et ne change aucun statut.
- **Une politique constante redonne l'historique** : c'est T3, `constante`.

### 8.4 Le contrat, la configuration, la sortie

- **T8.**
  - Un nom de politique inconnu donne `options_invalides`.
  - Une clé non close donne `politique_cle_non_close`.
  - Une politique qui lève une exception laisse l'exception remonter, sans repli.
  - Un index absent ou périmé sous `rang_traduction_cumule` donne `index_perime` (code 2).
  - Un index absent sous `historique` ne donne aucune erreur.
  - Une convention de nœuds différente de celle de K donne une erreur.
  - **Statique** (xref) : `rang_sens/6` n'est appelé que depuis `preference.pl`, et `cle_candidat/4` que depuis
    `candidats_d_atome/5`. `preference.pl` n'importe ni `satisfaction`, ni un module de K.
- **T10 (déterminisme).** Deux lancements identiques donnent des sorties identiques, hors temps.
- **T11 (protocole).**
  - `versions.preference` est présent et validé par `valider_ligne`.
  - Le manifeste enregistre la politique et l'index.

### 8.5 Les tests de l'oracle, et les contre-exemples recherchés

- L'oracle et la référence restent inchangés (§ 3). `differentiel_04.py` tourne en `historique`, comme aujourd'hui.
  Sous une autre politique, il ne compare que les statuts et la projection.
- `ecart_choix` (premier contre min) reste une mesure régulière. La valeur relevée le 14/12 est de 0 statut changé sur
  2 000 cas. Ce 0 n'est **pas** une preuve d'absence d'écart : le générateur de l'oracle ne produit pas le motif de
  l'incomplétude du § 6.1 bis (relance du 15/12 sur 1 434 cas de tranche 2 : 0 écart, motif absent).
- **Contre-exemples recherchés, et ce qu'on en fait :**

  | contre-exemple | attendu | si on le trouve |
  |---|---|---|
  | un changement de statut en calcul complet, sous une politique admise (ordre historique sur les atomes `nom`) | inexistant (propositions 1 à 3) | escalade : une preuve fausse ou une implémentation fautive |
  | *(remplacée le 15/12 par G1)* un changement de classe sous une politique adverse qui range les noms | possible (proposition 2 bis) | ce n'est **pas** une preuve fausse : mesure, et vérification que toutes les preuves sont acceptées |
  | un changement de classe ou de statut en calcul complet, sous **n'importe quelle** politique (G1 : aucune ne range les noms) | inexistant (proposition 2 avec G1, théorème 1) | escalade : une rupture de G1 ou du théorème 1 |
  | un changement de statut sous budget seul | inexistant (proposition 5) | escalade |
  | un rejet du vérificateur sur une combinaison compatible (T6) | inexistant | escalade : une divergence latente moteur-vérificateur |
  | une hausse du nombre d'hypothèses de la preuve rendue | existe (constat 1) | mesure et liste ; sujet de Q2 |
  | un changement de statut sous délai | possible | mesure, liste, cause (E1 à E5) |
  | une explosion du parcours conjoint | possible | mesure (le nombre d'appels à `compatibles/5`, le temps de `choix_conjoint`) ; sujet de Q10 |

### 8.6 Le plan de revue

- **semantic-auditor** relit trois ensembles :
  1. le noyau : le point d'appel, les options, `M:preference/1`, la cohérence entre `certifiable` et `preuve`, et
     l'absence de tout autre usage ;
  2. le vérificateur : il confirme qu'aucune modification n'est nécessaire, en particulier qu'aucun contrôle ne suppose
     le témoin historique ;
  3. l'oracle et la référence : inchangés ; il examine la configuration du différentiel sous politique.
- **Revue Opus ciblée** de la modification du noyau (composant critique). Elle vérifie que l'implémentation
  satisfait les hypothèses des propositions 2 et 5 :
  - L en clé primaire, posé par le noyau ;
  - un seul point d'appel ;
  - aucun appel compté dans la clé.
- **code-reviewer** relit `preference.pl`, le constructeur de l'index (fidélité au § 7.3) et le protocole.
- **L'implémenteur ne vérifie pas.** T1 à T11 sont écrits par un autre agent, d'après ce document.

---

## 9. Le plan de mesure

Il s'exécute **après** l'implémentation et les tests, sur les bancs de développement seulement. La v1 est figée avant
toute mesure : une modification de la politique d'après les mesures est une v2, mesurée à nouveau. Les résultats
défavorables sont gardés.

- **M0. Préalables.**
  - Construire l'index.
  - Mesurer sa couverture sur les sens du K de main (`iconclass_04`, `k.pl` SHA-256 34d8056a…), par langue et par catégorie, avec la part des sens sans rang et
    leurs raisons (hors WordNet, aucune traduction, traduction hors du synset, casse).
- **M1. Les premières preuves plausibles, avant et après.**
  - Sur les 50 paires, puis sur toutes les conclusions sous hypothèses de c5 : la part des preuves rendues (la première
    et toutes) dont tous les sens `chemin` sont plausibles.
  - (a) Selon RG3, présenté comme **circulaire**.
  - (b) Selon RG1, RG2 et RG4.
  - (c) Selon une **annotation manuelle à l'aveugle**, double, sur un échantillon tiré au sort. L'annotateur n'a écrit
    aucune règle et ignore quelle politique a produit le sens. On mesure l'accord entre les annotateurs.
  - Sans (c), on ne parle pas d'amélioration de la qualité des preuves.
- **M2. Les changements de statut.**
  - En calcul complet : attendu 0, sinon escalade.
  - Aux réglages de production (budget 300 000, délai 30 000 ms) : les écarts, par cause (`incomplet`, `non_verifie`,
    `delai_depasse`), avec la liste des documents.
- **M3. Les hypothèses et les preuves sélectionnées.** Par solution certifiée :
  - le changement de témoin, par occurrence ;
  - la distribution de Δ|Hs| (hausses et baisses séparées) et de Δ du vecteur des L ;
  - les changements de nature, par exemple `connaissance_contestee` ;
  - le nombre de choix tranchés par le résidu des égalités (§ 7.5) ;
  - le nombre de témoins sans rang retenus.
- **M4. La précision du codage libre et les omissions.**
  - Les codes par texte (sélectivité), les codes conditionnels, les notations visées conservées.
  - Par la proposition 3, ces ensembles sont **identiques en calcul complet**. Tout écart vient d'un effet opérationnel
    (M2, M5), et il est expliqué un par un.
  - **On distingue** :
    - (i) **la qualité des preuves sélectionnées** (M1, M3) : ce que la politique vise ;
    - (ii) **la pertinence des codes** : ce que la politique ne change pas, par construction.
  - Une amélioration de (i) n'est jamais présentée comme une amélioration de (ii).
- **M5. Les performances et les interruptions.**
  - Le temps par document : raisonnement, vérification, total ; p50, p90 et maximum.
  - Le temps et la mémoire du chargement de l'index.
  - Le nombre d'appels à `compatibles/5`.
  - Les documents `incomplet`, `delai_depasse` (garde dure) et `verification_sautee`.
  - Tout cela par politique, sur la même machine, le même jour, en ordre alterné.
- **M6. fr contre en.** Toutes les mesures sont séparées par langue. Attendu en anglais d'après l'étude : aucun
  changement de témoin sur les 31 conclusions.
- **M7. Le rejeu complet de c5 à périmètre comparable.**
  - Même K pour les deux passes (celui de main : `iconclass_04`, `k.pl` SHA-256 34d8056a…, celui de la mesure 6f09031 ;
    pas 90cfde6d, celui de l'étude), même base, mêmes textes que la mesure c5, mêmes réglages.
  - Une passe `historique` **refaite** (pas les résultats stockés), puis une passe `rang_traduction_cumule`.
  - Toutes les mesures M1 à M6.
  - Les deux passes et tous les écarts sont gardés, y compris les défavorables. Les mesures anciennes restent à leur
    place.

**Si un résultat de M1(c) est défavorable** (pas de gain à l'aveugle), il est rapporté comme tel. La politique reste
expérimentale, et le défaut reste à la décision de la propriétaire.

---

## 10. Les questions à la propriétaire

**Q1. La politique par défaut.**
- (a) `historique`. Rien ne change pour qui ne demande rien ; la politique de rang est réservée aux expériences.
  **Proposée** jusqu'aux mesures M1 à M7.
- (b) `rang_traduction_cumule`. Le témoin affiché est plus souvent plausible d'après l'étude. Mais ses effets sous délai
  ne sont pas encore mesurés.
- (c) `historique` par défaut, `rang_traduction_cumule` dans le protocole de campagne seulement.

**Q2. Le « coût » qui ne doit pas changer.** Le critère historique n'est pas une minimisation globale : son nombre total
d'hypothèses dépend des identifiants (constat 1).
- (a) Le coût par candidat, L en clé primaire. C'est un départage pur. Le total d'hypothèses de la preuve peut monter ou
  baisser, et il est mesuré (M3). **Proposée** : c'est la lecture qui ne modifie pas le critère.
- (b) La même chose, plus une **garde de coût** : on calcule aussi la combinaison historique. Si celle de la politique a
  un autre vecteur de L ou plus d'hypothèses, on garde l'historique et la sortie le marque (`preference: repli_cout`).
  C'est un repli explicite, jamais silencieux. Il coûte un second parcours par solution.
- Changer la minimisation elle-même est exclu par la condition du 14/12. Ce n'est pas une option.

**Q3. Les sens sans rang.**
- (a) Après les sens rangés de même coût. **Proposée** : c'est la convention de l'étude, sans la valeur 99.
- (b) Neutres : un sens sans rang n'est préféré à aucun autre, ni l'inverse, et l'ordre historique les départage. Mais
  cet ordre n'est pas transitif, et il faudrait une règle de plus.
- (c) À un rang de convention, par exemple le rang médian du mot. C'est un paramètre de plus, versionné.

**Q4. Le cumul.**
- (a) v1 locale : le minimum lexicographique atome par atome. Il est égal au minimum de (u, Σ) quand les choix sont
  indépendants (proposition 6). **Proposée** : le parcours ne change pas, et l'effet opérationnel est borné.
- (b) v2 de combinaison : le minimum de (u, Σ) parmi les combinaisons compatibles de même vecteur de coûts. Il faut une
  énumération (un coût possiblement exponentiel dans les groupes d'égalité) et un second point d'appel.

**Q5. Le rapport des concurrentes** (`INTERPRETATIONS_ADMISSIBLES.md` § 4.4).
- (a) Rien de plus que `versions.preference`.
- (b) Hors de la preuve, pour chaque appui lexical d'une preuve rendue : le rang du témoin et le cumul (u, Σ). Ils se
  calculent en sortie, d'après la preuve et l'index, sans toucher au noyau. **Proposée.**
- (c) Comme (b), plus le nombre de témoins de même coût non retenus, en mode diagnostic. Le noyau doit alors exposer
  ses candidats.

**Q6. L'ordre des preuves dans un résultat.**
- (a) L'ordre standard de `preuve/6`, comme aujourd'hui (point 11 du contrat ; le différentiel compare l'ordre).
  **Proposée.**
- (b) L'ordre du cumul. Il faut changer le contrat, la référence et l'oracle.

**Q7. L'index.**
- (a) Indépendant de K, dans la chaîne de la base. **Proposée** : un produit, une empreinte, la couverture mesurée.
- (b) Lié à K : une entrée par fait `sens/4`, avec la raison explicite de chaque absence. Il faut l'empreinte de K et un
  index par K.

**Q8. Les témoins de couverture.**
- (a) Rangés par la clé, comme les chemins. **Proposée** : un témoin affiché plausible, et INC-1 cohérent avec les
  chemins de la même occurrence.
- (b) Laissés à l'ordre historique. Le témoin d'une couverture ne porte rien.

**Q9. Les critères d'adoption de la politique de rang comme défaut**, après les mesures. Par exemple :
- 0 changement de statut en calcul complet (condition dure) ;
- un surcoût de temps et un taux d'`incomplet` sous un seuil que la propriétaire fixe ;
- un gain à l'aveugle en M1(c).

**Q10 (pour l'orchestrateur, hors de la politique).** `choix_conjoint` n'est pas interruptible par l'échéance du noyau,
seulement par la garde dure (n° 16 du § 1.2). Faut-il y ajouter un contrôle de l'échéance ? C'est indépendant de la
politique, mais le risque grandit avec elle.

---

## 11. Les fichiers

Dans `/home/user/donnees/bancs_phase1/v3/politique_preference_analyse/` :

| fichier | contenu |
|---|---|
| `scripts/cout_egal.py` | le coût différentiel des preuves de rang minimal de l'étude ; entrée : l'étude ; sortie : `cout_egal.json` |
| `scripts/simulation_departage.py` | la simulation du départage pur à coût égal ; sortie : `simulation_departage.json` |
| `contre_exemple/ce_cout.pl`, `contre_exemple_cout.txt` | le contre-exemple kA/kB du constat 1 |
| `contre_exemple/invariance.pl`, `invariance_72_cas.txt` | les départages adverses en mémoire, sur les 72 cas de tranche 1 |
| `contre_exemple/controle_jouet.pl`, `controle_jouet.txt` | le contrôle que le remplacement agit |
| `ecart_choix_2000.txt` | `oracle_noyau_04.ecart_choix(n=2000)` |
| `SHA256SUMS.txt` | les empreintes |

---

## 12. Les arbitrages de l'orchestrateur (14/12)

Ils restent dans les conditions de la propriétaire du 14/12. Ce qui lui revient est dit ; ces arbitrages sont révisables
par elle.

- **Q1 (défaut) : (a) `historique`**, jusqu'aux mesures. L'adoption d'une autre politique comme défaut est une décision de
  la propriétaire (Q9), prise sur les mesures M1 à M7.
- **Q2 (le coût) : (a) le coût par candidat, L en clé primaire.** C'est le seul critère de coût que le noyau applique ; le
  garder est la lecture qui ne modifie pas la minimisation. Le constat 1 (le total d'hypothèses dépend des
  identifiants, sous l'historique comme sous toute politique) est **porté à la propriétaire** comme un fait nouveau ; M3
  mesure Δ|Hs|. La garde de coût (b) n'est pas implémentée en v1 ; elle reste disponible si la propriétaire la demande.
- **Q3 (sens sans rang) : (a)**, après les sens rangés de même coût. C'est un ordre de préférence à coût égal, jamais un
  jugement d'invalidité : un témoin sans rang reste retenu quand il est le seul de son coût, et la sortie le dit (Q5).
  M0 mesure la part des sens sans rang et ses raisons ; M3 le nombre de témoins sans rang retenus.
- **Q4 (cumul) : (a)** v1 locale. Une v2 de combinaison n'est envisagée qu'au vu de M3.
- **Q5 (concurrentes) : (b)**, le rang du témoin et le cumul (u, Σ) par appui lexical, hors de la preuve, en sortie, avec la
  mention qu'un rang de traduction n'est ni une probabilité de pertinence ni un indice de validité. Implémenté après
  l'intégration des usages (protocole 1.2), pour éviter deux versions concurrentes du protocole.
- **Q6 : (a)** l'ordre standard des preuves. **Q7 : (a)** l'index indépendant de K. **Q8 : (a)** les témoins de couverture
  rangés par la clé.
- **Q9** : à la propriétaire, après les mesures.
- **Q10** : rendre `choix_conjoint` interruptible par l'échéance est un changement indépendant de la politique ; il change
  le comportement sous délai de `historique` aussi. Il n'est pas fait dans cette branche ; il est inscrit comme travail
  séparé, avec sa propre mesure.

### 12.1 Précisions de l'orchestrateur après les tests du contrat (14/12)

- **T8 et § 7.1 (dépendances du module de politique).** Le module peut importer `oedipamaas/k/cles.pl`, et lui seul hors de
  l'index des rangs : c'est une fonction pure de calcul de clés (Unicode : NFC, pliage de casse), sans aucun fait de K. La
  clé d'un mot dans l'index doit être calculée par la même fonction que celle de K ; une recopie risquerait de diverger. La
  règle se lit : le module n'importe ni `satisfaction`, ni un module qui lit des faits de K ou du graphe. T8 vérifie que
  la liste de ses imports internes au dépôt est exactement `[k/cles.pl]`, plus l'index et `socle/empreinte_code.pl` (l'outil
  qui contrôle l'empreinte de l'index, sans fait de K).
- **§ 4.2 (pseudo-code).** Le `findall` du pseudo-code ne doit pas être lu littéralement : une clé qui échoue, lève une
  exception ou n'est pas close est une **erreur** (pas de repli, pas de retrait silencieux), conformément au § 4.1 et au
  § 6.4 n° 7. Les arguments de l'erreur de clé non close sont `politique_cle_non_close(Nom, Candidat)` (§ 4.1).

---

### 12.2 Après l'étude formelle de la classe (15/12)

La propriétaire a demandé (15/12) de déterminer si INC-5 et INC-6 invalidaient seulement la preuve ou aussi la
propriété, sans modifier les invariants de sûreté pour préserver la politique.

- **Réponse.** Ils invalidaient la preuve et la forme générale de la propriété (« toute politique qui garde L en clé
  primaire »). La propriété tient pour `rang_traduction_cumule` : sa classe et ses statuts en calcul complet sont ceux
  de `historique` (§ 6.1, propositions 2 et 3, démontrées ; 17 000 cas générés, dont les cas sensibles : 0 écart, 0 rejet
  du vérificateur). Aucun invariant de sûreté n'a été modifié.
- **Décision de l'orchestrateur : option « restreindre », garantie G3 (par les tests).** Elle ne touche ni main, ni
  `historique`, ni le contrat de l'interface. *(Remplacé le 15/12 par G1 : G3 devient un contrôle supplémentaire, § 12.3.)*
- **Portés au bilan comme arbitrages de la propriétaire :** (i) G1, la garantie structurelle (le noyau ne demande aucune
  clé pour un candidat d'atome `nom`), qui restreint le contrat de l'interface (§ 4.4) *(décidée le 15/12, § 12.3)* ; (ii) le changement du parcours
  (critère A, « deux phases »), qui rendrait la classe complète (§ 6.1 bis) mais modifierait `historique`, la référence
  et l'oracle, et le critère de minimisation.
- **La phrase de `NOYAU.md`, § 4.3** (« S'il existe une combinaison sans hypothèse, c'est la première ») était fausse
  depuis INC-5 étendue et INC-6. Elle est corrigée dans cette branche pour décrire le comportement actuel ; elle
  redeviendrait vraie si le critère A était adopté.

### 12.3 G1 : la politique n'est jamais consultée pour un atome `nom` (15/12, décision F-26 (b))

- **Ce qui a changé.** Le noyau (`candidats_d_atome/5`, `oedipamaas/socle/satisfaction.pl`) ne demande plus aucune clé de
  préférence pour un candidat d'atome `nom(_, _)` : l'ordre de ses candidats est `msort(Cs0, Cs)`, l'ordre historique,
  quelle que soit la politique. Pour tout autre atome, le comportement est inchangé. `historique` est inchangé bit à
  bit. L reste la clé primaire, le rangement est une permutation des candidats, et la référence, l'oracle, le
  vérificateur et `raisonnement.pl` ne changent pas. Le contrat de l'interface le dit (§ 4.1 point 6, § 4.2, § 4.4,
  § 6.1) ; `preference.pl` le rappelle dans son en-tête.
- **Pourquoi.** L'étude formelle du 15/12 montre que la classe ne dépend que de l'ordre des candidats des atomes `nom`
  (théorème 1). L'orchestrateur avait retenu la garantie G3, par les tests (§ 12.2), et porté G1 au bilan. La
  propriétaire a décidé (F-26, option (b)) : « La politique de préférence ne doit pas pouvoir modifier l'ordre des
  candidats des atomes nom lorsque cet ordre est nécessaire à la préservation des classes. Je préfère inscrire cette
  restriction dans le contrat de l'interface plutôt que de dépendre uniquement de G3 et de tests de régression. »
- **Ce qui est remplacé.** « G3, par les tests » (§ 6.1, § 12.2) devient un contrôle supplémentaire : le texte du 14/12 et du
  matin du 15/12 est conservé, marqué « remplacé le 15/12 par G1 ». Le critère A (parcours en deux phases, § 6.1 bis)
  n'est pas touché : il reste un arbitrage de la propriétaire.
- **Les autres atomes dont l'ordre porterait la classe.** Aucun. La grammaire des atomes (`requetes:atome/1`) est
  `type`, `nom`, `propriete`, `evenement`, `role`, `relation`, `genre` ; `nom(_, _)` est le seul atome d'identité
  (NOYAU 0.4, § 6, E8), le seul dont les appuis portent INC-5 et INC-6 (les couplages qui rendent la classe dépendante
  de l'ordre). Les rôles n'ont qu'un candidat par σ (§ 6.1 bis).
- **Les tests.** `tests/plunit/test_preference_g1.pl` : une politique adverse qui lève une exception, rend une clé non
  close ou « préfère n2 » sur un candidat de nom n'est jamais appelée sur un nom, et ne change ni l'ordre, ni la classe, ni
  la vue ; hors nom, elle est toujours appelée.
- **Les tests de sensibilité de `test_preference_classe.pl`** (une politique à clé de nom qui change la classe : § 6.1,
  proposition 2 bis) décrivaient l'ancien contrat ; ils ne peuvent plus voir cet effet sous le noyau réel. Aucun n'est
  supprimé ni désactivé (décision de l'orchestrateur, motif : changement de spécification décidé par la propriétaire). Chacun
  est adapté en deux tests. Le test `_sans_g1` garde la sensibilité (proposition 2 bis, qui justifie G1) contre un noyau
  sans G1 reconstitué en mémoire, dans le test seulement : `cl_sans_g1/1` remplace la clause de `candidats_d_atome/5`
  par celle d'avant G1 (la branche `Ai = nom(_, _) -> msort` retirée ; une exception si la forme de la clause a changé),
  puis la restaure (clause d'origine, de nouveau statique), aucun fichier du dépôt n'étant modifié. Le test jumeau `_sous_g1`,
  sous le noyau réel, affirme le contraire : la politique « préfère n2 » (clé de nom) ne change ni la classe, ni le statut
  (`ce_incompletude` reste `etablie_sous_hypotheses`, mêmes hypothèses et mêmes appuis que `historique`). Contrôle positif :
  sans la reconstitution (neutralisée dans une copie jetable), 5 tests échouent : les 4 tests de sensibilité `_sans_g1` et
  `la_reconstitution_sans_g1_agit_puis_est_restauree`. Le cinquième test `_sans_g1`,
  `le_temoin_de_nom_sans_g1_rend_des_preuves_acceptees`, passe : c'est un test de sûreté, pas de sensibilité.

## 13. L'implémentation (14/12)

Ce que fait le code livré, les écarts à la conception ci-dessus, et ce qui reste ouvert. Les arbitrages du § 12 sont
suivis : défaut `historique` (Q1), L en clé primaire (Q2), sens sans rang après les rangés (Q3), v1 locale (Q4), rapport
des concurrentes non fait (Q5), index indépendant de K (Q7), témoins de couverture rangés par la clé (Q8), Q10 non fait.

### 13.1 Les fichiers

| fichier | rôle |
|---|---|
| `oedipamaas/socle/preference.pl` | le module de politique : registre (`politique/3`), `cle_candidat/4`, `preparer_politique/3` (chargement et contrôle de l'index, description pour la sortie) |
| `oedipamaas/socle/satisfaction.pl` | l'option `preference(Nom)` (au plus une, nom enregistré, sinon `options_invalides`) ; `M:preference/1` posé par `resoudre/6` et `solutions_classees_/6` ; **le point d'appel unique**, dans `candidats_d_atome/5` |
| `oedipamaas/socle/codage.pl` | `coder/5` accepte et transmet `preference(Nom)` |
| `oedipamaas/socle/oedipamaas.pl` | `--preference` (tout le lot), préparation de la politique avant le premier document, `versions.preference`, refus `index_perime` (code 2) et dérogation |
| `oedipamaas/socle/protocole.pl` | `versions.preference` : champ facultatif des versions 1.1 et 1.2 (`depuis_1_1/1` ; `c_preference/3` et ses sous-objets) |
| `oedipamaas/socle/empreinte_code.pl` | `rangs_sens` est un produit qui porte une empreinte (`fichier_empreinte_produit/3`) ; il n'est pas un maillon de `chaine_de_la_base/1` |
| `oedipamaas/k/importer_wordnet.pl` | `lemmes_de_synsets/3`, `numeros_de_sens/2` (index.sense), et la catégorie `r` de `data.adv` |
| `oedipamaas/k/importer_dbnary.pl` | `traductions_fr_en/4` : les traductions vers l'anglais de toutes les entrées françaises (mêmes lectures, mêmes motifs déclarés que `importer_dbnary/4`) |
| `outils/preference/rangs_construction.pl` | le calcul des rangs et l'écriture de l'index (`construire_index/3`, `calculer_rangs/5`, `ecrire_index/4`) |
| `outils/preference/construire_rangs.pl` | le script : `swipl outils/preference/construire_rangs.pl BASE [--config=FICHIER]` |
| `outils/preference/config_rangs.pl` | les ressources lues (dossiers, versions) et leurs empreintes déclarées |
| `outils/base/reconstruire_chaine.pl` | l'option `--rangs` : contrôle et reconstruction de l'index en plus de la chaîne |
| `tests/plunit/test_preference.pl` | les tests de l'implémentation (le registre, le constructeur sur des ressources inventées, la préparation, la clé, les options) ; les tests T1 à T11 de la conception sont dans `test_preference_spec.pl` |

Tout est en Prolog. Aucun module Python n'est ajouté, aucune dépendance non plus. `verificateur.pl`,
`satisfaction_reference.pl`, `raisonnement.pl`, l'oracle et les références ne sont pas touchés.

### 13.2 Ce qui est conforme

- **Un seul point d'appel.** `cle_candidat/4` n'est appelé que dans `candidats_d_atome/5` (un test statique le vérifie).
  Sous `historique`, ce prédicat exécute le même `msort` qu'avant, sans appeler le module. Sous une autre politique, le
  rangement est `(L, Clé, H, Appui)` : L reste posé par le noyau, la clé est celle de la politique, l'ordre historique
  départage.
- **Une clé par candidat, exactement.** Le noyau collecte les solutions de `cle_candidat/4` : aucune solution lève
  `politique_cle_absente(Nom, Candidat)`, plus d'une `politique_cle_non_deterministe(Nom, Candidat)`, une clé non close
  `politique_cle_non_close(Nom, Candidat)`. Aucune n'est rattrapée.
- **La politique est fixée pour la requête** (`M:preference/1`), donc la même pour la certification et la preuve.
- **`rang_traduction_cumule`, version 1** : clé `r(0, R)` si l'index donne un rang au sens témoin du lien lexical
  (chemin ou couverture), `r(1, 0)` sinon (Q3 (a)) ; `r(0, 0)` pour un lien non lexical. Les témoins d'une couverture sont
  rangés comme ceux d'un chemin (Q8 (a)).
- **Ce que garantit la politique, et ce qu'elle ne garantit pas.** En calcul complet et sous budget seul, aucun statut ni aucune
  classe ne change (propositions 1 à 3 et 5, démontrées). Ce que le vérificateur accepte et l'exploitabilité ne changent pas non
  plus, **sous réserve que le vérificateur accepte toute combinaison compatible : c'est observé (T6), pas démontré** (§ 6.4).
  **Sous délai** (la commande en a toujours un, 30 s par défaut), rien n'est garanti : une politique change le coût de la clé et
  l'ordre des essais, donc le moment où l'échéance tombe, et un code peut passer entre complet et `incomplet` (§ 6.3, E1/E4). Le
  texte de `--aide` et l'en-tête de `satisfaction.pl` le disent.
- **Rien dans `preuve/6`.** Le vérificateur exige toujours exactement quatre versions.
- **L'index** (§ 7.7) : produit à part (`BASE/rangs_sens.pl`, `rangs_sens.code.empreinte`, et le `.qlf` que le moteur en tire), indépendant de
  K, construit par les lecteurs existants de K. La chaîne `libelles_lus → definitions_index → requetes_index` est
  inchangée ; sous `historique`, l'index n'est ni chargé ni contrôlé.
- **La fraîcheur.** `preparer_politique/3` appelle `controler_produit/4` pour `rangs_sens`. Un index absent, sans
  empreinte, remplacé ou produit par un autre code lève `error(index_perime([rangs_sens-Raison], Texte), _)`, que la
  commande rend en code 2 avec la commande de reconstruction. `OEDIPAMAAS_INDEX_PERIME=accepter` est la seule dérogation :
  l'index est servi, un avertissement est écrit, `versions.preference.index.perime` et `versions.reglages.index_perime`
  le disent. Elle ne fait pas exister un index absent.
- **`--preference`** vaut pour tout le lot (`historique` par défaut, `rang_traduction_cumule`). Un nom inconnu est une
  erreur d'usage (code 2).

### 13.3 Les écarts à la conception

1. **L'appel de la clé suit la forme `findall` du noyau, pas celle du § 4.2.** Le § 4.2 écrit un seul appel suivi d'un
   `ground/1`. L'implémentation exige en plus qu'il n'y ait qu'**une** solution (le contrat 1 du § 4.1 est ainsi testé, pas
   seulement supposé) ; le nom de l'erreur de clé non close porte le candidat, pas l'appui.
2. **Un module sans fait `preference/1` est une erreur nommée** (`politique_non_posee(M)`), sans défaut dans le noyau. Une première
   version prenait `historique` dans ce cas ; la revue l'a refusé (repli silencieux : un nouveau point d'entrée qui oublierait
   `poser_preference/2` ignorerait sans le dire la politique demandée). Les deux seuls points d'entrée qui montent le module
   (`resoudre/6`, `solutions_classees_/6`) posent toujours la politique ; aucun appelant du dépôt n'atteint `candidats_d_atome/5`
   autrement (recherché dans `oedipamaas/`, `tests/` et `outils/`).
3. **La recherche du rang passe par les clés de K, pas par `Mot = W` seul.** Le lien d'un chemin porte `W`, le mot du
   texte. K indexe `sens/4` par les clés de recherche de `W` (`connaissances_k:cles_du_mot/2`), et l'index est construit
   sur les mêmes clés (`cles.pl`). La clé cherche donc le sens témoin sous chacune des clés de `W`
   (`k/cles.pl : cles_du_lemme/2`, la même fonction que celle de K) et garde le plus petit rang. Le § 7.3 ne le disait pas ; il
   est nécessaire pour que le rang d'un mot fléchi ou de casse différente soit trouvé. `preference.pl` importe donc
   `oedipamaas/k/cles.pl`, un module de K : le test statique T8 (« n'importe ni un module de K ») est à lire en ce sens (il
   ne vise pas ce module de fonctions pures, qui n'interroge aucun K).
4. **La catégorie de l'atome est recopiée** dans `preference.pl` (`categorie_de_l_atome/2`), car le module n'importe pas
   `satisfaction`. Un test compare les deux définitions sur chaque forme d'atome.
5. **La convention des nœuds** (`wn30_pos_offset`, préfixe 1 nom, 2 verbe, 3 adjectif, 4 adverbe devant le décalage,
   `commun_k:noeud_wn/2`) est une constante du moteur, écrite dans `preference.pl` et dans le constructeur (un test compare
   les deux). K n'expose pas de convention. « La commande refuse un index dont la convention n'est pas celle du K chargé »
   est donc réalisé comme un refus d'un index dont la convention n'est pas celle du moteur ; le K chargé n'est pas
   interrogé (cohérent avec Q7).
6. **Les noms de parties du discours de DBnary** dans les paramètres de l'index sont ceux de lexinfo
   (`noun`, `properNoun`, `verb`, `adjective`, `adverb`), non les `nom/nompr/…` de l'exemple du § 5 : ce sont les valeurs
   que le lecteur de DBnary lit dans le dump.
7. **La description de l'index est faite de chaînes** (le protocole exige des chaînes non vides) : fichier, sha256, code,
   convention, ressources (nom, version, sha256 et fichiers). Les paramètres sont un objet libre.
8. **L'empreinte de l'index est celle du code qu'il charge**, comme celle des maillons de la chaîne (`source_file/1`) : le
   constructeur ne charge ni `preference.pl` ni `satisfaction.pl`, donc modifier ces fichiers ne périme pas l'index ; il
   charge `empreinte_code.pl`, `protocole.pl` et les lecteurs de K, donc toute modification de l'un d'eux le périme (le
   reconstruire : un quart d'heure environ, dont 13 minutes de lecture de DBnary).
9. **Une conséquence connue pour la chaîne des requêtes.** Le code qu'elle charge comprend `empreinte_code.pl`, `oedipamaas.pl`,
   `protocole.pl` et `satisfaction.pl` : les modifier périme `libelles_lus`, `definitions_index` et `requetes_index` des bases
   existantes (refus `index_perime`, code 2). La reconstruction à l'identique est faite par
   `outils/base/reconstruire_chaine.pl BASE --analyses=<libelles_lus.pl d'avant>` sans nouvelle analyse de texte ; les trois
   produits reconstruits sont identiques octet pour octet aux anciens (vérifié sur la copie de développement).
10. **`--preference` avec la baseline** (`--raisonneur historique-t1t2`) est une erreur d'usage : aucune option sans effet.
    La baseline n'a pas de `versions.preference`.
11. **`politique/3` et `cle_candidat/4` sont `multifile` et dynamiques**, pour que les tests enregistrent les politiques
    adverses de T3 sans que le code de production en déclare. Le code de production ne les modifie jamais.
12. **Le protocole.** Seul le minimum est fait : `versions.preference` est un champ facultatif du 1.1, et du 1.2 depuis la fusion avec
    la branche des usages (`depuis_1_1/1` : les versions 1.1 et 1.2 le portent).
13. **Les ressources WordNet épinglées.** Le manifeste des ressources de la base ne couvre pas `data.adv` ni `index.sense`.
    Leurs sha256 sont déclarés dans `outils/preference/config_rangs.pl` (relevés le 14/12 sur le WordNet 3.0 de développement) ; ceux
    de `data.noun`, `data.verb`, `data.adj` sont ceux des configurations de K, et ceux de DBnary ceux de son manifeste. Le
    constructeur refuse toute différence, dans un sens comme dans l'autre.

14. **Les K déjà construits sont périmés par empreinte.** `importer_dbnary.pl` et `importer_wordnet.pl` (nouveaux lecteurs, aucun
    changement de ceux qui existent) font partie du code dont le manifeste d'un K enregistre l'empreinte : un K construit avant
    cette branche est refusé par les tests qui contrôlent son manifeste (`test_k_verticale`) tant qu'il n'est pas reconstruit.
    Le contenu est inchangé : reconstruits avec le code de la branche, les `k.pl` de `verticale_04_attestees` et de
    `verticale_04_complet` sont identiques octet pour octet aux anciens ; seule la ligne `empreinte_code` du manifeste change.
    La reconstruction de `/home/user/donnees/k/…` et celle de la base de production restent à faire à l'intégration
    (commande : § 13.5 ; `outils/base/reconstruire_chaine.pl --analyses=…`).
15. **Le `.qlf` de l'index n'est servi que s'il est établi qu'il est celui de la source contrôlée** (comme `requetes_index.qlf`,
    `charger_requetes/3`). `rangs_sens.qlf.empreinte` (`qlf_rangs(1, Sha256Source, Sha256Qlf, VersionSwi)`) lie le `.qlf` aux octets
    du `.pl` que `preparer_politique/3` vient de contrôler (le sha256 que `versions.preference` affiche), à ses propres octets et à
    la version de SWI-Prolog ; la date n'est jamais lue. Un `.qlf` absent, sans empreinte, d'une autre source, altéré ou d'une autre
    version est écarté avec un avertissement explicite, et la source contrôlée est chargée. Il est alors régénéré, mais l'empreinte
    n'est écrite que pour le `.qlf` que l'exécution vient de produire : l'ancien `.qlf` et son empreinte sont d'abord supprimés (si le
    `.qlf` ne peut pas l'être : fichier immuable, ou d'un autre utilisateur dans un dossier à bit sticky, aucune empreinte n'est écrite
    et la source seule est chargée) ; après `qcompile/1`, le `.qlf` doit exister, être plus récent que le début de la régénération, et
    son sha256 est recalculé juste avant l'écriture de l'empreinte. (`qcompile/1` écrit lui-même sous un nom temporaire puis renomme ;
    son API n'offre pas d'autre destination.) Dossier en lecture seule : la source seule, avec un avertissement. Le constructeur
    n'écrit plus de `.qlf`. Constats de la revue : CE-2 (un `.qlf` plus récent d'une autre source était servi sous le sha256 de la
    source contrôlée) et S9 (un `.qlf` étranger qu'on ne pouvait pas remplacer recevait une empreinte), tous deux fermés.
    **Limite : une empreinte n'est pas une signature.** Qui peut écrire dans la base peut aussi forger `rangs_sens.qlf.empreinte` (ou
    `rangs_sens.code.empreinte`) ; une empreinte forgée à la main est hors du modèle de menace, comme pour `requetes_index.qlf.empreinte`.
    Le contrôle protège des accidents (copie d'un ancien couple, fichier d'une autre version, remplacement raté), pas d'une falsification
    délibérée.
16. **Les refus d'en-tête de l'index** (`index_rangs_illisible`, `index_rangs_definition`, `index_rangs_convention_noeuds`) sortent en
    code 2 sous le code nommé `index_rangs_refuse`, avec la commande de reconstruction, comme `index_perime`.
17. **Le registre est figé au démarrage de la commande** (`controler_registre/0`) : `politique/3` porte exactement les deux politiques
    de production, avec leurs versions et leurs données (`historique` v1 sans données, `rang_traduction_cumule` v1 sur l'index
    `rangs_sens`), et `cle_candidat/4` n'a de clause que pour elles ; sinon `registre_de_politiques_modifie`. Les tests, qui enregistrent des politiques
    adverses, ne passent pas par la commande.
18. **Une exception d'une politique remonte telle quelle** (§ 4.1, point 5), sauf `budget_epuise` et `temps_depasse`, les deux atomes
    que le noyau lève lui-même (dans `compter/1` et `controler_echeance/1`, jamais pendant le calcul d'une clé) : levés par une
    politique, ils deviennent `error(politique_exception(Nom, E), _)` et ne peuvent pas passer pour l'épuisement du budget ni pour
    l'échéance. Les autres interruptions (`time_limit_exceeded`, l'alarme de `temps(S)`, le délai et la garde de la commande,
    `soft/1`) passent **telles quelles parce qu'elles peuvent être réelles** : elles sont délivrées par signal, n'importe où, donc
    pendant le calcul d'une clé. Une politique non conforme qui lèverait elle-même l'une d'elles passerait pour une interruption ;
    le registre figé de la commande (point 17) exclut de telles politiques, et seuls les tests en enregistrent d'autres.
19. **Le protocole contrôle** que `versions.preference.index` est `null` si et seulement si la politique est `historique`.
20. **La lettre `r` a deux sens.** Dans le noyau, `r` est la catégorie d'une **relation** (`relation/3`) ; dans l'index, `r` est
    l'**adverbe** (`data.adv`, `adverb` de DBnary). La clé d'une relation lit donc le rang d'un adverbe de même mot. Aucun sens
    de catégorie `r` n'existe dans les K verticaux, donc l'effet est nul aujourd'hui ; il serait de l'ordre seulement (L reste
    la clé primaire). À réexaminer si K rattachait un mot de relation à un synset d'adverbe.
21. **Rendu complet après l'échéance (constat de la revue, préexistant, rattaché à Q10).** L'échéance n'est lue que dans `compter/1` :
    le dernier `choix_conjoint` de `preuve/6`, qui n'est suivi d'aucun appel compté en l'absence d'appui négatif, peut finir après
    l'échéance, et un résultat complet est alors rendu en retard (mesuré : 1,86 s après l'échéance sous `a_s1_d_abord`, qui
    reproduit l'ordre historique, et 2,15 s sous `historique`). Cela contredit l'en-tête de `satisfaction.pl` (« l'échéance couvre
    la requête entière »). La commande ne commence plus la vérification après l'échéance et le code redevient `incomplet`. C'est
    le défaut que Q10 traite ; le cas CE-1 (un mot à deux sens, requête conjointe exponentielle sous l'ordre historique) en est le cas de mesure.
    Sous délai, l'issue d'une même politique varie d'une exécution à l'autre ; M5 doit répéter les exécutions.

### 13.4 Les mesures de la construction (copie de développement)

Mesure du 14/12 (la commande : § 13.5), machine partagée (plusieurs processus
concurrents) :

| | |
|---|---|
| WordNet 3.0 (lemmes, numéros de sens) | 206 978 lemmes ; 206 941 numéros de sens ; 8,5 s |
| DBnary (traductions fr → en lues, distinctes) | 186 910 ; 778 s |
| traductions de catégorie reconnue | 182 967, dont 103 529 sans lemme WordNet de correspondance exacte (casse comprise) |
| faits `rang_sens` | 391 999 (fr : 185 058 ; en : 206 941) |
| couverture (langue, catégorie : faits) | en n 146 312, v 25 047, a 30 002, r 5 580 ; fr n 107 107, v 49 245, a 24 185, r 4 521 |
| fichiers | `rangs_sens.pl` 21,5 Mo ; `rangs_sens.qlf` 16,9 Mo (produit par le moteur au premier chargement) |
| durée totale de la construction | 815 s |

Ce sont des mesures brutes, non des critères. La part élevée des traductions sans lemme WordNet exact (56 %) confirme
le biais 6 du § 7.8 (la casse et les expressions polylexicales) ; elle n'est pas corrigée en v1.

### 13.5 Construire l'index

```
swipl --stack-limit=3g outils/preference/construire_rangs.pl BASE
```

`BASE` est la base de travail ; l'index y est écrit sans toucher aux autres fichiers. Le script lit les ressources hors de la
base (dossiers de `outils/preference/config_rangs.pl`), refuse une empreinte différente de celle qui est déclarée et ne
laisse aucun intermédiaire. Avec la chaîne : `swipl outils/base/reconstruire_chaine.pl BASE --rangs`.

### 13.6 Ce qui a été vérifié

- **T1 (`historique` identique à main, sur la commande).** 80 textes (40 français, 40 anglais) sur les deux K verticaux
  (`verticale_04_attestees`, `verticale_04_complet`), sortie de main (6c9eadb) contre celle de la branche, avec et sans
  `--preference historique` : 0 document différent, aux champs `versions.regles` (l'empreinte des sources, qui change par
  construction), `versions.preference` (nouveau) et `couts_ms` (durées) près. La chaîne de la copie de développement,
  reconstruite par le code de la branche, est identique octet pour octet à celle de main. Au niveau du noyau, T1 est
  `pf_t1_baseline` de `test_preference_spec.pl`.
- **`rang_traduction_cumule` sur les mêmes 80 textes** (fumée, K verticaux, pas le K Iconclass) : aucune erreur, aucun
  document incomplet, le vérificateur accepte ce que la commande émet. Sur 708 codes (K attestées seules) : aucun statut ni
  exploitabilité ne change ; 5 codes changent de preuve ou d'hypothèses. Sur 879 codes (K complet) : aucun statut, aucune
  exploitabilité, aucune complétude ne change ; 16 codes changent de `qualification.connaissances_non_attestees` (le sens
  témoin retenu n'est pas le même, donc les connaissances employées non plus) et 21 autres de preuve ou d'hypothèses. Ce sont des mesures, non des critères.
