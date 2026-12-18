# Chantier R, phase R1-A : audit formel des six distinctions (moteur à 16e54e6)

Rôle : formal-architect. Modèle employé : Opus 5.5 (claude-opus-5-5). Audit seulement, sans proposition d'architecture.
Aucun fichier du dépôt n'a été modifié. Le code audité est l'archive `git archive 16e54e6`, extraite dans
`src/` (ce dossier). Les chemins `fichier:ligne` sont relatifs à cette archive. Sauf mention contraire, le préfixe est
`oedipamaas/socle/`.

Les six distinctions (PLAN.md du chantier, l.1-17) :

- D1 : la satisfaction compositionnelle d'une description ;
- D2 : la résolution d'une désignation d'individu ;
- D3 : la résolution d'une désignation de sujet ou de récit ;
- D4 : les connaissances internes au récit de référence ;
- D5 : les assertions sur la situation effectivement figurée ;
- D6 : les assertions documentaires sur le sujet déclaré de l'œuvre.

Les numéros D1 à D6 désignent ces distinctions dans tout le document. Les décisions du registre gardent leur
identifiant complet (D3 de LANGAGE_REFERENCE, D15, D24).

---

## 0. Escalades (en tête, conformément au contrat)

**E1. Le genre « titre » contourne D15 et I2 au niveau de la modalité.**

- Ce que disent les documents :
  - DECISIONS.md:22 (D15) : « ce qu'il est seul à dire a la modalité `titre` : candidat au mieux, jamais établi ».
  - PLAN_V1.md:109 (I2) : « Ce que seul le titre dit est un indice (modalité `titre`) ».
  - Le protocole public accepte `genre: "titre"` (protocole.pl:148-149 ; docs/INTEGRATION_NOYAU.md:82).
- Ce que fait le code : la modalité `titre` ne s'applique qu'au champ `titre`. Le chemin est `texte_et_titre/3`, puis
  FinTitre = longueur du champ `titre` (oedipamaas.pl:1320-1325), puis `dit_par_le_titre/3` (oedipamaas.pl:1364-1375).
  Avec `texte` et `genre: "titre"`, FinTitre vaut 0 et tout le titre devient une prémisse `affirme`/`represente`. Sur le
  chemin du noyau, le genre ne sert qu'à l'ancrage, qui est inactif par défaut (interpretation.pl:898).
- La preuve par les sondes :
  - S01 (`titre`) et S15 (`texte` + `genre: titre`) portent la même chaîne, « Le Sacrifice d'Isaac par Abraham ».
  - S01 donne 0 code.
  - S15 donne 6 codes `conditionnel` (11I62(ABRAHAM), 71C119…). Leurs preuves de figuration sont tirées du titre :
    `j([],nom(v(p),['ABRAHAM']),appui(n_e_1_6,…,designation_par_cle('ABRAHAM')))`.
- Ce qui reste vrai : aucun code n'est établi aujourd'hui, pour deux raisons.
  - Aucune famille n'est justifiée (codage.pl:422-423 ; la sortie le dit aussi : « aucune famille justifiée »).
  - Le K historique laisse les noms sous `designation_supposee`.

  La garantie de statut d'I2 tient donc par accident. La garantie de modalité de D15 ne tient pas, si l'on lit
  `genre: titre` comme la déclaration d'un titre.
- L'ancien test va dans le même sens : `tests/plunit/test_bout_en_bout.pl:14,54-56` (chemin historique T1/T2, pas le
  noyau) attend 11H(JEROME) **établi** pour `{texte: "Saint Jérôme pénitent, sans son lion.", genre: "titre"}`.
- Décision à formuler (propriétaire) : que signifie `genre: "titre"` sur le chemin du noyau ?
  - (a) Une déclaration de titre : tout le texte reçoit la modalité `titre`.
  - (b) Un simple genre documentaire, sans effet sur la modalité. Il faut alors l'écrire dans INTEGRATION_NOYAU et
    dans D15.
  - (c) Une valeur refusée par le protocole du noyau.

**E2. Par défaut, le lecteur verse dans le graphe figuré ce que le texte rapporte d'un récit ou d'une source.**

- Les documents demandent le contraire :
  - docs/ASSERTIONS.md:31 : portée `source` (« un texte, un récit ») ; `non_ancre` « défaut hors des descriptions
    visuelles, REFONTE F1 ».
  - FONDEMENTS_SEMANTIQUES.md:181-196 : les textes sources et les contextes ouverts par « ordonne », « tente »
    forment des contextes séparés.
  - LANGAGE_REFERENCE.md:117 : les contextes non figuratifs « ne satisfont rien ».
  - ANNOTATION_REFERENCE.md:117-118 : « une source qui raconte et non qui décrit l'image » ne satisfait rien.
  - PLAN_V1.md:113 (I6) : les contextes sont séparés.
  - Garantie du chantier, PLAN.md:22 : « jamais de transfert automatique d'une connaissance du récit vers le graphe des
    faits figurés ».
- Ce que fait le code dans la commande publique :
  - La portée par défaut est `represente` (interpretation.pl:448).
  - La portée `source` n'est jamais écrite : `portee_jeton/3` (interpretation.pl:702-715) ne produit que `oeuvre` et
    `autre_oeuvre`.
  - L'ancrage, `non_ancre` compris, n'agit que sous `OEDIPAMAAS_REFONTE=1` (interpretation.pl:898, « prototype …
    en attendant la décision »). La sortie le confirme par `"refonte": false`.
  - « selon X » ne devient `cite(X)` que sous `OEDIPAMAAS_SURETE=citations` (interpretation.pl:449). Même alors,
    `qualifie/5` accepte tout énonciateur (satisfaction.pl:207-209).
- La preuve par les sondes :
  - S12 (« In the biblical story, a ram … was sacrificed instead of Isaac ») : `evenement(v_1_13,sacrifice)`, affirmé,
    `represente`, énonciateur `auteur`. « story » y est une entité figurée, rôle `lieu`.
  - S13 (« Selon la Genèse, Dieu ordonne à Abraham de sacrifier Isaac ») : `evenement(v_1_10,sacrifier)` affirmé,
    `represente` ; « Genèse » y est une entité `nom_propre` figurée.
  - S09 (« Dans l'histoire d'Abraham, … ») : 71C1 (« the story of Abraham », compilation `compilee`) est satisfait
    par une entité figurée de type `histoire`.
- La portée de la garantie du chantier : il ne s'agit pas d'un transfert depuis le K. Le K ne contient aucune
  connaissance narrative (§ 4.4). C'est la lecture qui confond D4 et D5 : un énoncé du texte sur le récit devient un
  fait figuré.
- Le prototype est déclaré dans le code. Mais il contredit la spécification écrite des assertions (ASSERTIONS.md:31),
  qui donne `non_ancre` comme défaut.
- Décision à formuler : faut-il activer l'ancrage par défaut, tenir ASSERTIONS.md pour une cible non atteinte, ou
  autre chose ? REFONTE est en suspens (interpretation.pl:897).

**E3. Aucun test de D15/I2 sur le chemin du noyau.**

- Les tests de titre qui existent :
  - `test_bout_en_bout.pl` passe par le chemin historique (`analyser_documents/3`, l.42 ; `raisonnement` chargé l.5).
  - `test_noyau.pl:118-119` est un test unitaire de satisfaction sur des atomes `mod(_, titre)` posés à la main.
- Aucun test ne fait passer un document muni d'un champ `titre` par `calcul_noyau_` / `dit_par_le_titre/3`.
- Le test métamorphique d'I2 (PLAN_V1.md:109, « déplacer une phrase dans le titre fait passer un code d'établi à
  candidat ») est sans objet aujourd'hui, puisque rien n'est établi. Aucun substitut n'existe, par exemple le passage
  de `affirme` à `titre` dans les prémisses.
- E1 est passé inaperçu faute de ce test.

---

## 1. Méthode et chemin du noyau

**Le chemin, établi depuis le point d'entrée public et non d'après les documents :**

- Lecture statique :
  - `socle/commande.pl` (8 lignes) appelle `oedipamaas:main/1`.
  - `charger_noyau/3` (oedipamaas.pl:510-521) charge les ressources, l'index des requêtes et `codage`, puis exécute
    `codage:indexer`.
  - Pour chaque document, `calcul_noyau_/7` (oedipamaas.pl:1048-1081) enchaîne :
    - `texte_et_titre/3` ;
    - `interpretation:interpreter/6` (l.1052) ;
    - `dit_par_le_titre/3` ;
    - `assertions:valider/2` ;
    - `codage:coder(L, Fs, indexe, [budget, echeance, k, preference], Codes)` (l.1061, sans l'option
      `derivations`) ;
    - puis `sortie_noyau`.
- Trace dynamique : un enrobage (`outils/trace_chemin.pl`) charge `oedipamaas.pl` de l'archive et écrit, à la sortie,
  la liste des fichiers source chargés (`modules_charges.txt`).
  - Sur le chemin : `adaptateur_historique`, `k/cles`, `analyse_corrigee`, `assertions`, `codage`, `conllu`,
    `connaissances_{commun,en,fr}`, `empreinte_code`, `interpretation`, `mondes`, `noms_propres`, `normalisation`,
    `oedipamaas`, `preference`, `protocole`, `renforcement`, `requetes`, `satisfaction`, `sortie_noyau`, `udpipe`,
    `verificateur`.
  - Hors du chemin : `raisonnement`, `scene`, `hypotheses`, `sujets`, `projection`, `definitions`,
    `requetes_iconclass` et `libelles_iconclass` (ces trois derniers ne servent qu'à la compilation de l'index),
    `satisfaction_reference`.
  - `mondes.pl` est chargé mais reste inerte sans `OEDIPAMAAS_REFONTE=1`.

**La base :**

- `/home/user/donnees/base` est refusée par le contrôle d'index (`index_perime`, code 2) pour le code de 16e54e6.
- La chaîne a donc été reconstruite dans `base/` : `outils/base/reconstruire_chaine.pl --tout --sans-registre`, avec
  les analyses Stanza existantes. Le journal est `reconstruction.log` : « chaîne reconstruite et acceptée par le
  contrôle ».
- Réserves :
  - pas de registre C14 ;
  - `wordnet` et `ressources` datent du 24/11 ;
  - le statut morphosémantique de `ressources.qlf` n'a pas été vérifié.

  Les sondes valent donc pour cette base et non pour une base qualifiée.

**L'exécution :**

- Variables : `LANG=C.UTF-8 LC_ALL=C.UTF-8`, `ulimit -v 7300000`, une seule charge de K à la fois.
- Commande publique : K historique, `--diagnostic`.
- 15 sondes (le maximum) : ce sont des sondes, hors banc, sans mesure de rappel.

---

## 2. Table distinction × composant

Légende :

- **R** : représenté ;
- **P** : représenté en partie ou seulement hors du chemin du noyau ;
- **—** : absent ;
- **C** : confondu avec une autre distinction (la cible est indiquée).

| Composant (chemin du noyau sauf mention) | D1 satisfaction compositionnelle | D2 désignation d'individu | D3 désignation de sujet / récit | D4 connaissances internes au récit | D5 situation figurée | D6 sujet déclaré (documentaire) |
|---|---|---|---|---|---|---|
| Protocole (protocole.pl:135-170) | R : texte, titre, description | — | — | — | — | P : `titre` seul canal ; `genre: titre` sans effet (E1) ; aucun champ « sujet » |
| Lecteur (interpretation.pl) | R : graphe entite/evenement/role/relation | R : `entite(E,nom_propre,_)`, `nom/4` ; C : les noms communs capitalisés du titre lus comme noms propres (S01, « Sacrifice ») | C→D1 : « histoire de », « story » lus comme entité figurée (S09, S12) | C→D5 : portée `represente` par défaut, `source` jamais écrite (E2) | R : polarité, modalité, portée `represente`/`oeuvre`/`autre_oeuvre` ; aspect absent (§ 6) | — |
| Ancrage (mondes.pl, interpretation.pl:896-910) | — | — | — | P : `histoire` = monde réel, pas monde du récit (mondes.pl:149-150) ; inactif par défaut | P : saillance, `dans_le_titre` (mondes.pl:221-224) ; inactif par défaut | — |
| Titre (oedipamaas.pl:1364-1375) | — | — | — | — | R : retire au titre la qualité de prémisse (modalité `titre`) | P : le titre n'est qu'un indice inerte, sans trace documentaire positive |
| Assertions (assertions.pl:35-36, 59, 72) | R : domaines fermés | — | — | P : la portée `source` existe dans le domaine, aucun producteur | R : `represente`, `anterieur`, `non_affirme` | P : la modalité `titre` existe |
| Compilation des libellés (requetes_iconclass.pl, definitions.pl, libelles_iconclass.pl ; hors chemin, l'index en est issu) | R : scène → graphe-requête | R : type `individu` → `nom(v(p),Ks)` | C→D2 : type `recit` → `nom(v(p),Ks)` (requetes_iconclass.pl:250) ; C→D1 : « the sacrifice of Isaac » → `type(e,sacrifice)` ; « story of Abraham » → `type(x,story)` | — | C : « to kill » de projet compilé en `evenement(kill)` simple (§ 6) | — |
| K (k/adaptateur_historique.pl) | R : `inclus/2` (hyperonymie WordNet attestée), `sens/4` qualifiés | P : clés de noms, sans individus (l.121-129) ; `designation_supposee` | — : aucune espèce narrative (SPECIFICATION_K §2.4) | — | — | — |
| Satisfaction et vérificateur (satisfaction.pl, verificateur.pl:660) | R : appuis, Belnap, INV-NEC | R : `nom` par `designation_par_cle` + hypothèse `designation` | C→D1/D2 (hérite de la compilation) | — | R : `qualifie/5` exige `affirme` + `represente` (l.207-211) ; aspect ignoré (l.835) | — |
| Codage et sortie (codage.pl:403-423, sortie_noyau.pl) | R : statuts séparés de Belnap et de la certification | R : hypothèse `designation` | — | — | — | — : « modalite »/« portee » « non fournies par le noyau » |
| Langage de référence (LANGAGE_REFERENCE, semantique_reference/ ; hors chemin) | R | R | P : contextes `histoire`, `source`, `titre` | P : contextes non figuratifs, sans contenu narratif | R : contextes figuratifs, ancrages `projete`/`en_cours`/`accompli` | P : contexte `titre`, sans statut documentaire |
| Modules F3 (scene.pl, hypotheses.pl, sujets.pl ; hors chemin, abandonnés) | — | — | P : hypothèses de sujet (méthode abandonnée, mesures/F3.md) | — | — | P : le titre « renforce » (REFONTE.md:64) |
| Tests | R : `paires.pl`, oracle | R | — | — | P : `paires.pl:132` impose la lecture compositionnelle de « Le Sacrifice d'Isaac » | P : D15 seulement sur le chemin historique (E3) |

---

## 3. Les distinctions, une à une

### 3.1 D1 : la satisfaction compositionnelle

**Les représentations :**

- Les requêtes compilées s'écrivent `requete_compilee(N,L,Type,Suff,Nec,Statut,Raisons,Famille)`. Par exemple, 71C131
  (`requetes_71C131.txt`, l.50102-50103) :

  ```
  Suff = et([type(e,sacrifice), nom(y,['ISAAC']), relation(e,of|de,y), nom(v(personne),['ABRAHAM'])])
  Statut = partielle, raisons [personne_heritee_non_liee, parenthese_non_lue("Genesis 22")]
  ```
- Les appuis :
  - `appui_core` pour le type (satisfaction.pl:795), pour le nom (l.807), pour l'événement (l.835), pour le genre
    (l.852, portée `oeuvre`) ;
  - `qualifie/5` (l.207-211) : polarité, `modalite(A, affirme)`, portée, énonciateur, et l'absence d'alternative.

**Les garanties :**

- INV-NEC (FONDEMENTS_SEMANTIQUES.md:277-294) : `Nec` est compilé à part.
- Belnap, dérivation et certification sont séparées dans la sortie. En S02/S03, la preuve de 71C131 porte `belnap: V`,
  `derivation.positive: true`, `certification.positive: false`, et le statut vaut `conditionnel`.
- Le vérificateur accepte la preuve.
- La hiérarchie Iconclass n'est pas une subsomption (I11, PLAN_V1.md:116). Un épisode fils (71C1313) n'établit pas
  71C131, et aucune sonde ne l'a fait.

**Le manque :** la satisfaction ne connaît que des types de mots. `type(e,sacrifice)` est satisfait par
`couverture(sacrifice, …5 sens)`, appui lexical `mot_egal_type`. Ces cinq sens comprennent 100227595 (« ritual
killing ») et les sens « renoncement ».

### 3.2 D2 : la désignation d'individu

**Les représentations :**

- Côté description : `entite(E, nom_propre, P)` et `nom(N, E, Chaîne, P)`.
- Côté K : `cle_de_nom` (adaptateur_historique.pl:121-129) ; aucun individu. `designe` n'existe que sous l'option
  `individus(convention_cle)`.
- L'appui est `designation_par_cle('ABRAHAM')`, sous l'hypothèse `designation_supposee(O,C,Ks)` de nature
  `designation`.
- Le monde est ouvert : aucune source de désignation exhaustive n'est déclarée (NOYAU_0_4.md § 6, l.564-682).

**Les garanties :**

- Monde ouvert (P7).
- Une liste de clés est une disjonction (D24 de NOYAU_0_4.md:231, 575, 603).
- La provenance est gardée dans la preuve.

**Les confusions :**

- Un nom commun capitalisé d'un titre est lu comme un nom propre. En S01, S04 et S15, « Sacrifice » devient
  `entite(e_1_2,nom_propre)` + `nom(n_e_1_2,e_1_2,'Sacrifice',…)`.
- UDPipe en anglais fusionne « sacrifice Isaac » en un nom (S06).
- Une classe d'épisodes est satisfaite par un nom seul. Exemple, 71C119 « Abraham and Hagar » :

  ```
  ou([et([nom(HAGAR), nom(personne, ABRAHAM)]), nom(e_1_1, ['ABRAHAM'])])
  ```

  Il en va de même pour 71C126, 71C25 et 71C25212. Ces codes sortent `conditionnel` dès qu'un texte nomme Abraham ou
  Isaac (S02, S03, S05, S07 à S11, S13, S15). La désignation d'un individu (D2) tient alors lieu de désignation d'un
  épisode (D3).

### 3.3 D3 : la désignation de sujet ou de récit

**Ce qui existe :** la typologie des libellés distingue `recit` (libelles_iconclass.pl:7, 77, 115 : « (story of) »,
« scenes from », « histoire de »), `individu`, `scene` et `classe`.

**Ce que la compilation en fait :**

- `recit` et `individu` sont compilés de la même façon, en `nom(v(p),Ks)` (requetes_iconclass.pl:250-260).
- Une scène hérite du nom de la personne de son ancêtre `recit`/`individu` (requetes_iconclass.pl:689-701 ;
  definitions.pl:553-558). D'où `nom(v(personne),['ABRAHAM'])` dans 71C131, avec la raison
  `personne_heritee_non_liee`.
- Un libellé de récit sans parenthèse est rangé en classe. Exemple, 71C1 « the story of Abraham », compilation
  `compilee` :

  ```
  type(x, story|histoire) ∧ nom(y, ABRAHAM) ∧ relation(x, of|de, y)
  ```

  Il exige donc une **entité figurée de type histoire** (D1). La sonde S09 le satisfait.

**Le manque :**

- Aucun atome ne dit « l'œuvre a pour sujet le récit R » ou « la scène figurée est l'épisode E de R ».
- Aucune nature d'hypothèse ne couvre l'identification narrative ou iconographique. La liste de NOYAU_0_4.md § 2
  (l.432-459) est fermée : `lecture_sens`, `inventaire_non_exhaustif`, `connaissance_non_attestee`,
  `connaissance_contestee`, `identite`, `designation`.
- Les natures de LANGAGE_REFERENCE §1.10-1.11 (`abduction`, `identification_iconographique`, `typique`,
  `convention`) n'existent pas dans le noyau.

**Les confusions :**

- D3 est réduite à D1 : un libellé de récit ou d'épisode est lu compositionnellement.
- D3 est réduite à D2 : un récit est lu comme le nom d'une personne.
- Le test `paires.pl:132-133` impose la lecture compositionnelle de « Le Sacrifice d'Isaac. » : `sacrifice` admis
  comme référent figuré, avec le genre `description`.

### 3.4 D4 : les connaissances internes au récit de référence

- **Dans le K :** rien.
  - Aucune espèce narrative (SPECIFICATION_K.md §2.4, l.86-134).
  - `hierarchie_documentaire` n'est jamais ⊑ sans règle de passage.
  - L'adaptateur n'expose que WordNet et WOLF.
- **Dans le lecteur :** les phrases qui rapportent le récit sont lues comme des faits figurés (E2 ; S09, S12, S13).
- **Dans mondes.pl :** `histoire` désigne le monde réel (le passé de l'œuvre, mondes.pl:149-150), non le monde du
  récit. Même actif, il ne représenterait pas D4.
- **Dans le langage de référence :** les contextes `histoire` et `source` ne satisfont rien (LANGAGE_REFERENCE.md:117).
  Rien n'y décrit le contenu d'un récit de référence, ni son usage par abduction (FONDEMENTS_SEMANTIQUES.md:410-450 en
  esquisse le principe).

**Ce qui empêche aujourd'hui un transfert depuis le K :** l'absence même de ces connaissances. Ce n'est pas une règle.
Aucune garantie écrite et testée n'interdit une règle future du K de la forme « épisode ⇒ faits figurés ».
SPECIFICATION_K §2.5 (postulats) et § 7 ne prévoient rien de propre au récit.

### 3.5 D5 : la situation effectivement figurée

**Les représentations :**

- La portée `represente` et la modalité `affirme`. Elles sont exigées par `qualifie/5`, et de la même façon par le
  vérificateur (verificateur.pl:660), l'interpréteur de référence (satisfaction_reference.pl:189) et l'oracle
  (tests/oracle/oracle_noyau.py:57-71, 201).
- La modalité `anterieur` (ASSERTIONS.md:53-87) retire l'appui. `construction_modale`/`construction_negative`
  rendent le libellé `non_prise_en_charge` (requetes_iconclass.pl:164-170, 511-513).

**Le manque :**

- Aucun ancrage `projete` / `en_cours` / `accompli` dans le langage des assertions du noyau (assertions.pl:35-36).
- L'aspect conatif (try, tenter), prospectif (s'apprêter, about to) et finalitif (pour, to) est sans effet. Voir § 6.

### 3.6 D6 : le sujet déclaré de l'œuvre

- **Le seul canal est le champ `titre`.** Ce que seul le titre dit est requalifié `titre` (oedipamaas.pl:1364-1375)
  et n'appuie rien (satisfaction.pl:207-211 ; NOYAU.md §1, l.44-56).
- **Aucun statut positif « désigné par le titre ».** D24 de PLAN_V1.md:535-537 (« documentation complète ») n'est pas
  tranchée. Elle est absente de REGISTRE_DECISIONS.md, et son identifiant entre en collision avec D24 de
  NOYAU_0_4/QUALIFICATION_NOYAU (listes de noms).
- **Aucune corroboration T7 :** titre « Saint Jérôme » + attributs décrits (CAHIER_DES_CHARGES.md:155-159).
- **Aucun champ « sujet » :** un champ inconnu est ignoré (protocole.pl:156).
- **Le comportement est plus strict que le cahier.** Un titre seul ne donne aucun code (S01 : 0 code), alors que le
  cahier dit « candidat au mieux » (CAHIER_DES_CHARGES.md:59). L'écart va dans le sens sûr, mais c'est un écart.

---

## 4. Les chemins vers le graphe des faits figurés, et leurs garanties

Le graphe des faits figurés est l'ensemble des assertions qui satisfont `qualifie(M,A,pos,represente,_)`.

| Chemin | Atteint-il le graphe figuré ? | Garantie | Où |
|---|---|---|---|
| Champ `titre` | Non : modalité `titre`, aucun appui | D15/I2 ; un test unitaire seulement (E3) | oedipamaas.pl:1364-1375 ; satisfaction.pl:208 |
| `texte` + `genre: titre` | **Oui**, comme prémisse `affirme` | aucune (E1) | oedipamaas.pl:1320-1325 ; S15 |
| Phrase de la description qui rapporte un récit ou une source (« dans l'histoire… », « selon la Genèse… ») | **Oui** | aucune sans REFONTE et SURETE (E2) | interpretation.pl:448-449, 898 ; S09, S12, S13 |
| Proposition au passé narratif (« was sacrificed ») | **Oui** sans REFONTE ; `histoire` (monde réel) avec REFONTE | mondes.pl (inactif) | mondes.pl:149-150 ; S12 |
| Prémisse admissible / antériorité | Non (`anterieur` n'appuie pas) | R-ANT | ASSERTIONS.md:42-87 |
| Connaissances du K (WordNet, WOLF) | Seulement comme liens lexicaux entre mots du texte et types ; jamais comme assertion nouvelle | qualification des connaissances (`attestee` / `hypothese(connaissance_non_attestee)`), provenance dans la preuve | adaptateur_historique.pl:20-27, 83-88 ; k_sacrifice.txt |
| Connaissance narrative (récit ⇒ scène) | Non : elle n'existe pas | absence de contenu, pas une règle | § 3.4 |
| Hiérarchie Iconclass | Non | I11 | PLAN_V1.md:116 |
| Hypothèses de sujet F3 (scene.pl, hypotheses.pl, sujets.pl) | Non : hors chemin, méthode abandonnée (précision 0,008 / 0,031 / 0) | l'absence de chargement (modules_charges.txt) | docs/mesures/F3.md ; HISTORIQUE.md:23 |

**Déduction et abduction :**

- Le noyau n'a pas d'abduction. Toutes ses dérivations sont des appuis déductifs sous hypothèses explicites.
- La séparation est donc garantie par l'absence d'abduction, non par une marque dans la preuve.

**Monde ouvert :**

- D3 de LANGAGE_REFERENCE (« ne pas établir n'est pas réfuter ») est respectée : S11 (« Abraham ne sacrifie pas
  Isaac ») ne réfute rien d'autre que les appuis du verbe nié, et Isaac devient `non_affirme`.
- Les noms restent sous `designation_supposee`.

---

## 5. Les événements non accomplis : où « sacrifice » est lu comme accompli

Il faut préciser la question. Le noyau ne lit jamais « accompli » positivement, puisqu'il n'a pas d'atome d'aspect. Il
**ne distingue pas** l'accompli du tenté, du projeté ou de l'interrompu. Les endroits exacts sont les suivants.

1. **Le lecteur, verbes d'aspect et de finalité.**
   - `modalite_jeton/3` (interpretation.pl:636-645) ne propage une modalité à un `xcomp`/`ccomp` que sous un
     `modal_verbe` (pouvoir, may, sembler, dire…, l.71-74).
   - Restent donc `affirme`/`represente` :
     - « s'apprêter à sacrifier » (S05 : `evenement(v_1_5,sacrifier)`, patient Isaac) ;
     - « tries to sacrifice » (S10) ;
     - « pour tuer » (S08 : `evenement(v_1_6,tuer)`) ;
     - « to kill » (S07) ;
     - « ordonne de sacrifier » (S13).
   - Ce comportement contredit ONTOLOGIE_EVENTUALITES.md:57-68 (« projeté » : « Abraham s'apprête à sacrifier
     Isaac », la décision D3 du 29/11) et FONDEMENTS_SEMANTIQUES.md:190 (« tente », « ordonne » ouvrent des
     contextes).
2. **La compilation des libellés, de façon symétrique.**
   - 71C1313 « Abraham picks up the knife to kill Isaac » est compilé avec `evenement(kill/tuer)` + patient Isaac, au
     même rang que `evenement(pick/prendre)` (requetes_71C131.txt, l.50110-50111). 71C13131 et 71C131311
     (« … to kill …, restrained ») sont compilés de même.
   - Le projet est donc lu comme un événement simple des deux côtés. S08 (« prend le couteau pour tuer ») satisfait
     71C1313 (`conditionnel`) par `couverture(tuer, …)`.
   - Inférence non sondée : « prend le couteau **et tue** Isaac » (accompli) produirait les mêmes atomes et le même
     résultat.
3. **La satisfaction.** `appui_core` de l'événement (satisfaction.pl:835-836) ne regarde ni l'aspect ni l'ancrage. Le
   vérificateur et l'oracle font de même.
4. **Le K : le seul lieu où « sacrifice » entraîne « tuer ».**
   - L'hyperonymie WordNet `attestee(prov(wordnet30,hyp))` donne sacrifice v 201326093 ⊑ kill v 201323958, et
     sacrifice n 100227595 ⊑ killing 100219012 (k_sacrifice.txt).
   - Inférence non sondée : une exigence `evenement(kill)` serait appuyée par « sacrifice » (en) sous `lecture_sens`
     (`sens_suppose`), puisque seul un des quatre sens est inclus (satisfaction.pl:1385). Elle le serait quel que soit
     l'aspect.
   - En français, aucun sens WOLF de « sacrifier » n'est 201326093 : le lien n'existe pas.
5. **Le nom « sacrifice ».**
   - Le libellé 71C131, nom d'un épisode **non accompli** dans le récit, est compilé en `type(e,sacrifice)`.
   - Une description qui dit « le sacrifice d'Isaac » le satisfait par un mot égal (S02, S03). Rien n'y distingue
     l'épisode nommé (D3) d'un sacrifice figuré (D5).
6. **La modalité `anterieur`**, seul dispositif temporel du noyau (ASSERTIONS.md:53-87), couvre l'antériorité, non le
   projet ni la tentative.

---

## 6. Les sondes (commande publique, K historique ; elles ne font pas partie du banc)

Fichiers : entrées dans `sondes.jsonl` ; sorties brutes dans `sorties_sondes.jsonl` (+ `.manifeste.json`) ; résumé dans
`resume_sondes.txt` ; assertions du lecteur dans `lecture_sondes.txt` (même chaîne que `calcul_noyau_`). Réserve :
l'entrée S09 de `lecture_sondes.txt` porte sur une phrase antérieure, remplacée ensuite ; S15 n'y figure pas.

Les 15 sondes sont complètes, sans `ecartes`, et aucune n'a de code `etabli`.

| Id | Entrée | Codes (statuts) | Lecture, extrait brut |
|---|---|---|---|
| S01 | `titre`: « Le Sacrifice d'Isaac par Abraham » | 0 | `modalite(e_1_2,titre)` … ; `entite(e_1_2,nom_propre)`, `nom(n_e_1_2,e_1_2,'Sacrifice',…)`, `relation(r_1_4,e_1_2,de,e_1_4)`, `relation(r_1_6,e_1_2,par,e_1_6)` |
| S02 | « Le sacrifice d'Isaac par Abraham. » | 11 conditionnel, dont 71C131 | preuve : `type(v(e_1_2),sacrifice)` par `couverture(sacrifice,100130846,[5 sens])`, `nom ISAAC` / `ABRAHAM` par `designation_par_cle`, hypothèses `connaissance_non_attestee`×5 (WOLF), `designation`×2, `sens_inventorie` ; `belnap V`, `certification.positive false` |
| S03 | « The sacrifice of Isaac by Abraham. » | 20 conditionnel, dont 71C131 | hypothèses : `designation`×2 + `inventaire_non_exhaustif` (anglais attesté) |
| S04 | `titre` « Le Sacrifice d'Isaac » + description sans nom (vieillard, couteau, garçon, ange) | 108 conditionnel, aucun 71C13* | titre : `modalite(…,titre)` ; description : `evenement(v_2_3,lever)` agent vieillard, patient couteau ; `saisir` agent ange |
| S05 | « Abraham s'apprête à sacrifier Isaac, mais un ange retient son bras. » | 78 conditionnel + 2 non_certifie ; 71C123, plus les codes tirés des noms | `evenement(v_1_5,sacrifier)` `affirme`, `represente`, `role(v_1_5,patient,e_1_6)` |
| S06 | « Abraham is about to sacrifice Isaac, but an angel stops him. » | 21 conditionnel | défaut de l'analyseur : `nom(n_e_1_5,e_1_5,'sacrifice Isaac')`, `coref(e_1_1,e_1_5)` |
| S07 | « Abraham raises his knife to kill Isaac; an angel restrains Abraham's hand. » | 87 conditionnel ; 71C131311 non atteint | `evenement kill` `affirme`, patient Isaac |
| S08 | « Abraham prend le couteau pour tuer Isaac. » | 56 conditionnel + 2 non_certifie, **dont 71C1313** | `evenement(v_1_6,tuer)` `affirme`, `represente` ; preuve `j([5],evenement(v(v_1_6),tuer),appui(…,couverture(tuer,…)))` ; hypothèses `connaissance_non_attestee`, `designation`, `identite`, `inventaire_non_exhaustif` |
| S09 | « Dans l'histoire d'Abraham, un bélier est sacrifié à la place d'Isaac. » | 112 conditionnel, **dont 71C1 (compilee)**, 71C11, 71C12, 71C13 | preuve 71C1 : `j([1],type(v(e_1_1),histoire),appui(e_1_3,…,couverture(histoire,…)))`, `nom ABRAHAM`, `relation de` |
| S10 | « Abraham tries to sacrifice Isaac. » | 15 conditionnel | `evenement(v_1_2,try)` agent Abraham ; `evenement(v_1_4,sacrifice)` `affirme`, patient Isaac |
| S11 | « Abraham ne sacrifie pas Isaac. » | 4 conditionnel (noms) | `polarite(v_1_3,neg)` ; `modalite(e_1_5,non_affirme)` (Isaac) |
| S12 | « In the biblical story, a ram caught in a thicket was sacrificed instead of Isaac. » | 37 conditionnel ; 71C1314 non atteint | `entite(e_1_4,story)`, `evenement(v_1_13,sacrifice)` `affirme`, `role(v_1_13,lieu,e_1_4)`, `role(v_1_13,patient,e_1_7)` (ram) |
| S13 | « Selon la Genèse, Dieu ordonne à Abraham de sacrifier Isaac. » | 11 conditionnel | `nom(n_e_1_3,e_1_3,'Genèse')` figuré ; `evenement(v_1_6,ordonner)` agent Dieu ; `evenement(v_1_10,sacrifier)` `affirme` ; énonciateur `auteur` |
| S14 | `titre` « The Sacrifice » + « A woman sits alone at a table. » | 28 conditionnel, aucun code de sacrifice | titre en modalité `titre` |
| S15 | `texte` « Le Sacrifice d'Isaac par Abraham », `genre: titre` | 6 conditionnel (11I6111, 11I62(ABRAHAM), 71C119, 71C126, 71C25, 71C25212) | preuve 11I62(ABRAHAM) : `figuration,[v(p)-e_1_6],[j([],nom(v(p),['ABRAHAM']),appui(n_e_1_6,…,designation_par_cle('ABRAHAM')))]` ; aucun 71C131, puisque « Sacrifice » est lu comme nom propre |

**Le contrôle du K (`outils/k_sacrifice.pl` → `k_sacrifice.txt`) :**

- `201326093 ~> 201323958 ; fondements [attestee(prov(wordnet30,hyp))]` ;
- `100227595 ~> 100219012 ; fondements [attestee(prov(wordnet30,hyp))]` ;
- les sens français de `sacrifier` et de `sacrifice` sont tous sous
  `hypothese(connaissance_non_attestee,prov(wolf,omw_1_4),…)`.

---

## 7. Contradictions et ambiguïtés, document par document

1. **DECISIONS.md:22 (D15) et CAHIER_DES_CHARGES.md:10-12, 59, 155-159.**
   - Le genre `titre` contourne la règle (E1).
   - Le cahier annonce « candidat au mieux » et une corroboration T7. Le noyau ne donne aucun code pour un titre seul
     et n'a pas de T7. C'est un écart dans le sens sûr, mais il n'est pas documenté.
2. **PLAN_V1.md.**
   - I2 (l.109) n'a pas de test sur le chemin du noyau (E3).
   - I6 (l.113) n'est pas tenu pour les sources ou récits rapportés (E2).
   - D24 (l.535-537) n'est pas tranchée, n'est pas au registre et entre en collision d'identifiant avec D24 de
     NOYAU_0_4.
3. **docs/ASSERTIONS.md.**
   - l.31 : le défaut `non_ancre` hors des descriptions visuelles est contredit par le code (défaut `represente`,
     interpretation.pl:448). La portée `source` est décrite mais jamais produite.
   - l.30 : la modalité `titre` est bien appliquée, mais seulement au champ `titre`.
4. **PLAN_F3.md, REFONTE.md §F3, mesures/F3.md.**
   - Le titre qui « renforce » une hypothèse de sujet (PLAN_F3.md:77 ; REFONTE.md:64) n'a aucun équivalent sur le
     chemin : la méthode a été abandonnée (mesures/F3.md).
   - HISTORIQUE.md:18 présente encore `mondes.pl` et `scene.pl` comme courants. C'est périmé pour `scene.pl` (hors
     chemin) et trompeur pour `mondes.pl` (chargé mais inerte).
   - REFONTE.md:20-35 (F1, `non_ancre` par défaut) n'est actif que sous la variable d'environnement.
5. **ONTOLOGIE_EVENTUALITES.md:57-68, 83-87, 102-145.**
   - Le projeté, l'en cours et l'accompli, ainsi que les situations, sont spécifiés mais n'ont aucune représentation
     dans le noyau (§ 5 ci-dessus).
   - L'exemple canonique « Abraham s'apprête à sacrifier Isaac » est lu comme un sacrifice affirmé (S05).
6. **LANGAGE_REFERENCE.md.**
   - Le titre y est un **contexte** (l.117), alors qu'il est une **modalité** dans le noyau. La correspondance n'est
     pas écrite au § 5 (l.779-817).
   - Les natures d'hypothèse du §1.11 (abduction, identification iconographique…) sont absentes de la liste fermée de
     NOYAU_0_4 § 2.
   - D3 de LANGAGE_REFERENCE (l.722-735) n'est réalisée que par l'interpréteur de référence (syntaxe.py:34-39), hors
     chemin.
7. **NOYAU_0_4.md.**
   - La liste fermée des natures (l.432-459) n'a pas de nature pour une identification narrative ou documentaire.
     C'est cohérent avec le code, mais cela bloque D3, D4 et D6.
   - § 6 (désignation, monde ouvert) est conforme au code.
8. **SPECIFICATION_K.md §2.4-2.5, § 7.**
   - Aucune espèce narrative, ce qui est conforme au code.
   - Rien n'interdit explicitement une future règle « épisode ⇒ faits figurés ». La garantie du chantier
     (PLAN.md:22) n'a pas d'ancrage normatif dans la spécification du K.
9. **FONDEMENTS_SEMANTIQUES.md.**
   - l.99-118 (faits encyclopédiques du monde réel) et l.181-204 (contextes des sources, de « tente », de
     « ordonne ») ne sont pas réalisés par le lecteur du noyau (E2, § 5).
   - l.241-252 (« poignard levé » comme hypothèse interprétative) : il n'existe aucune nature correspondante.
10. **ANNOTATION_REFERENCE.md:108-118.**
    - L'imminence et « une source qui raconte » doivent ne rien satisfaire, alors que le moteur les satisfait (S05,
      S12, S13).
    - Cet écart concerne le moteur et non l'annotation de référence, qui ne doit pas être modifiée d'après lui.
11. **tests/plunit/paires.pl:132-133.** Le test fixe la lecture compositionnelle de « Le Sacrifice d'Isaac. » (genre
    `description`). Il faut le relire à la lumière de D3 : ce n'est pas une erreur, mais c'est un choix implicite.
12. **REGISTRE_DECISIONS.md.** La D24 de PLAN_V1 (titres) y est absente.

---

## 8. Limites (numérotées)

**Du moteur, au regard des six distinctions :**

1. Aucune représentation d'un sujet, d'un récit ou d'un épisode distincte d'un type figuré (D1) ou d'un nom d'individu
   (D2).
2. Aucune connaissance narrative dans le K, et aucune espèce ni nature d'hypothèse pour en accueillir.
3. Aucun canal documentaire positif pour le sujet déclaré (D6). Le titre n'est qu'une absence d'appui.
4. La portée `source` et l'ancrage sont absents du chemin par défaut. Les récits rapportés deviennent des faits figurés
   (E2).
5. Aucun aspect : le projeté, le tenté, l'interrompu, l'ordonné et l'accompli sont indistincts, à la lecture comme à la
   compilation (§ 5).
6. L'hyperonymie sacrifice ⊑ kill s'applique sans condition d'aspect (§ 5.4).
7. `genre: titre` est sans effet sur la modalité (E1).
8. Un nom seul satisfait des classes d'épisodes (71C119, 71C126, 71C25, 71C25212).
9. Les noms communs capitalisés des titres sont lus comme noms propres. Une erreur de l'analyseur anglais (S06) peut
   fusionner verbe et nom.
10. `dit_par_le_titre/3` repose sur la fin de passage ≤ FinTitre. Un passage à cheval sur la frontière
    titre/description est théoriquement possible ; il n'a pas été démontré.

**De l'audit :**

11. La base a été reconstruite sans registre C14. Les sorties ne valent que pour elle.
12. Les inférences marquées « non sondée » (§ 5.2, § 5.4) sont tirées du code, non observées.
13. Quinze sondes en tout : pas de couverture systématique, et aucune mesure de rappel.
14. Le dump du lecteur pour S09 porte sur une phrase antérieure ; S15 n'a pas de dump du lecteur, et ses modalités sont
    déduites de l'existence d'appuis.
15. La surface `OEDIPAMAAS_REFONTE=1` / `OEDIPAMAAS_SURETE` n'a pas été sondée : ces options ne sont pas sur le chemin
    public.
