# Chantier R, phase R4a : propositions d'architecture (étude, avant toute implémentation)

Rôle : formal-architect. Étude seulement : aucun fichier du dépôt, du worktree, du banc, de l'étalon, de la référence ni
des mesures n'a été modifié. Code lu : `/home/user/oedipamaas-r3-wt` (16e54e6) ; registre F-31 à F-36 lu dans
`/home/user/oedipamaas-registre-wt`. Aucune clé scellée, aucune ligne scellée, aucun banc de qualification n'a été ouvert.
Les exemples tirés du banc viennent des seules lignes de développement (`R3_mesures/entree_developpement.jsonl`).

Fichiers joints (esquisses Prolog hors moteur, exécutables avec `LANG=C.UTF-8 swipl -q -g <but> -t halt <fichier>`) :

| fichier | contenu | but |
|---|---|---|
| `strates_non_interference.pl` | graphe de dépendance des mondes des quatre architectures ; contrôle statique NI ; 8 mutants | `principal` : 0 violation pour A, B, C, D ; chaque mutant et l'état E1/E2 du code détectés |
| `contre_modeles.pl` | contre-modèles sémantiques CM1, CM3, CM4, CM5, CM6, CM9 sur un modèle de Belnap jouet | `principal` |
| `esquisse_D_minimal.pl` | routage par champ, R-PROJ, compilation des libellés de récit, tests E3 | consultation |
| `esquisse_A_mondes_documentaire.pl` | monde documentaire, table de désignation, canal des sujets, schéma anonyme de phase | `demo` |
| `esquisse_B_abduction.pl` | identifications abductives classées, contrôles G1 et G7 sur la sortie | `demo` |
| `esquisse_C_base_narrative.pl` | base N par variante et source, valeur par variante, comparaison d'accomplissement | `demo` |

Statut des entrées. La typologie R3 est provisoire. Sa vérification indépendante (`R3_typologie/verification/`) conclut
que les **mécanismes** et les classes fortes sont fiables, mais que **l'attribution du composant fautif ne l'est pas**
(14/30 ; le composant « portée » des codes C3/C4 est posé par une règle de `classer.py`, et 73D68 sort en C1 sur 60 lignes
sur 64 par une faute de compilation). Ce document raisonne donc sur les mécanismes. Aucun ordre de priorité n'y est
fondé sur les comptes par composant.

---

## 0. Ce qu'il faut savoir d'abord

1. **Aucun gain de rappel en figure n'est attendu, ni acceptable, d'une architecture narrative.** L'étalon gelé exclut
   par construction toute entrée de figure qui demanderait de connaître l'histoire. Les règles R1 et E5 de
   `REGLE_ETALON.md` le disent : « une scène hautement typique n'établit pas l'épisode en figure », et les `71C131x`
   sont des interdits de figure pour sacrifice-isaac. La typologie compte donc 0 omission par absence de connaissance
   narrative. Conséquence : pour A, B et C, une variation des mesures du canal de figure n'est pas un gain. C'est un
   **symptôme de transfert**. On la traite comme une violation de la non-interférence (§ 2.2, expérience X0). Les
   bénéfices de ces architectures se mesurent ailleurs : sur les codes de sujet, sur les comparaisons récit/figure et
   sur l'expressivité de D1 à D6.
2. **La protection actuelle de C4 est accidentelle** (fait confirmé par la vérification indépendante). Hors 41D2651, les
   2 032 autres codes C4 sont conditionnels seulement à cause de leurs hypothèses de sens. Aucun ne l'est parce que le
   texte ne décrit pas l'image. Un mot absent de K, avec un libellé compilé en entier, donnerait une conclusion sans
   hypothèse. 41D2651 en est l'exemple : il sort `candidat`, avec une certification positive. La cause est le défaut
   caché `affirme`/`represente` (`interpretation.pl:447-448`), contraire à `ASSERTIONS.md` (« il n'y a pas de valeur
   par défaut »). Toute architecture doit d'abord fermer ce chemin. C'est l'objet de D, dont les autres héritent.
3. **Un code conditionnel tiré d'un texte qui ne décrit pas l'image est une violation de D15 au sens du chantier.** Le
   protocole R3 le fixe en § 2, T2. Une architecture qui produirait des codes de figure « conditionnels sous
   identification » (B+, § 5.7) viole donc le critère gelé du chantier, sauf si ces codes vont dans un canal séparé.
4. **« L'événement central n'est pas accompli dans la figure » n'est démontrable que par un appui négatif.** Il faut une
   négation dite, une incompatibilité attestée indexée par le moment, ou une quantification (liste D4 du 29/11). Dans le
   cas courant, la main retenue, la valeur honnête est N : « l'accomplissement n'est pas établi ». Elle n'est pas F.
   Tirer F du récit serait un transfert (contre-modèle CM1). Les architectures A et C distinguent donc trois verdicts :
   `accompli_etabli`, `accompli_refute` et `accompli_non_etabli`.
5. **B en mode libre reproduirait la méthode F3**, abandonnée pour une précision de 0,008 / 0,031 / 0
   (`docs/mesures/F3.md`). Je ne la recommande qu'ancrée sur une désignation documentaire.
6. **La base narrative N, si elle est rédigée par des agents, reste non attestée.** F-1 et F-21 : aucun relecteur
   humain n'est encore désigné. Tout ce qui en dépend porte alors `connaissance_non_attestee`. Seule la partie tirée des
   libellés de phase d'Iconclass est attestée par une ressource, et cette ressource est sous le litige L1.

---

## 1. Cadre commun

### 1.1 Les mondes et les canaux

| monde | contenu | source | négation admise |
|---|---|---|---|
| `fig` | la situation figurée (D1, D5) : le seul monde des codes de figure | la description seule | liste D4 du 29/11 |
| `lettre` | ce que les mots du titre disent pris à la lettre (D1 appliqué au titre ; niveau `compositionnel` du guide) | le titre | celle du titre, plus la clôture des **mentions** (texte fini, postulat déclaré, guide P1) |
| `doc` | les déclarations de l'œuvre : titre et sujet déclaré pris comme déclarations ; la désignation conventionnelle (D3, D6) | titre, sujet, table de désignation | négation dite seulement |
| `recit(E, V)` | les faits internes au récit E selon la variante V, avec leur source (D4) | base N (C), ou phrases rapportées des entrées | négation ou substitution dite dans la source ; mentions closes sur un texte fini ; **ni inertie ni négation par l'échec** (CM5) |
| `cmp` | les relations entre `fig` et `doc` ou `recit` : compatibilité de phase, accomplissement, écart | calculées | aucune nouvelle : un enregistrement cite les valeurs de chaque monde |
| `abd` | les identifications abductives nommées (B) | calculées | aucune |

**Canaux de sortie :** `sortie_fig` (les codes de figure d'aujourd'hui), `sortie_sujet` (les codes de sujet,
documentaires), `sortie_cmp` et `sortie_abd`. Un code ne change jamais de canal. Une mesure de figure ne lit que
`sortie_fig`.

### 1.2 Les six distinctions dans ce cadre

| distinction | où elle vit | ce qui la décide |
|---|---|---|
| D1 satisfaction compositionnelle | `fig` (description) ; `lettre` (titre) | le noyau actuel, sur le graphe du monde |
| D2 désignation d'individu | `fig`, si elle est établie par l'image (inscription, relation qui n'admet qu'un individu : E5) ; sinon conditionnelle, dans `cmp` ou `abd` | la description ; jamais le titre seul (D15, I2) |
| D3 désignation de récit | `doc` : « le titre désigne, par convention, l'épisode E » | la table de désignation (A) ; jamais `fig` |
| D4 connaissance interne au récit | `recit(E, V)` | la base N (C) ; à défaut, rien |
| D5 situation figurée | `fig` | la description |
| D6 assertion documentaire | `doc` | le titre et le sujet, lus comme des déclarations |

### 1.3 Partage avec les autres chantiers (raisonné sur les mécanismes)

| mécanisme (typologie, classes fortes) | chantier |
|---|---|
| titre ou sujet lu `affirme`/`represente` (E1, E2) ; défaut caché `interpretation.pl:447-448` | **R** (lecteur, protocole) |
| récit ou épisode compilé en `nom(v(p), Ks)` ; disjonction réduite au nom hérité (`personne_heritee_non_liee`) | **R** pour la spécification (D2 ≠ D3 ; F-28.Q2), **A** pour l'implémentation |
| aspect (projeté, tenté, ordonné) lu comme accompli, au lecteur et dans les libellés | **R** (famille F2), dans le cadre de D3 du 29/11 |
| désignation, sujet, récit, comparaison, identification | **R** |
| disjonction satisfaite par un seul membre (M2, 6 069 codes ; 73D68 en C1), libellé tronqué, polylexical, tilde, catégorie | **A** (compilation des libellés) |
| individu + attribut compilé en nom seul au statut `compilee` sans raison (61 codes, `requetes_index.pl:17895`) | **A**, hors R. Ce défaut touche R indirectement : tant qu'il existe, toute désignation d'individu, même conditionnelle, multiplie des codes faux |
| hyperonymie sous `lecture_sens` (M4, 5 196 codes), sens WOLF non attestés (M5), appuis polysémiques (classe sous-comptée en C3/C4, 2 287 codes) | **B/C**, étude #67 (sens absurdes) ; constat convergent avec l'étude #57 citée au PLAN |
| erreurs de l'analyseur, titres anglais lus comme un nom propre global | lecteur (hors R) ; seul R les voit, puisqu'ils touchent le monde `lettre` |
| `incomplet` sans preuve comptés par le filtre (ii) | mesure (protocole § 4) |

---

## 2. Propriétés exigées, méthode de preuve commune, contre-modèles

### 2.1 Les propriétés

Les sept garanties de préférence de la propriétaire (14/12), notées G1 à G7 dans l'ordre de sa liste :

- G1 : ne jamais transformer une conclusion conditionnelle en inconditionnelle ;
- G2 : ne jamais supprimer une hypothèse nécessaire ;
- G3 : ne jamais rendre admissible une preuve invalide ;
- G4 : ne jamais autoriser des hypothèses incompatibles ;
- G5 : ne jamais modifier la sémantique de la négation ;
- G6 : ne jamais modifier les conditions de certification ;
- G7 : ne jamais écarter définitivement une interprétation uniquement parce que son rang est défavorable.

Les invariants du noyau et du chantier :

- **NT, non-transfert** : la consigne du 17/12 et R1 du guide ;
- **OW, monde ouvert** : LANGAGE_REFERENCE § 3.3, D1 et D4 du 29/11, I1 ;
- **D15/I2** : le titre n'est jamais une preuve de figuration ;
- **I6** : les contextes sont séparés ;
- **I11 et F-25** : une hiérarchie documentaire ou narrative n'est pas une subsomption ;
- **F-28.Q2** : une présence héritée ne vaut pas participation ;
- **F-29** : aucune notation hors index ;
- **DA** : la déduction et l'abduction sont séparées (FONDEMENTS_SEMANTIQUES § 4 et § 5 ; règle de conservation des
  natures) ;
- **PROV** et **QK** : la provenance et la qualification des connaissances (SPECIFICATION_K § 2.4-2.5, § 3) ;
- **F-27** : un calcul diagnostique interrompu ne rend pas inexploitable une conclusion indépendante.

### 2.2 La non-interférence (NI), forme précise de NT

Soit D_fig les assertions tirées de la description et K le K lexical, tel qu'il est consommé par le noyau. On écrit
Π_fig(·) pour la sortie du canal de figure : codes, statuts, preuves (Belnap, dérivation et certification par signe,
hypothèses), complétude. On l'écrit pour une entrée complète (D_fig, D_titre, D_sujet, N, T), où T est la table de
désignation.

**NI.** Pour toutes valeurs de D_titre, D_sujet, N et T, on a :

> Π_fig(D_fig, D_titre, D_sujet, N, T ; K) = Π_fig(D_fig, ∅, ∅, ∅, ∅ ; K),

et cette égalité vaut aussi pour l'échéance et le budget du calcul de figure.

NI est plus forte que NT. Elle interdit aussi un transfert **conditionnel** et un transfert par la **préférence** (un
tri, un filtre). Elle n'interdit pas que `cmp`, `abd` et `sortie_sujet` lisent `fig`. Le flux va du figuré vers le
reste, jamais en sens inverse.

### 2.3 Théorème de découpage et ses conditions

On décrit le système comme un programme logique. Les règles calculent les faits d'un monde à partir de ceux d'autres
mondes ; la négation par l'échec n'est permise qu'à l'intérieur d'un même ensemble de prédicats. Soit U l'ensemble des
prédicats de `texte_desc`, `k`, `fig` et `sortie_fig`.

**Condition S.** Toute règle dont la tête est dans U a son corps, littéraux négatifs compris, dans U.

Si S tient, U est un ensemble de découpage (*splitting set*, au sens de Lifschitz et Turner, « Splitting a logic
program », ICLP 1994 ; référence de mémoire, non revérifiée ici). Pour un programme stratifié, le modèle restreint à U
est alors le modèle de la seule partie basse b_U(P). Les faits de `fig` et de `sortie_fig` sont donc fonction de
(D_fig, K) seuls, ce qui donne NI.

Le noyau calcule la base de Belnap comme le plus petit point fixe d'une clôture monotone (LANGAGE_REFERENCE § 3.3). Il
en tire statuts et preuves par des procédures qui ne lisent que cette base et K. S suffit donc, sous trois conditions
d'implémentation, que le contrôle statique seul ne voit pas :

- **S1 (le récit n'est pas dans K).** N n'est pas une espèce de K, et aucun fait de N n'est lu par `K:fondement/2`,
  `K:sens/4`, `K:inclus`, ni par `incompatible`. Sinon, les contrôles INC-1 à INC-4 et la clôture par K liraient le
  récit : c'est CM1.
- **S2 (des index séparés).** Les schémas de `cmp` et `abd` ne sont jamais versés dans l'index des requêtes du noyau.
- **S3 (non-interférence temporelle).** Le canal de figure a son budget et son échéance. Les couches aval tournent
  après lui, avec les leurs. Sinon, un calcul aval coûteux ferait passer des codes de figure à `incomplet` (CM10).
  F-27 le demande déjà dans un autre cadre : l'interruption d'un calcul diagnostique ne touche pas une conclusion
  indépendante.

**Vérification.** Le contrôle statique `strates_non_interference.pl` construit le graphe des mondes et vérifie S (« aucun
monde amont interdit n'atteint `fig` ni `sortie_fig` »). Résultat : 0 violation pour D, A, B et C. Les mutants CM1,
CM2, CM3, CM7, CM8 et CM9 sont tous détectés, ainsi que l'état actuel du code (E1 et E2). Le contrôle dynamique est
l'expérience X0 (§ 7).

### 2.4 Les contre-modèles (minimaux, vérifiables)

| CM | ce qui est violé | construction minimale | où le vérifier |
|---|---|---|---|
| CM1 | NI, G5 (négation), I6 | description « un vieillard égorge un garçon étendu, mort » ; N(Gn 22) : ¬accompli(immoler(abraham, isaac)) ; affectation x=abraham, y=isaac tirée du titre. Le récit est versé dans K sans indice de monde. | `contre_modeles.pl` : la figure seule donne V ; le mutant donne **B**. Sous C, la figure donne V, le récit F, et `cmp` enregistre `ecart_figure_recit` |
| CM2 | D15/I2, T2 | `sortie_fig` lit `doc` : un titre seul donne le code d'ombrelle 71C131 en figure | statique (mut_cm2) ; X1 |
| CM3 | G7, NI | les codes de figure sont filtrés, ou les identifications réduites à la meilleure, par le rang. Cas F6 : titre « La Crucifixion », description de l'érection de la croix | `contre_modeles.pl` : B rend les deux identifications, ordonnées ; le mutant perd `e_erection_croix` |
| CM4 | G1 | une identification unique, rendue `etabli` | `contre_modeles.pl` : B garde `identification_iconographique` et `inventaire_non_exhaustif` |
| CM5 | OW dans le récit | inertie par l'échec : Gn 22, 9 lie Isaac ; « encore lié au v. 19 » devient V | `contre_modeles.pl` : le mutant donne V ; C donne N |
| CM6 | OW sur les traditions | « dans toutes les variantes, le fils est Isaac », avec la seule Gn 22 inventoriée | `contre_modeles.pl` : C rend une valeur par variante et l'hypothèse d'inventaire. Avec un postulat d'unicité déclaré, la variante coranique donne F, donc `selon_variante` |
| CM7 | NI | l'affectation des rôles de `cmp` (vieillard ↦ Abraham) est relue par la lecture : 11I62(ABRAHAM) apparaît en figure | statique (mut_cm7) |
| CM8 | T2, D15 | B+ : des codes de figure conditionnels sous identification, dans `sortie_fig` | statique (mut_cm8) |
| CM9 | OW en figure | la clôture des mentions du titre (« le titre ne mentionne pas d'ange ») est versée en ¬ange dans `fig` | `contre_modeles.pl` : la figure donne N ; le mutant donne **F**, une réfutation tirée du silence |
| CM10 | NI temporelle, F-27 | la comparaison partage l'échéance du noyau. Au passage contraint, un document interrompu fait passer ses codes de figure à `incomplet` (604 codes au passage contraint R3) | X7 |
| CM11 | I11, F-25 | la figure satisfait la phase 71C13131, et l'on en tire l'ombrelle 71C131 en figure (partie prise pour subsomption ; « le retour à Bersabée » serait alors un sacrifice) | revue ; X1 (71C131x interdits en figure, E5) |

---

## 3. Architecture D : minimale (corrections de portée, d'aspect et de compilation, sans connaissance narrative)

### 3.1 Représentation

Rien de nouveau dans K. Le langage d'assertions reçoit une valeur de modalité, `projete`, sur le modèle de `anterieur`.
Le protocole reçoit un champ `sujet` (version 1.4). L'esquisse est dans `esquisse_D_minimal.pl`.

```prolog
route(description, _,     par_lecture, par_lecture).
route(titre,       _,     titre,       represente).      % inerte : aucun appui (comportement actuel)
route(texte,       titre, titre,       represente).      % E1, option (a) — DÉCISION
route(sujet,       _,     titre,       non_ancre).       % E2 : nouveau champ — DÉCISION
rproj_declencheur(fr, 'apprêter', xcomp).  rproj_declencheur(en, to, advcl).  % R-PROJ
compile_recit(recit, _, non_prise_en_charge(designation_de_recit)).          % D2 ≠ D3
```

Le défaut caché `affirme`/`represente` (`interpretation.pl:447-448`) n'est plus permis hors du champ description.

### 3.2 Opérations

- **D3** n'est pas résolue. Le titre reste un indice inerte. Le sujet devient un indice inerte, au lieu d'un texte lu
  comme une description.
- **Aucune relation entre la figure et le récit.** Seul l'aspect est corrigé dans le monde `fig`, par R-PROJ : un
  événement projeté, tenté ou ordonné n'appuie plus l'événement simple. Ainsi S05, S07, S08, S10 et S13 de l'audit
  n'appuient plus `tuer` ni `sacrifier`. Les libellés font de même (« picks up the knife **to kill** ») : ils passent en
  `construction_modale(projete)`, donc `non_prise_en_charge`, comme sous E7 option B, jusqu'à ce qu'`ancrage/2`
  existe dans les requêtes.
- **Aucun code de sujet.** Aucune déduction ni abduction nouvelle.

### 3.3 Garanties

- **NI** : dans le graphe, `texte_titre` n'alimente plus que `indice_titre`, et `texte_sujet` plus rien en figure.
  Contrôle statique : 0 violation. Les états E1 et E2 du code (16e54e6) sont détectés comme violations.
- **G1 à G7** : le noyau, le vérificateur et l'oracle sont inchangés. La politique de préférence n'est pas touchée.
  R-PROJ ne crée aucun appui ; elle en retire, comme R-ANT. Le statut d'une requête peut donc baisser, de conditionnel
  à `inconnue`, jamais monter. Ni G1 ni G6 ne sont touchés. G5 non plus : R-PROJ ne produit aucune négation, et elle
  retire aussi l'appui négatif d'un événement projeté nié. C'est le même invariant que R-ANT.
- **OW** : aucune négation nouvelle.
- **F-28.Q2** : la compilation se met en conformité avec la décision existante.
- **Point à surveiller (réfutation de « D est sans risque »)** : un défaut `non_ancre` sur les notices réelles coûte du
  rappel. F3 l'a mesuré : rappel des éléments de scène 0,485 en version 1 (`non_ancre` sans ancrage explicite), contre
  0,897 en version 2. C'est pourquoi D passe par un **champ** `sujet`, et non par un défaut de genre. Ce n'est pas
  un assouplissement : c'est le refus de payer un rappel figuré pour une sûreté qu'un champ donne sans coût.

### 3.4 Effet attendu (mécanismes ; comptes provisoires de la typologie)

| classe | effet de D | ce qui ne change pas |
|---|---|---|
| transferts C3 (82 interdits ; 1 017 attributions sans figuration) | sortent du canal de figure, si E1 vaut (a) ou (c) ; sous (b), C3 devient un usage déclaré hors contrat | — |
| transferts C4 (121 ; 2 033 attributions ; 41D2651 `candidat`) | sortent du canal de figure quand le sujet passe par le champ `sujet` | un sujet envoyé comme `texte` + `notice` reste lu comme une description (risque résiduel) |
| `recit_reduit_a_un_nom` (classe forte, sous la réserve D3 de la vérification : 11D14 n'est pas un récit) | disparaît pour les libellés de type `recit`, et pour les disjonctions réduites à un nom hérité, dans toutes les configurations | les 61 codes individu + attribut compilés en nom seul (chantier A) |
| `identification_par_le_titre`, `episode_reduit_a_un_mot` en C3/C4 | sortent du canal de figure | un nom d'épisode dans une **description** reste lu compositionnellement (Q-R5) |
| accomplissement présumé à la lecture (S05 à S13) | corrigé par R-PROJ | les formes de mort sans événement dit (D-EE) |
| transferts C1 (22 : libellé tronqué, disjonction, polysémie) | aucun | chantier A, B/C |
| omissions (157 bases) | aucune réduction ; quelques omissions possibles, par abstention correcte (libellés modaux `non_prise_en_charge`) | 75 % en compilation, plus K, lecture, inférence de scène |
| surgénération (12 113 codes, 87 % faux) | négligeable | chantiers A, B/C et #67 |
| D1 à D6 : `contraire` en designation_individu (40) et designation_recit (7) | tombe à 0, les assertions passant en `sans_expression` | récit (304), documentaire (16) et désignation restent sans expression |

### 3.5 Ressources

Aucune. Le coût porte sur le lecteur (`interpretation.pl`), le protocole (`protocole.pl`, version 1.4), le domaine de
`assertions.pl` (`projete`), la compilation (`requetes_iconclass.pl`) et les tests E3. Ce sont des modifications
critiques, au sens où elles touchent le chemin du noyau : revue Opus ciblée. Le noyau, le vérificateur et l'oracle sont
inchangés, mais l'oracle et le vérificateur doivent accepter la valeur `projete` dans leur domaine. Licences : aucune.
Hors ligne : oui.

### 3.6 Expériences

X0 (trivial ici), X1, X2 (perte de rappel expliquée code par code), X4, X7 et X8 (§ 7).

### 3.7 Décisions

Q-R1 (E1), Q-R2 (E2) et Q-R12 (R-PROJ par modalité ou par ancrage) ; § 8. La compilation selon F-28.Q2 et les tests E3
relèvent des décisions existantes : c'est l'orchestrateur, dans le chantier A pour la compilation.

---

## 4. Architecture A : mondes séparés, canal documentaire, désignation déterministe

Idée : **D3 est un fait documentaire, pas une hypothèse sur l'image.** « Le titre désigne, par convention, Gn 22 » est
vrai même si l'image ne montre que les préparatifs (guide R4). A le calcule par déduction, dans `doc`, à partir d'une
table de désignation figée. A ne contient aucune connaissance du contenu des récits.

### 4.1 Représentation (`esquisse_A_mondes_documentaire.pl`)

```prolog
doc_declaration(Doc, Champ, Forme, Langue, prov(entree, champ(Champ))).        % titre | sujet
designation(FormeNormalisee, Langue, Episode, Source, Methode, Statut).        % table compilée hors ligne
%   ex. designation("le sacrifice d'isaac", fr, ic('71C131'),
%                   source(iconclass, commit('0595358b'), libelle('71C131', fr)), lecture, attestee).
partie_de_recit(ic('71C13131'), ic('71C131'), hierarchie_documentaire(iconclass)).  % jamais ⊑ (I11, F-25)
designe_recit(Doc, E, fondement(Champ, Forme, Src, Meth), designe | designe_sous_hypothese(H) | ambigu).
code_sujet(Doc, Notation, StatutDoc, Fondements).                                % sortie_sujet
lettre(Doc, Assertions) ; non_mentionne(texte(titre, Doc), Mot).                % monde « lettre » ; mentions closes
comparaison(Doc, E, Phase, schema_anonyme(Q), r(Belnap, Certification, Hypotheses, Preuve)).  % sortie_cmp
```

- **La table** ne retient que des formes entières, jamais un nom isolé. « Méduse » n'est pas une désignation du mythe
  dans « Le Radeau de la Méduse » : c'est la confusion 92I7118 de la typologie.
- **Plusieurs épisodes pour une forme** : on les garde tous (`ambigu`), sans préférence qui exclut (G7).
- **Les mentions du titre** sont closes par un postulat de référence déclaré (LANGAGE_REFERENCE § 3.13, D5 ; guide
  P1) : le texte est fini et donné. Le prédicat `non_mentionne/2` n'a aucune règle vers `fig` (CM9).
- **Le schéma anonyme d'une phase** est sa requête compilée, dont les atomes `nom` sont remplacés par des variables
  `personne`. C'est une **question** posée au monde figuré, pas une prémisse. Il n'est jamais rendu comme code de
  figure : ce serait une requête affaiblie, et les 71C131x sont des interdits de figure (E5).

### 4.2 Opérations

1. **Routage** : celui de D. En plus, titre → `doc` et `lettre`, sujet → `doc`.
2. **D3, par déduction dans `doc`.** On normalise la forme et on la cherche dans la table. Le statut documentaire
   vaut `designe` si l'entrée est attestée par lecture de la ressource. Il vaut `designe_sous_hypothese(connaissance_non_attestee)`
   si l'entrée vient d'un alignement automatique (Wikidata vers l'ombrelle). Il vaut `ambigu` pour plusieurs épisodes.
   On ne dérive rien d'autre.
3. **Codes de sujet** : les notations des épisodes désignés, dans `sortie_sujet`, avec leurs fondements. F-29 : ce sont
   des notations de l'index seulement. `11I62(ISAAC)` n'existe pas dans l'inventaire et ne sera pas produit.
4. **Relier la figure et l'épisode.** Pour chaque phase P de l'épisode désigné E (`partie_de_recit`), on appelle le noyau,
   inchangé, sur le graphe figuré avec le schéma anonyme de P. Le résultat est enregistré tel quel : Belnap, dérivation
   et certification par signe, hypothèses, robustesse. Il forme `comparaison(Doc, E, P, …)`. La phrase « la figure est
   compatible avec la phase P de E » s'énonce alors en trois niveaux, qui restent distincts :
   - `soutient` : D⁺ du schéma ;
   - `exclut` : réfutation globale certifiée, au sens de D1 du 29/11 (une réfutation locale ne suffit pas) ;
   - `non_departage` : les autres cas.

   L'accomplissement de l'événement nommé n'est évalué que du côté de la figure. A ne sait pas ce que dit le récit : il
   ne peut énoncer que `accompli_etabli`, `accompli_refute` ou `accompli_non_etabli`, sans comparaison au récit.
5. **La lecture compositionnelle du titre** (monde `lettre`) permet de répondre aux assertions `compositionnel` du banc
   (« lu à la lettre, dit qu'Isaac est sacrifié »). Elle ne satisfait aucun code (LANGAGE_REFERENCE l.117 : un
   contexte non figuratif ne satisfait rien).

**Place de la déduction et de l'abduction** : A n'a que de la déduction (table, normalisation, appel du noyau). Aucune
hypothèse n'est ajoutée, sinon `connaissance_non_attestee` pour les entrées proposées, et les hypothèses que le noyau
rend déjà pour les schémas.

### 4.3 Garanties

- **NI.** Les mondes `doc`, `lettre`, `tab` et `cmp` n'atteignent pas `fig` (contrôle statique, 0 violation).
  Conditions S2 et S3 : l'index des schémas est séparé, et la comparaison tourne après le noyau, avec son budget. Les
  mutants CM2 (sujet vers figure), CM3 (tri ou filtre des codes de figure par le sujet), CM7 et CM9 sont détectés.
- **G1.** Un `designe_sous_hypothese` n'est jamais affiché `designe`. Aucune règle ne décharge
  `connaissance_non_attestee`, puisque rien dans A ne change la qualification d'une entrée.
- **G2 à G6.** Les comparaisons sont des appels au noyau inchangé : ses hypothèses (G2), sa validité (G3), ses
  incompatibilités (G4), sa négation (G5) et sa certification (G6) sont reprises sans retouche. L'enregistrement ne
  fusionne pas Belnap, certification et robustesse.
- **G7.** `ambigu` garde toutes les désignations. Aucune comparaison n'en retire.
- **OW.** La seule clôture nouvelle porte sur les mentions d'un texte fini, dans `lettre` et `doc`. Elle est déclarée,
  et elle a un contre-exemple obligatoire : CM9.
- **D15/I2.** Le titre est une prémisse de `doc` (ce que l'œuvre déclare), jamais de `fig`. D15 porte sur la figuration
  et reste donc intacte.
- **I11 et F-25.** `partie_de_recit` est une `hierarchie_documentaire` sans règle de passage. Le contre-modèle CM11 est
  exclu par construction.
- **PROV.** Chaque entrée de la table cite sa ressource, sa version et l'élément. Chaque code de sujet cite ses
  entrées.
- **Réfutation d'une garantie trop forte.** A ne garantit pas l'**exactitude** d'une désignation `designe`. Une table
  juste peut désigner un épisode que l'œuvre ne figure pas : c'est la famille F6. C'est correct, puisque D6 porte sur
  la déclaration, mais l'usage aval doit le savoir (Q-R4).

### 4.4 Effet attendu

| classe | effet de A (en plus de D) | ce qui ne change pas |
|---|---|---|
| transferts C1, C3, C4 en figure | aucun de plus que D (NI) | — |
| canal de sujet, nouveau | mesurable contre `codes_sujet` (45 entrées de développement). Base actuelle C3/C4 : précision stricte 0,025 / 0,017, rappel 0,155 / 0,238 (RESULTATS § 5). **Aucun chiffre n'est promis** : la couverture dépend des formes de titre présentes dans Iconclass et Wikidata | — |
| D1 à D6 | `designation_recit` (50) et `documentaire` (16) deviennent exprimables quand la table couvre la forme. `compositionnel` (58) devient exprimable dans `lettre`, méta-assertions de mention comprises (P1) | `recit` (304) reste sans expression ; sens d'une inscription latine (D6, F7) sans ressource |
| omissions, surgénération | aucun effet (NI) | — |

### 4.5 Ressources

- **Iconclass local**, épinglé (commit 0595358b ; licence L1, CC0 ou ODbL) : libellés de type `recit`/`scene`,
  références bibliques (821 libellés 71/73 avec référence, mesure M1 de R1B), hiérarchie des phases.
- **Wikidata**, en option : extraits SPARQL figés par `lastrevid`, sous CC0. Ils donnent les alias FR et EN des
  éléments « thème artistique » et « Bible story » munis de `P1256`. Collisions mesurées : 5 libellés désignent 70
  éléments, dont un seul récit ; on filtre donc par `P31`.
- **Getty IA, exclue** : elle n'est pas reproductible (L2), et le diaporama n'est pas distribuable (L9).
- **Coût** : un compilateur de table en Prolog (ARCHITECTURE_LANGAGES § 5 ; JSON lu par `library(http/json)`, sans
  Python), avec un manifeste et des empreintes ; un module `doc`/`cmp` hors du noyau ; un champ de sortie versionné
  (`sujets`, `comparaisons`). Hors ligne : oui.

### 4.6 Expériences

X0, X1, X3, X4, X5 (côté figure seulement), X7 et X8.

### 4.7 Décisions

Q-R3, Q-R4, Q-R5, Q-R10 et Q-R11 (§ 8).

---

## 5. Architecture B : la désignation de sujet comme hypothèse abductive nommée

Idée : **« cette image figure l'épisode E » est une explication des observations figurées**, au sens de
FONDEMENTS_SEMANTIQUES § 5. C'est une autre affirmation que la désignation de A : A dit ce que le titre désigne, B ce
que l'image figurerait. La nature est `identification_iconographique` (LANGAGE_REFERENCE, déf. 4), fixée à la
naissance. L'identification n'est jamais une prémisse de figuration.

### 5.1 Représentation (`esquisse_B_abduction.pl`)

```prolog
observation(Doc, Oid, Atome).                       % assertions (affirme, represente) de fig, lues après le noyau
schema_couvre(E, Source, ObservationsExpliquees).   % évaluation du schéma de E (A : anonyme Iconclass ; C : base N)
identification(Doc, E, conditionnel,
    [h(identification_iconographique, episode(E)), h(inventaire_non_exhaustif, episodes(Table))],
    explique(Os), non_explique(Os2), cout(C), indice_titre(0|1), rang(R)).   % sortie_abd, TOUTES gardées
affectation_conditionnelle(Doc, E, [role(abraham)-X, role(isaac)-Y]).        % D2 conditionnelle, jamais dans fig
```

### 5.2 Opérations

1. Les observations O sont les assertions du graphe figuré, après le noyau.
2. Les explications candidates sont les épisodes dont le schéma, évalué par le noyau sur `fig`, couvre une partie de
   O. **Mode B1 (ancré)** : seuls les épisodes désignés par `doc` (A) et leurs voisins dans le même récit. **Mode B2
   (libre)** : tous.
3. **Admissibilité** : l'explication ne contredit aucune assertion de l'auteur, négations de K comprises.
4. **Coût** : fixé à l'avance par sorte. Le titre n'est **pas** une observation à expliquer : il départage, il
   n'appuie pas.
5. **Sortie** : toutes les explications admissibles, ordonnées, avec ce qu'elles laissent inexpliqué. En mode B1, une
   observation figurée inexpliquée par l'épisode du titre, et expliquée par une concurrente, signale l'écart F6
   (CM3 : l'érection de la croix est classée avant la Crucifixion du titre).
6. **D2 conditionnelle** : l'affectation des rôles de E aux référents figurés est un enregistrement de `abd`. Il n'est
   jamais relu par `fig` (CM7).

**Place de la déduction et de l'abduction** : l'abduction n'opère qu'au dernier étage. Ses sorties ne sont les
prémisses d'aucune règle déductive (strate supérieure ; `strates_non_interference.pl`). La règle de conservation des
natures est respectée : `identification_iconographique` n'est jamais fondue avec `lecture_sens` ni avec `designation`.

### 5.3 Garanties

- **G1.** Aucune règle ne décharge `identification_iconographique`. `inventaire_non_exhaustif` reste attachée tant que
  l'inventaire des épisodes n'est pas déclaré exhaustif, et F-1 interdit une clôture générale conventionnelle. Le
  statut est donc au plus `conditionnel` (CM4 ; contrôle `g1` de l'esquisse).
- **G7.** La sortie est l'ensemble des explications admissibles. Le rang ordonne, il ne filtre pas (CM3 ; contrôle `g7`
  de l'esquisse, qui exige l'égalité des deux ensembles).
- **G2, G3, G4.** Les preuves des schémas sont celles du noyau, inchangées. La réunion d'une identification et des
  hypothèses du schéma n'est admise que compatible, au sens de D2 du 29/11 (i à iii).
- **G5, G6.** B n'introduit aucune négation, et la certification des codes de figure n'est pas lue par B.
- **NI.** `abd` n'atteint pas `fig` (0 violation). Le mutant B+ (CM8) est détecté.
- **F-26 G1.** B ne range pas les candidats des atomes `nom` du noyau, puisqu'il n'est pas une politique.
- **Réfutation (le risque réel).** B2 répète F3 : précision 0,008 / 0,031 / 0, et des profils « justes » à 63 %
  seulement. Rien dans B ne garantit l'utilité. Les garanties tiennent même si la sortie n'est que du bruit conditionnel,
  et c'est ce qui s'est produit pour la couche conditionnelle de C1 (87 % de faux, DESAVEUGLEMENT).
- **B+** (des codes de figure conditionnels sous identification) : il respecte G1, puisque les codes restent
  conditionnels, mais il viole NI et le critère T2 du protocole R3. Il n'est compatible qu'avec un canal séparé (Q-R8).

### 5.4 Effet attendu

Aucun effet sur le canal de figure (NI), ni sur les transferts, les omissions ou la surgénération. Effets nouveaux :

- `designation_individu`, conditionnelle seulement (76 assertions, toutes `indetermine` ou `faux` dans la référence,
  puisqu'aucune n'est `vrai` dans le banc) : la forme « identification_conditionnelle » du guide (§ 4) devient
  exprimable ;
- l'écart sujet/figure (F6 ; 3 cas seulement en développement) devient signalable.

Le rappel des codes de sujet peut augmenter en B2, mais au prix probable de la précision (F3).

### 5.5 Ressources

Celles de A, et celles de C si les schémas viennent de N. Coûts :

- un module d'abduction hors du noyau ;
- un vérificateur indépendant des enregistrements `abd` : celui qui implémente ne vérifie pas ;
- un barème de coûts.

Placer la nature `identification_iconographique` **dans** la liste fermée de NOYAU 0.4 § 2 serait une extension du
noyau (Q-R7). Hors ligne : oui.

### 5.6 Expériences

X0, X6 et X8.

### 5.7 Décisions

Q-R7 et Q-R8 (§ 8).

---

## 6. Architecture C : base narrative externe, compilée hors ligne, consultée seulement pour la comparaison

Idée : D4 devient une base N à part, en Prolog. Ses faits sont indexés par épisode, variante et source, avec leur
localisation et leur qualification. N n'est **ni dans K ni dans le noyau**. Elle est lue par la seule couche `cmp`.

### 6.1 Représentation (`esquisse_C_base_narrative.pl`)

```prolog
source(lsg1910, edition('Louis Segond 1910', ebible), licence(domaine_public), sha256(_)).
variante(v_gn22, ep_sacrifice_fils_abraham, tradition(...), [lsg1910, kjv]).
dans_recit(v_gn22, pos(evenement(ev_immoler, immoler, [agent-abraham, patient-isaac], ancrage(projete))),
           prov(lsg1910, 'Gn 22,10'), redigee(agent, proposee)).
dans_recit(v_gn22, neg(accompli(ev_immoler)), prov(lsg1910, 'Gn 22,12-13'), redigee(agent, proposee)).
dans_recit(v_gn22, pos(substitution(ev_holocauste, patient(isaac), patient(belier))),
           prov(ic_0595, libelle('71C1314', en, "... instead of Isaac")), attestee(lecture)).   % C-ic
mentionne(Source, Localisation, Objet, oui|non).            % clos sur un texte fini (guide P1), jamais vers fig
evenement_nomme(E, designation(Forme), Ev, Prov).            % ce que nomme le titre, distinct de son accomplissement
phase(E, Ph, ordre(N), correspond(ic(Notation)), Prov).      % correspondance documentaire, pas subsomption
```

- **Monde ouvert dans le récit** : ce qui n'est pas dit est N. Ni inertie ni négation par l'échec (CM5). Une négation
  vient du texte, ou d'une substitution dite.
- **Variantes** : un monde par variante, et jamais une agrégation qui ferme la tradition (CM6). On ne traite pas une
  variante comme un point de lecture : ce n'est pas une lecture du texte de l'entrée, et la nature `lecture` serait
  fausse (règle de conservation). Un postulat d'unicité (« un seul fils désigné ») est déclaré, versionné et muni d'un
  contre-exemple (D5 du 29/11).
- **Deux sous-variantes de construction.** **C-ic** : les faits tirés des libellés de phase d'Iconclass (« to kill »,
  « instead of », « attempts … but is refused », « as yet not metamorphosed ») par le compilateur de libellés du
  chantier A. Ils sont `attestee(lecture)` de la ressource. **C-txt** : les faits rédigés d'après les textes sources,
  verset par verset. Ils sont `redigee(…, proposee)`, donc non attestés jusqu'à une relecture humaine.

### 6.2 Opérations

1. **D3** : celle de A. C ne résout pas la désignation. Elle relie l'épisode de la table à `ep_*` par une
   correspondance déclarée.
2. **D4, par variante** : `valeur_recit(V, A, Belnap, Hyps)`. La sortie donne la valeur dans chaque variante
   inventoriée, avec `h(inventaire_non_exhaustif, variantes(E))`, et jamais « vrai dans la tradition ».
3. **Comparaison de l'accomplissement.** La valeur figurée vient du noyau, sur le schéma anonyme de l'événement nommé
   accompli. La valeur dans le récit vient de N. La relation est calculée par une table fixe : `concorde`,
   `compatible_non_departage`, `ecart_figure_recit`, `figure_contradictoire`, `sans_objet`. Les deux valeurs et leurs
   fondements sont gardés séparément. Pour sacrifice-isaac, la démonstration donne : figure
   `accompli_non_etabli`, récit (Gn 22) `non_accompli` sous `connaissance_non_attestee`, relation
   `compatible_non_departage`. Elle ne donne **pas** « non accompli dans la figure » (§ 0, point 4).
4. **Compatibilité de phase** : comme A, avec des schémas de phase plus riches (ancrage, substitution, ordre).
5. **Participants implicites** (F3) : « le titre ne nomme pas Abraham, le récit l'impose ». C'est un fait de `recit`,
   et il est rapporté comme tel. L'affectation à un référent figuré reste conditionnelle (B), ou n'est pas faite.

**Place de la déduction et de l'abduction** : la déduction seulement, dans N et dans `cmp`. Le choix d'une variante
n'est pas une abduction. On rend toutes les variantes.

### 6.3 Garanties

- **NI**, sous la condition S1 : N n'est pas une espèce de K. C'est **la** condition propre à C. CM1 montre ce qu'on
  perd sans elle : un fait figuré certain (V) devient contradictoire (B) par le récit. SPECIFICATION_K § 2.4 ne
  l'interdit pas aujourd'hui (audit R1A, § 7, point 8). Il faut un invariant écrit : « aucune espèce de K ne porte un
  fait interne à un récit », et un test statique sur les imports.
- **G1.** Les faits `redigee(…, proposee)` donnent `connaissance_non_attestee`, qui n'est jamais déchargée sans
  attestation. Une comparaison qui en dépend reste conditionnelle.
- **G2 à G6.** Ce sont les preuves du noyau, inchangées pour le côté figure. Pour le côté récit, la négation a sa
  propre liste (négation dite, substitution dite), mais cette négation ne sort pas de `recit` (G5 tient pour la figure).
- **G7.** Toutes les variantes sont rendues, et aucune n'est écartée par un ordre de traditions.
- **PROV.** Chaque fait cite sa source, son édition, son empreinte et sa localisation. L'hagiographie n'a pas de
  référence stable (R1B § 6.3) : la localisation y porte l'édition.
- **QK.** La qualification va de `attestee(lecture)` (C-ic) à `redigee(proposee)` (C-txt). Les deux ne se confondent
  jamais (F-16 : « qualifier sans retirer », et distinguer le démontré faux de l'incertain).
- **Réfutation (le risque réel).** Une erreur de N ne contamine pas la figure (NI). Elle fausse en revanche les
  comparaisons, qui sont une sortie lue par des utilisateurs. N rédigée par des agents de la même famille que les
  annotateurs du banc pose aussi une question de dépendance : un biais commun possible, déjà noté au PLAN.

### 6.4 Effet attendu

Aucun effet sur le canal de figure. Effets nouveaux :

- niveau `recit` (304 assertions de développement) : exprimable pour les épisodes de N, avec `selon_variante` pour F4 ;
- l'accomplissement de l'événement nommé dans le récit (fiche `accompli_dans_le_recit`) devient évaluable ;
- les participants implicites (F3) deviennent exprimables comme faits de récit ;
- les méta-assertions de mention (« Gn 22 précise l'âge d'Isaac ») sont tranchées par `mentionne/4` (P1).

Ce qui ne change pas : l'étalon de figure, les transferts C1, les omissions et la surgénération.

### 6.5 Ressources et coût

- **C-ic** : Iconclass (L1). Il réemploie le compilateur des libellés du chantier A. Les marqueurs de
  non-accomplissement sont lexicaux et n'ont pas été étiquetés (R1B § 7, limite c) : un banc de contrôle de ces
  marqueurs est nécessaire.
- **C-txt** :
  - LSG 1910 (domaine public), KJV (L4, Royaume-Uni), Douay-Rheims (domaine public aux États-Unis, L7) ;
  - Ovide, Perseus (L5, BY-SA) ;
  - Légende dorée (L6 Fordham, non commercial ; L7 Gutenberg) ;
  - Coran, traduction Rodwell (licence à vérifier) ;
  - Theographic (L8, BY-SA, non téléchargé) ;
  - FrameNet 1.7 (CC BY 3.0) pour les cadres `Attempt` et `Thwarting`.

  Une base N dérivée de textes BY-SA peut hériter du partage à l'identique : la propriétaire en décide (rejoint
  LIC.Q*).
- **Coût de construction** : de l'ordre de 10 à 30 faits par épisode, rédigés puis relus. Pour un premier lot, je
  recommande les épisodes à phases d'Iconclass, choisis **sans regarder le banc** (liste figée avant toute mesure).
  Sans relecteur humain (F-1, F-21), C-txt reste non attestée.
- **Reproductibilité** : textes téléchargés, avec empreintes ; compilation déterministe ; manifeste. Pas de LLM à
  l'exécution. À la construction, une rédaction par agent est une `redaction` au sens de SPECIFICATION_K § 2.4.

### 6.6 Expériences

X0 (avec mutation de N), X4 (niveau récit), X5 et X8.

### 6.7 Décisions

Q-R6 et Q-R9 (§ 8).

---

## 7. Expériences départageantes (partie de développement seulement ; critères fixés avant toute exécution)

Le cadre est celui de R3 : code et base figés, 64 lignes de développement, configurations C1 à C5. On ajoute C6
(description et champ `sujet`) et C7 (titre et `sujet`, sans description). L'étalon est le gel `1ca215a5…`. La
référence v1.1 et les fiches sont prises dans leur partie de développement. Aucune table, aucune entrée de N ni aucun
barème n'est construit en lisant le banc. Chacun est figé par empreinte avant la première exécution.

| id | ce qu'on mesure | critère (fixé d'avance) | départage |
|---|---|---|---|
| X0 | NI dynamique : `sortie_fig` (codes, statuts, preuves, empreinte du graphe) avec les couches actives ou non, et avec N, la table et le sujet vidés, permutés ou mutés (contradictions injectées dans N) | **0 différence** sur 64 lignes × {C1, C2, C6}. Une seule différence rejette l'architecture | A, B, C contre leurs mutants |
| X1 | transferts : codes ≥ conditionnel du canal de figure en C3, C5, C7, et en C4 par le champ `sujet` ; interdits par configuration | **0** en C3, C5 et C7, et en C4 par `sujet` ; en C1 et C2, au plus la ligne de base | D contre l'état actuel |
| X2 | précision et rappel de figure (options A, B, C ; intervalle apparié par groupe) | D contre 16e54e6 : chaque `exact` ou `generalisation` perdu est tracé, puis classé « abstention correcte » ou « perte » ; aucun seuil de gain. A, B, C contre D : identiques (conséquence de X0) | D |
| X3 | canal de sujet contre `codes_sujet`, par entrée (titre, sujet, les deux), avec un échantillon hors étalon jugé à l'aveugle comme en R3 | rapporté avec intervalle de Wilson. **Seuil de rétention proposé** (à confirmer par la propriétaire) : borne basse de la précision des `designe` ≥ 0,8. Rappel et taux d'`ambigu` rapportés sans seuil | A (couverture de la table) |
| X4 | D1 à D6 : `distinctions.py` refait, avec contrôle manuel, sur les 644 assertions | **`contraire` = 0** pour designation_individu, designation_recit et recit ; comptes de `compatible` par niveau rapportés | D < A < C |
| X5 | accomplissement : verdicts contre les fiches de développement (`accompli_dans_la_figure`, `accompli_dans_le_recit`) | **jamais `accompli_etabli`** si la fiche ne dit pas « oui » ; **jamais `accompli_refute`** si elle dit `indetermine` ; jamais `accompli` côté récit si elle dit « non » ; accord rapporté | A (côté figure) contre C |
| X6 | identification (B1, puis B2 à part) : l'épisode de la fiche parmi les candidats ; rang 1 ; écarts F6 signalés | **tous les statuts ≤ conditionnel ; l'ensemble rendu = l'ensemble admissible** (G1, G7). B2 : arrêt si la borne haute de la précision contre `codes_sujet` est < 0,5 (précédent F3) | B1 contre B2 |
| X7 | NI temporelle : passage contraint (5 000 ms, budget 50 000) | complétude du canal de figure identique, couches actives ou non | toutes |
| X8 | reproductibilité : double exécution | identité à l'octet (I9) ; manifeste des tables et de N | toutes |

**Puissance statistique.** Le développement compte 32 cas, dont 3 en F6 et 2 en F7. Les critères principaux sont donc
des **seuils de sûreté à tolérance nulle**, comptés exactement. Les mesures de performance ont des intervalles larges.
L'évaluation finale ne peut venir que de la partition scellée, ouverte une fois, selon un protocole fixé avant, et par
d'autres que les concepteurs. Le filtre (ii) doit d'abord exclure, ou compter à part, les `incomplet` sans preuve
(escalade c de la vérification).

---

## 8. Décisions qui reviennent à la propriétaire (formulées, non prises)

| id | question | options | conséquences |
|---|---|---|---|
| Q-R1 | Que signifie `genre: "titre"` sur le chemin du noyau ? (E1, audit R1A) | (a) une déclaration de titre : modalité `titre` ; (b) un genre sans effet, documenté dans D15 et INTEGRATION_NOYAU ; (c) une valeur refusée | (a) et (c) : 0 transfert C3. (b) : C3 devient un usage hors contrat, et le test `test_bout_en_bout.pl:54-56` (11H(JEROME) établi) doit être relu |
| Q-R2 | Comment déclarer un sujet, et que faire des genres non descriptifs ? (E2, E-a, escalade b) | (a) un champ `sujet` (protocole 1.4), inerte en figure ; (b) `non_ancre` par défaut hors des descriptions (version 1) ; (c) une hypothèse explicite de figuration sur toute assertion d'un texte `titre`/`notice` (option 3 de la vérification) ; (d) documenter la version 2 telle qu'elle est | (a) : sûr, sans coût de rappel ; un sujet envoyé en `texte` reste un risque. (b) : rappel des notices réelles 0,485 contre 0,897 (F3). (c) : les codes restent conditionnels sans description, ce qui viole T2 au sens du chantier. (d) : la protection reste accidentelle (41D2651) |
| Q-R3 | Quels canaux de sortie ? | (a) figure seule (D) ; (b) avec `sujets` ; (c) avec `comparaisons` ; (d) avec `identifications` | chaque canal ajoute un vocabulaire de statut propre et une version du protocole ; une mesure de figure ne lit que `sortie_fig` |
| Q-R4 | Statut et usage des codes de sujet | (a) `designe`, `designe_sous_hypothese`, `ambigu`, `non_resolu`, sans lien avec l'échelle de figure ; (b) les mêmes, plus l'interdiction de servir de données d'entraînement de figure ; (c) aucun code de sujet | l'objectif V1 (données d'entraînement) rend (b) prudent : une désignation peut être juste et l'image en figurer une autre (F6) |
| Q-R5 | Un nom d'épisode **dans une description** (« le sacrifice d'Isaac » ; `paires.pl:132`) | (a) une lecture compositionnelle (statu quo) ; (b) une désignation par l'auteur de la description : prémisse du code d'ombrelle, sans événement accompli ; (c) deux lectures, comme point d'ambiguïté (supervaluation) : seuls les codes robustes sur les deux lectures | (a) : accomplissement présumé, et la décision F-31 (génitif ≠ rôle) vaut contre la lecture « d'Isaac » = patient. (b) : exige la table de A ; les 71C131x interdits par E5 restent hors figure, sauf l'ombrelle, ce qui demande de relire E5. (c) : conforme au cadre, mais tout code lié à l'événement n'est que partiellement robuste. Dans tous les cas, `paires.pl:132` est relu **avant** le code |
| Q-R6 | Faut-il une base narrative N ? | (a) non ; (b) C-ic seulement (attestée par Iconclass, L1) ; (c) C-ic puis C-txt sur une liste figée ; sources et licences (L1, L4 à L8) ; qui relit (F-1, F-21) | sans relecteur humain, C-txt reste `connaissance_non_attestee` ; les sources BY-SA peuvent faire hériter N du partage à l'identique |
| Q-R7 | L'abduction d'identification | (a) dans une couche hors du noyau ; (b) dans NOYAU 0.4, avec extension de la liste fermée des natures ; barème des coûts ; B2 permis ou non | (b) est une modification du noyau (oracle, vérificateur, revue de sûreté) ; B2 fait courir le risque F3 |
| Q-R8 | Des codes de figure conditionnels sous identification (B+) ? | (a) interdits ; (b) dans un canal séparé ; (c) dans le canal de figure, « candidat au mieux » (lecture du cahier pour D15) | (c) viole NI et le critère T2 du protocole R3 ; (b) est compatible avec NI |
| Q-R9 | Les variantes de récit | (a) un monde par variante, valeur par variante, hypothèse d'inventaire ; (b) des points de lecture | (b) donne une nature fausse (`lecture`) à un choix qui ne porte pas sur le texte de l'entrée |
| Q-R10 | La désignation peut-elle **ordonner** la présentation des codes de figure ? | (a) jamais ; (b) en option de présentation déclarée et réversible, sans effet sur les statuts | (b) n'enfreint pas G7, mais oriente les consommateurs (données d'entraînement) ; NI au sens strict exige (a) |
| Q-R11 | Le postulat de clôture des mentions d'un texte fini (guide P1) dans le moteur | (a) admis comme `postulat_reference` déclaré, dans `lettre`, `doc` et `recit` seulement ; (b) refusé (méta-assertions inexprimables) | F-1 exclut une clôture générale conventionnelle des **désignations** ; celle-ci porte sur un texte, mais la décision reste à prendre |
| Q-R12 | Le moyen de R-PROJ | (a) une modalité `projete`, comme R-ANT, sans toucher au noyau ; (b) attendre `ancrage/2` dans le langage du noyau | (a) : les libellés modaux deviennent `non_prise_en_charge`, perte de couverture assumée. Le principe est déjà décidé (D3 du 29/11) ; (a) pourrait relever de l'orchestrateur |

---

## 9. Ordre recommandé

1. **D maintenant**, dans le cadre des décisions existantes : D15, I2, I6, D3 du 29/11, F-28.Q2, `ASSERTIONS.md:31`.
   - Les tests E3 s'écrivent d'abord, d'après la spécification.
   - La compilation des libellés de récit et le défaut 61 « individu + attribut » vont au chantier A.
   - Q-R1 et Q-R2 sont un préalable. Sans eux, toute mesure de A, B ou C est dominée par les transferts E1 et E2.
2. **Les chantiers A, B/C et #67 continuent, sans attendre R.** Ils portent l'essentiel des erreurs du canal de figure
   (disjonctions à un membre, 73D68, hyperonymie non désambiguïsée). R n'y change rien, par NI.
3. **A**, après Q-R2, Q-R3, Q-R5 et Q-R11 : la table, `doc`, `lettre`, le canal des sujets et la comparaison par
   schéma anonyme. A est la condition de B et de C, qui ont besoin de la désignation.
4. **C-ic** ensuite (attesté par Iconclass, coût faible), mesuré par X5. **C-txt** seulement après Q-R6, sur une liste
   d'épisodes figée sans regarder le banc.
5. **B1 en dernier**, comme expérience mesurée. Je ne recommande pas B2 (précédent F3). B+ est à refuser, ou à placer
   dans un canal séparé (Q-R8).

Pourquoi cet ordre :

- la sûreté d'abord : D ferme le seul chemin connu de certification indue (41D2651) ;
- le coût croissant ;
- les dépendances : A fournit la désignation à B et à C ;
- l'absence de tout gain en figure à attendre de A, B ou C (§ 0, point 1).

L'ordre ne s'appuie sur aucun compte par composant.

---

## 10. Tableau comparatif

| | D minimale | A mondes séparés, documentaire | B abduction nommée | C base narrative externe |
|---|---|---|---|---|
| idée | fermer E1/E2 ; aspect projeté ; récit ≠ nom | D3 = fait documentaire déduit d'une table | « l'image figure E » = explication des observations | D4 = base N par variante et source, lue par la seule comparaison |
| noyau, vérificateur, oracle | inchangés (domaine `projete` accepté) | inchangés | inchangés en (a) ; étendus en Q-R7 (b) | inchangés |
| connaissance nouvelle | aucune | table de désignation (Iconclass, Wikidata) | barème de coûts ; schémas (A ou C) | N (C-ic attestée ; C-txt rédigée, non attestée) |
| D1 | `fig` | `fig` + `lettre` | idem A | idem A |
| D2 | `fig` (inscription) | idem | conditionnelle, dans `abd` | faits de récit (participants) |
| D3 | non | **oui**, déductive | identification conditionnelle (autre affirmation que D3) | via A |
| D4 | non | non | non | **oui**, par variante |
| D5 | `fig`, aspect corrigé | idem | idem | idem |
| D6 | sujet inerte | **oui** (`doc`) | via A | via A |
| transferts C3/C4 (figure) | → 0 si Q-R1 (a)/(c) et Q-R2 (a) | idem D (NI) | idem D | idem D |
| transferts C1, omissions, surgénération | inchangés | inchangés | inchangés | inchangés |
| rappel de figure | inchangé ou en légère baisse (abstentions), expliquée code par code | identique à D (X0) | identique à D | identique à D |
| nouveaux canaux | aucun | sujets, comparaisons (côté figure) | identifications | comparaisons récit/figure |
| déduction / abduction | déduction | déduction | abduction au dernier étage seulement | déduction |
| garantie propre | aucune donnée nouvelle | clôture des mentions confinée (CM9) | G1, G7 sur la sortie (CM3, CM4) | N hors de K (CM1), monde ouvert dans le récit (CM5, CM6) |
| contre-modèle principal | défaut `non_ancre` coûteux (F3) | désignation juste, image autre (F6) | B2 = F3 ; B+ = T2 violé | erreur de N dans les comparaisons ; biais commun des rédacteurs |
| licences en suspens | aucune | L1 | L1 | L1, L4 à L8, SA |
| coût | faible | moyen | moyen, risque d'inutilité | élevé (C-txt) ; moyen (C-ic) |
| reproductible hors ligne | oui | oui (Wikidata figé) | oui | oui (Getty IA exclue) |
| décisions | Q-R1, Q-R2, Q-R12 | Q-R3, Q-R4, Q-R5, Q-R10, Q-R11 | Q-R7, Q-R8 | Q-R6, Q-R9 |
| dépend de | — | D | D, A (C) | D, A |

---

## 11. Limites et doutes

- **Les comptes de la typologie sont provisoires.** Les composants ne sont pas fiables. Les effets du § 3.4 sont donc
  énoncés par mécanisme, et aucun n'est chiffré comme gain.
- **Le théorème de découpage** est invoqué de mémoire (Lifschitz et Turner, 1994). Son application suppose que le
  noyau soit décrit fidèlement comme un programme stratifié sur U, avec les conditions S1 à S3. Le contrôle statique
  vérifie un graphe **abstrait**, écrit à la main. Il ne lit pas le code. X0 est la vérification qui fait foi.
- **Les esquisses** utilisent des bouchons du noyau (`noyau_evaluer/3`, `valeur_figure/3`). Les contre-modèles sont des
  modèles jouets de Belnap, non des exécutions du moteur.
- **Je n'ai pas mesuré** la couverture d'une table de désignation sur les titres du banc. La mesurer en lisant le banc
  ajusterait la table au banc. C'est X3, avec une table figée avant.
- **La notation exacte de l'érection de la croix** (CM3) n'a pas été vérifiée. L'exemple est symbolique.
- **Q-R5** touche une attente de test existante (`paires.pl:132`) et la règle E5 de l'étalon. C'est une question
  conceptuelle : je la remonte sans la trancher.
