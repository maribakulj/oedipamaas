# Préparer l'intégration du noyau dans la commande publique : analyse (rôle : prolog-engineer)

Date : 28 novembre 2026. Dépôt : `/home/user/oedipamaas-v3-wt`, branche `claude/bancs-v3`, commit `25a4675`.
Aucun fichier du dépôt n'a été modifié (`git status` : seul `docs/SPECIFICATION_K.md`, non suivi, n'est pas de moi).
Aucune donnée de qualification n'a été ouverte (ni `banc_qualif*`, ni `banc_scelle`, ni `qualification_independante`).

Légende des degrés de preuve : **[lu]** lu dans le code ou les docs ; **[mesuré]** observé en exécutant ;
**[inféré]** déduit, non vérifié par exécution.

## 0. Ce qui a été fait

- Lecture : `docs/NOYAU.md`, `docs/INSTALLATION.md`, `CAHIER_DES_CHARGES.md` (§ 9, § 10, § 11), `docs/PLAN_V1.md`
  (C10), `docs/ARCHITECTURE_LANGAGES.md` (qui contient déjà l'arbitrage du 28/11), `docs/HISTORIQUE.md`,
  `pyproject.toml`, le socle (`commande.pl`, `oedipamaas.pl`, `raisonnement.pl`, `codage.pl`, `satisfaction.pl`,
  `verificateur.pl`, `udpipe.pl`, `conllu.pl`, `interpretation.pl` en partie, `connaissances_*.pl`, `sens.pl`), les
  outils qui appellent l'un ou l'autre, et l'audit `AUDIT_LANGAGES.md` (§ 1.4, § 7.3).
- Exécutions (brouillon, rien dans le dépôt) : la commande sur 10 textes et 9 lignes d'erreur que j'ai écrits moi-même
  (phrases inventées, pas de données de banc) ; le noyau (`codage:coder/4`) sur les mêmes assertions ; les temps ; les
  tests plunit concernés. Scripts et sorties brutes :
  `/tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/prolog-engineer_integration/`
  (`comparer.pl`, `deux.pl`, `cand.pl`, `prep.pl`, `minimal.pl`, `run1.out`, `run2.out`, `noyau_sortie.pl`).
- Tests lancés (tous passent, aucun modifié) : `test_bout_en_bout` 24/24 (28 s), `test_codage` 16 (+237 sous-tests),
  `test_noyau` 51, `test_compilateur` 23, `test_assertions` 14, `test_surete_lecteur` 13, `test_paires` 2 (+104 ; un
  test marqué FIXME échoue comme prévu), `test_conllu` 8, `test_normalisation` 14 (+237).
- Environnement : SWI-Prolog 11.0.0 ; la commande exige `LANG=C.UTF-8` pour un `--texte` non ASCII (sinon
  `FATAL ERROR: current locale cannot represent argv`, [mesuré]).

---

## 1. Le graphe d'appel de la commande publique aujourd'hui

### 1.1 Les deux « commandes » du dépôt

| Point d'entrée | Ce que c'est | Moteur | Statut |
|---|---|---|---|
| `swipl oedipamaas/socle/commande.pl …` | la commande de la V1 (README, INSTALLATION, CAHIER § 10) | lecteur C7 + **`raisonnement.pl` (T1/T2)** | c'est la « commande publique » visée |
| `oedipamaas` (`pyproject.toml`, `[project.scripts]`, `oedipamaas.cli:main` ; sous-commandes `base`, `coder`, `vecteurs`, `expliquer`) | la CLI Python de la version 0.2 | BM25 + régression logistique + règles Janus | historique (`HISTORIQUE.md`), mais **c'est elle que `pip install` installe** [lu] |

Le reste de l'analyse parle de la première. Le fait que le paquet installable pointe sur la seconde est un écart à
corriger dans la préparation (§ 5).

### 1.2 Options et entrées

`commande.pl` : `main :- current_prolog_flag(argv, Argv), oedipamaas:main(Argv)` [lu, `commande.pl:5`].

| Option | Défaut | Effet |
|---|---|---|
| `--base DOSSIER` | `''` → erreur, `halt(2)` | base compilée : `iconclass.qlf`, `wordnet.qlf`, `manifeste-iconclass.json` |
| `--texte T` | `''` | un seul document, résultat écrit sur la sortie standard (`json_write_dict`, largeur 100, indentation par tabulations) |
| `--langue fr|en` | `fr` | langue du texte ; toute autre valeur donne une erreur d'UDPipe (voir § 1.6) |
| `--genre G` | `inconnu` | `titre`, `cartel`, `notice`, `description`, `savant`, `inconnu` ; une autre valeur donne une erreur de validation des assertions |
| `--entree F.jsonl` + `--sortie S.jsonl` | `''` | lot : une ligne par document, sortie triée comme l'entrée, plus `S.manifeste.json` (nom : extension de `--sortie` remplacée par `.manifeste.json`) |

Pas d'`--aide`, pas de `--version`, pas de lecture sur l'entrée standard, pas de délai ni de budget, pas de choix
d'analyseur. Une option inconnue (`--help`, `--foo`) donne une exception brute
(`commandline_option `help' does not exist`), sans message d'usage, avec le code de sortie 2 [mesuré].
Le comportement dépend de variables d'environnement qui ne figurent pas dans `versions` [lu] :

| Variable | Effet sur la sortie | Dans `versions` ? |
|---|---|---|
| `OEDIPAMAAS_UDPIPE`, `OEDIPAMAAS_MODELES` | binaire et modèles UDPipe | oui (empreintes des modèles) |
| `OEDIPAMAAS_ANALYSEUR=stanza`, `OEDIPAMAAS_STANZA` | Stanza (processus `python3`), chemin par défaut **codé en dur** `/home/user/donnees/stanza` (`oedipamaas.pl:167`, `stanza_textes.py`) | oui (chaîne, sans empreinte des modèles) |
| `OEDIPAMAAS_REFONTE=1` | active l'ancrage v2 (`interpretation.pl:254, 822`), charge et construit la couche de sens `sens.pl` (≈ 50 000 `def/3` lus par `sens:aligner`), qui change T2 (`sens_accorde`) | **non** |
| `OEDIPAMAAS_SANS_SENS`, `OEDIPAMAAS_ANCRAGE=v1` | idem | non |
| `OEDIPAMAAS_SURETE` | options de sûreté du lecteur (X1 à X3) ; certaines appellent `satisfaction:lien_pos` sur K | non |
| `OEDIPAMAAS_SENS_EN=premier` | K anglais : premier sens seulement (mesure) | non |

Entrée JSONL (ligne par document) [lu, `oedipamaas.pl` en-tête et `texte_et_titre/3`] :
`{"id", "texte" | "description", "titre"?, "langue"?: "fr"|"en", "genre"?}`. `titre` seul est accepté (aucun code
établi, D15) ; titre + description sont concaténés (« Titre. Description »). Le `titre` détermine `FinTitre`.

### 1.3 Sortie, format exact [mesuré sur 10 documents]

Une ligne JSON par document, **clés triées alphabétiquement** (dicts SWI), sans champ de version de format :

| Champ | Contenu |
|---|---|
| `document` | l'`id` d'entrée, tel quel (peut être un entier ou `"?"`) |
| `versions` | `{analyseur, base, entree, moteur, regles}` : `moteur` = `"1.0.0-j1"` (constante `version_moteur/1`) ; `base` = `"iconclass <commit> ; wordnet 3.0"` ; `analyseur` = `udpipe ; <fichier> <sha256> …` ou `stanza 1.10.1 (modèles <dossier>)` ; `entree` = sha256 du texte analysé ; `regles` = sha256 de la concaténation des sources de **9 fichiers** (`assertions, conllu, interpretation, raisonnement, udpipe, oedipamaas, arbre, notation, mondes`) |
| `etablis`, `candidats`, `contredits` | listes de codes (ci-dessous) |
| `objets` | `[{id, tete, nom (chaîne|null), passage [d,f], texte}]` : les référents du lecteur |
| `incompris` | `[{passage, texte, raison}]` |
| `erreur` | chaîne, à la place de tout le reste sauf `document` |

Un code : `{code, uri, libelle (anglais), statut: etabli|candidat|contredit, type_preuve: T1|T2|T6, objet (id de
référent), preuve: {regle: nom_explicite|chose_decrite|repli_ancetre_commun, premisses: [{assertion (terme Prolog
écrit en chaîne), passage [d,f], texte}], iconclass: [codes]}, raison?}`. `raison` (candidats) : `ambigu`,
`recit_biblique`, `alternative`, `modalite(possible)`, `portee(…)`, `enonciateur(…)`, `non_admissible`,
`preuve_non_verifiee` ; (contredits) : `negation`.

Manifeste de lot (`S.manifeste.json`) : `{versions, entree, documents, erreurs, codes_etablis, duree_s, ms_par_document,
sha256_sortie}`. Sur la sortie standard, une ligne : `{documents, erreurs, codes_etablis, ms_par_document}`.
`duree_s` **inclut le chargement de la base** (≈ 7 s sur 10 documents, d'où 1 179 ms par document [mesuré]).

Écarts entre le CAHIER § 9 et le code [lu] : le cahier prévoit `sous_preuves`, `boite` (objets), et des `contredits`
réduits à `{code, raison, passage}` ; le code rend des objets complets (statut, preuve) et pas de `sous_preuves`.

### 1.4 Le chemin du texte aux codes Iconclass

```
commande.pl → oedipamaas:main/1 → analyser_documents/3
 ├─ charger_base/1 : iconclass.qlf, wordnet.qlf, morphologie.pl (+ indexer), raisonnement:preparer
 │                    [REFONTE=1 seulement : sens.pl, sens:aligner]                      ← bagage T1/T2
 ├─ versions/2 : manifeste-iconclass.json, udpipe:configuration, hachage de 9 sources
 ├─ udpipe:analyser_lot/3 (une fois par langue) → processus UDPipe → CoNLL-U → conllu:conllu_phrases/2
 └─ par document, resultat/4 (isolé par catch) :
      interpretation:interpreter/6      lecteur C7 : phrases → assertions     (aucune connaissance d'Iconclass)
      dit_par_le_titre/3                passages du titre : modalité « titre »
      assertions:valider/2              erreur structurée si invalide
      raisonnement:coder/2   ←←←        T1/T2 : ICI le raisonneur ancien
      objets/2, incompris/2, sha256 du texte
```

Le raisonnement ancien, `raisonnement:coder/2` [lu] : pour chaque `entite/3` du graphe : portée `oeuvre` → rien ;
entité niée (`assertions:contredit`) → ses notations T2 sont `contredits` ; sinon T1 si l'entité porte un nom
(notations dont le nom normalisé est celui de la notation à nom d'une personne ; filtres : lieu, nom de lieu de
WordNet, titre de saint) ; sinon T2 (notations dont un élément du libellé principal est la tête ; hors lettres
doublées ; accord de sens si la couche de sens est chargée) ; une seule notation → `etabli` (sauf notation biblique
« hors contexte » dans un récit → candidat `recit_biblique`) ; plusieurs → candidats `ambigu` (T6 désactivé, D11,
`t6_actif` jamais affirmé) ; entité non admissible → candidats avec la cause ; enfin chaque établi est revérifié par
`raisonnement:verifier/2` (sinon rétrogradé `preuve_non_verifiee`).

Le chemin du noyau, aujourd'hui **hors commande** [lu ; mesuré], par exemple `outils/vertical/coder.pl`,
`outils/graphes/coder_graphes.pl`, `outils/bancs/mesurer_moteur.pl`, `outils/croise/croiser.pl` :

```
(mêmes étapes de lecture) → charger_base → load ressources.qlf (WOLF) et requetes_index.pl → use_module(codage), codage:indexer
 → codage:coder(Langue, Faits, indexe, Options, Resultats)
     normalisation:enrichir/3 (aucune règle certaine aujourd'hui : le graphe est inchangé)
     candidates/5 : clés du graphe (noms + alias, mots atteints par K) → requêtes compilées de l'index
     satisfaction:satisfaire_lot/5 sur la suffisante et sur la nécessaire de chaque requête
     statut/9 : verificateur:verifier/5 sur chaque preuve → statut
 → [code(Notation, Statut, Détail, annexe(Complet, Necessaire))], triés
```

### 1.5 Ce qui passe par `raisonnement.pl` et ce qui passe déjà par le noyau

| Étape | Via `raisonnement.pl` | Via le noyau | Remarque |
|---|---|---|---|
| Codes de la commande (`etablis`, `candidats`, `contredits`) | **oui, entièrement** (`oedipamaas.pl:127`) | non | seul appel de `coder/2` hors test |
| Index des libellés (`def/3`, `nom_notation/2`) | `preparer/0` appelé par `charger_base` (**pour tous les outils**, et par `coder/2`) | — | ≈ 4 s, 50 325 faits `def/3` + 1 506 `nom_notation/2` [mesuré] |
| Lecteur (`interpretation.pl`) | non | **charge** `satisfaction`, `requetes`, `connaissances_en/fr` ; ne s'en sert que par les options de sûreté (`interpretation.pl:752, 758`) | le noyau est déjà dans le graphe de chargement de la commande (14 fichiers) |
| K (`connaissances_commun.pl:37`) | `cle_de_nom` = `raisonnement:normaliser_nom` | le noyau en dépend | **le noyau dépend de `raisonnement.pl` par K** |
| Charger `codage` | charge `arbre`, `notation`, `raisonnement` (par K) [mesuré] | | le test d'indépendance (`test_noyau.pl:56`) ne le voit pas : il utilise `connaissances_essai`, pas K |
| `versions.regles` | couvre `raisonnement`, `arbre`, `notation`, `mondes`… | ne couvre **ni** `codage`, `satisfaction`, `verificateur`, `requetes`, `normalisation`, `connaissances_*`, ni `requetes_index.pl` | à refaire pour une sortie du noyau |

### 1.6 Comportements d'erreur observés [mesuré]

| Entrée | Résultat |
|---|---|
| ligne JSON invalide | `{"document":"?","erreur":"texte absent ou vide"}` (la cause réelle, `erreur_lecture`, est perdue) |
| `texte` vide ou absent | `erreur: "texte absent ou vide"` |
| `langue: "de"` | message d'erreur sur stderr (`Domain error: langue`), document : `erreur: "analyse impossible"` |
| `genre` hors liste | `erreur: "[doc(genre(inconnu_genre))]"` (terme Prolog écrit) |
| `id` manquant | **tout le lot s'arrête** (`key id does not exist`, `analyses_langue` hors `catch`) |
| `id` entier | accepté, `document` reste entier |
| code de sortie | `0` même si des documents sont en erreur ; `2` seulement pour un défaut d'usage |

CAHIER § 11 : « entrée invalide → erreur structurée, comptée dans le manifeste ; jamais une sortie faussement
réussie ». Le cas « `id` manquant » le contredit ; les erreurs sont des chaînes sans code.

---

## 2. L'inventaire de `raisonnement.pl`

Exports : `preparer/0`, `coder/2`, `verifier/2`. Appelés de l'extérieur **sans être exportés** : `normaliser_nom/2`,
`tete_mot_cle/2`, `sens_de_lieu/1`, `def/3` (accès qualifié `raisonnement:…`, qui contourne l'export).

### 2.1 Prédicat par prédicat

« Famille » : **T1/T2** = ancien algorithme ; **U** = fonction utilitaire réutilisée ; **F** = format de sortie ;
**T6** = désactivé. Les numéros de ligne sont ceux du fichier.

| Prédicat (ligne) | Ce qu'il fait | Appelants | Famille | Tests |
|---|---|---|---|---|
| `preparer/0` (37) | construit `def/3` (libellé principal → notation, par langue) et `nom_notation/2` (nom normalisé → notation de personne) à partir d'`iconclass:` | `oedipamaas:charger_base` (l. 41) ; `raisonnement:coder` (232) ; indirectement `sens.pl` (lit `def/3`, l. 90 et 96) | T1/T2 | aucun direct ; `test_bout_en_bout` |
| `element_principal/4` (57) et ses auxiliaires `hors_parentheses_split`, `decouper`, `nettoyer_element`, `sans_notes`, `symbolique`, `note`, `sans_article`, `sans_et_final`, `premier_segment`, `dernier_segment` (78–121) | découpe un libellé Iconclass en éléments (mots-clés de T2) | `preparer` seulement | T2 | aucun direct |
| `notation_a_nom/2` (123), `personne/1` (129, tabulé), `mot_de_personne/1`, `mot_de_non_personne/1` (133–136) | notation dont le dernier niveau est un nom ; est-ce une personne | `preparer`, `element_principal` | T1 | aucun direct ; `test_bout_en_bout` (`sainte`, `pas_un_ordre`, `lieu`) |
| `tete_mot_cle/2` (138) | ôte « (rôle) » d'un mot-clé (« Pierre (St) » → « Pierre ») | `preparer` ; **`definitions.pl:422`** (qualifié) | **U** (fonction pure sur atome) | aucun |
| `normaliser_nom/2` (141), `sans_accent/2`, `accent/2` (145–150) | majuscules, accents français ôtés (é è ê ë à â î ï ô ö ù û ü ç É È À Ç), espaces simples | `preparer`, `candidats_t1`, `nom_de_lieu` ; **K** `connaissances_commun:cle_de_nom` ; `definitions.pl` (6 lignes : 351, 419, 422, 514, 533, 541) ; `requetes_iconclass.pl` (155, 332) ; `sujets.pl` (239) ; `compilation.pl` (63) ; `projection.pl` (52, 75, 142, 184) ; `scene.pl` (28) — 16 appels qualifiés hors fichier | **U** (aucune dépendance : primitives seules) | **aucun test ne la nomme** ; couverte seulement par les chaînes qui l'appellent |
| `langue/2` (152) | lit `doc(L, _)` dans les faits | `candidats_t2`, `regle_tient` | T1/T2 (trivial) | indirect |
| `candidats_t1/3` (155) | notations T1 d'une entité nommée | `preuve_entite`, `regle_tient` | T1 | `test_bout_en_bout` |
| `lieu/2`, `preposition_de_lieu/1`, `tete_de_lieu/1` (165–175) | un nom propre en position de lieu n'est pas une personne | `candidats_t1` | T1 | `ville`, `lieu` |
| `nom_de_lieu/1` (177) | un nom qui a un sens de lieu dans WordNet | `candidats_t1` | T1 | `ville` |
| `sens_de_lieu/1` (181, tabulé) | un synset est-il sous « location » (100027167) par `wordnet:hyp/ins` | `nom_de_lieu` ; **`sujets.pl:360`** (qualifié) | **U** (dépend de `wordnet:` à l'exécution) | aucun direct |
| `titre_de_saint/1`, `saint/1`, `filtre_titre/2` (184–189) | « Saint X » restreint aux 11H/11HH | `candidats_t1` | T1 | `cartel_fr`, `sainte`, `sienne` |
| `candidats_t2/3` (191) | notations T2 d'une entité (tête = élément du libellé) | `preuve_entite`, `regle_tient`, `coder_entite` | T2 | `paysage`, `cartel_*` |
| `sens_accorde/3`, `sens_dominant_de/2` (201–212) | filtre par la couche de sens (REFONTE F2), si elle est chargée | `candidats_t2` | T2 | aucun (la couche est absente par défaut) |
| `lettre_doublee/1` (214) | exclut les notations à lettre doublée (T10 non certifié) | `candidats_t2` | T2 | indirect |
| `ancetre_commun/2`, `commun_a/2` (219–229) ; `t6_actif/0` (34) | repli T6 sur l'ancêtre commun | `coder_entite` (si `t6_actif`, **jamais affirmé**), `regle_tient` | T6, **mort en production** | aucun |
| `coder/2` (231), `trier/2`, `coder_entite/4` (245), `preuve_entite/4` (273), `admissible_entite/3` (277), `hors_contexte_biblique_dans_un_recit/2` (282), `raison_non_admissible/3` (286) | l'algorithme T1/T2 | **commande** (`oedipamaas.pl:127`) ; `test_bout_en_bout` (l. 117) | T1/T2 | `test_bout_en_bout` (24 tests, passent) |
| `code/6` (295), `type_preuve/4`, `statut_json/3`, `premisses/4`, `premisse/4`, `passage/5` (306–331) | construit le dict d'un code (uri, libellé, prémisses avec passages et texte) | `coder_entite` | **F** (contrat de sortie de la commande ; `passage/5` et l'`uri` sont réutilisables, le reste suppose T1/T2) | `preuves` (prémisses = texte exact) |
| `verifier/2` (333), `premisse_verifiee/2`, `regle_tient/6` (341–354) | revérification légère d'un code établi | `coder` (partition), `test_bout_en_bout` (`preuve_falsifiee`) | T1/T2 | `preuve_falsifiee` |

### 2.2 Ce qui est utilitaire et légitimement réutilisé

Trois fonctions, aucune ne fait partie de T1/T2 par nature :

| Fonction | Dépendances | Utilisée par (hors raisonnement) | Poids pour le noyau |
|---|---|---|---|
| `normaliser_nom/2` (+ `sans_accent/2`, `accent/2`) | aucune (builtins : `atom_codes`, `maplist`, `upcase_atom`, `normalize_space`) | K (`cle_de_nom`) ; compilateur C3 (`definitions`, `requetes_iconclass`, `compilation`, `scene`, `sujets`) ; `projection` (premier jet) | **critique** : c'est la clé des noms propres du noyau (`K:cle_de_nom`), donc ce que les requêtes compilées et le graphe doivent partager |
| `tete_mot_cle/2` | aucune (`sub_atom`) | `definitions.pl` | compilateur seulement |
| `sens_de_lieu/1` | `wordnet:hyp/2`, `wordnet:ins/2` (base, à l'exécution) ; tabulation | `sujets.pl` | méthode des profils (abandonnée), mais chargée par `definitions`, `libelles_iconclass`, `scene` |

`def/3` est lu par `sens.pl` (prototype F2 de la refonte) : c'est un état de T2, pas un utilitaire.

### 2.3 Ce qu'il faudrait pour séparer les fonctions réutilisées, sans changer leur comportement

Noms et dépendances (propositions, à confirmer ; je n'ai rien créé) :

| Nouveau module (nom libre ; éviter `noms`, `normalisation`, `notation`, `cles`, qui existent) | Contenu déplacé tel quel | Dépendances du nouveau module |
|---|---|---|
| p. ex. `formes_de_noms.pl` | `normaliser_nom/2`, `sans_accent/2`, `accent/2`, `tete_mot_cle/2` | aucune |
| p. ex. `lieux_wordnet.pl` (ou dans le même module) | `sens_de_lieu/1` (avec sa tabulation) | `wordnet:hyp/2`, `wordnet:ins/2` à l'exécution (comme K) |

Modifications nécessaires (toutes mécaniques) :
1. 16 appels `raisonnement:normaliser_nom` → le module neutre ; 1 `raisonnement:tete_mot_cle` ; 1
   `raisonnement:sens_de_lieu` (`sujets.pl:360`). Le plus sûr : `raisonnement.pl` **importe** le module neutre au lieu
   de définir ces prédicats, donc l'ancienne commande garde exactement ses appels internes.
2. `connaissances_commun.pl` : `:- use_module(raisonnement, [])` → le module neutre. Effet : charger K ou `codage` ne
   charge plus ni `raisonnement`, ni `arbre`, ni `notation` [mesuré : aujourd'hui ils sont chargés].
3. `charger_base` : l'appel `raisonnement:preparer` (≈ 4 s) et `morphologie:indexer` (≈ 1,6 s) ne servent ni le lecteur ni
   le noyau (aucune référence à `iconclass:`, `arbre:`, `notation:`, `morphologie:` dans `interpretation`, `mondes`,
   `assertions`, `satisfaction`, `verificateur`, `requetes`, `normalisation`, `codage`, `connaissances_*` [lu]) ; ils
   servent T1/T2, `sens.pl` et le compilateur. Quinze outils appellent `oedipamaas:charger_base` ; il faut un
   chargeur du noyau distinct d'un chargeur de la compilation, sans que la commande soit le chargeur des outils.
4. `versions.regles` : la liste des fichiers hachés change (voir § 3).
5. Les tests : un test d'équivalence ancien/nouveau de `normaliser_nom` (toutes les chaînes `nom` d'`iconclass`, les
   mots-clés, des chaînes Unicode tirées), un test que charger `connaissances_en`/`connaissances_fr`/`codage` ne charge
   ni `raisonnement`, ni `arbre`, ni `notation`, ni `iconclass`. Il n'existe aujourd'hui aucun test de `normaliser_nom`.

Pièges [lu] : `sans_accent` ne couvre que les accents français (pas `ä`, `ñ`, `ø`, `ß`…) ; c'est un comportement à
conserver à l'identique, pas à corriger dans ce lot (il fixe les clés de K et des requêtes compilées). Le hachage
`regles` change dès qu'un des 9 fichiers change : les anciennes sorties ne portent donc plus le même `regles` (aucun
doc ne l'épingle).

---

## 3. Ce que `codage.pl` et le noyau offrent pour la commande

### 3.1 Entrées, sorties, statuts

| Élément | Contenu [lu] |
|---|---|
| Appel | `codage:coder(+Langue, +Faits, +Mode, +Options, -Resultats)` ; `Langue` ∈ {`en`, `fr`} (`k/2`) ; `Mode` : `indexe` (le seul réaliste) ou `exhaustif` (les ≈ 81 000 requêtes : contrôle) ; `Options` : `k(K)`, `normaliser(non)`, `budget(N)`, `derivations(oui)` |
| Entrée | les assertions déjà validées (`coder/5` ne valide pas ; `satisfaction` contrôle le graphe par requête) ; les requêtes viennent de `BASE/requetes_index.pl` (`requete_compilee/8`) |
| Sortie | `[code(Notation, Statut, Détail, annexe(Complet, Necessaire))]` triée : **des termes Prolog, pas du JSON** |
| Statuts | `etabli`, `etablissable`, `candidat`, `conditionnel`, `conditionnel_par_derivation`, `contradictoire`, `non_certifie`, `suffisante_ecartee`, `incomplet`, `rejete_par_le_verificateur`, `sans_suffisante`, `suffisante_mal_formee` |
| Détail | liste de `preuve(Id, Versions, Regime, Sigma, Justifications, Hypotheses)` pour `etabli`/`etablissable`/`candidat`/`conditionnel` ; réfutations `refutation(Sigma, substitution, Fondements)` pour `suffisante_ecartee` ; `derivation(Hypotheses, Preuves)` ; erreurs pour `mal_formee` |
| Preuve | `Versions = [noyau('noyau 0.3'), connaissances(…), graphe(empreinte)]` ; `Regime` figuration/classement ; `Sigma` ; justifications `j(Chemin, Atome, appui(Assertion, Entité, Passage, Lien))` ; hypothèses (`distinction_supposee`, `sens_suppose`, `negation_autre_sens`) |
| Certification | chaque preuve est acceptée par `verificateur.pl` (programme séparé) avant que le statut soit donné ; `Complet = incomplet` si le budget (300 000 appuis par requête) s'épuise : jamais de conclusion négative |
| Règle de l'établi | `etabli` exige : suffisante `etablie` (sans hypothèse), compilation `compilee`, **famille de constructions justifiée** (`familles_justifiees/1`, I3, C3.3), vérificateur d'accord. **`familles_justifiees/1` n'est affirmé nulle part** [lu : grep] ; `V2.md` : « aucun code n'est établi ». Donc **le noyau ne rend aucun `etabli` aujourd'hui** ; son meilleur statut est `etablissable` |

### 3.2 Ce qui manque pour une sortie de commande équivalente

| Manque | Détail |
|---|---|
| Intégration | aucun appel de `codage` dans `oedipamaas.pl` ; chargement de `ressources.qlf` (WOLF, K français) et de `requetes_index.pl` ; `codage:indexer` (une fois par processus, état global dynamique `cle/3`) |
| Sérialisation | aucun JSON de preuve n'existe : les outils rendent des comptes et des listes de notations, jamais la preuve (`coder_graphes.pl` écrit les termes en `~q`). Il faut spécifier le JSON d'une preuve (variables `v(x)`, `appui/4`, `chemin/2`, hypothèses) |
| Champs de l'ancien contrat | `libelle` et `uri` demandent `iconclass.qlf` (aucun accès à Iconclass dans le noyau) ; `objet` : `Sigma` peut lier plusieurs référents, et un code peut avoir **plusieurs preuves** ; `premisses` (texte exact et positions) : dérivables des justifications + `passage/3` + `texte/1` du graphe, à écrire ; `type_preuve` T1/T2/T6 : sans équivalent (le noyau a un régime et une **famille** de la requête, p. ex. `gabarit/1/[[type]]`) ; `raison` des candidats (`modalite`, `alternative`, `portee`) : le noyau ne dit pas pourquoi il n'établit pas (absence de code) |
| Délai et budget | `satisfaction` accepte `temps(S)` mais `codage` ne transmet que `budget(N)` ; les délais sont posés par les outils (`call_with_time_limit`, `call_with_inference_limit` dans `outils/vertical/coder.pl`), pas par la commande |
| Versions | `noyau`, `connaissances`, empreinte du graphe sont dans chaque preuve, mais **`requetes_index.pl` n'a pas de manifeste** (version du compilateur, de `definitions_index`, de `libelles_lus`, de Stanza) ; `versions.regles` ne couvre pas le noyau |
| Test | aucun test ne fait `texte → codage:coder` avec la vraie base : `test_codage` utilise un K et un index synthétiques ; la CI ne lance pas les tests qui demandent `OEDIPAMAAS_BASE` |
| Réduction | le noyau rend « toutes les notations, sans réduction aux plus précises » (I11) : 19 à 381 codes par texte, contre 0 à 7 établis + quelques candidats pour T1/T2 [mesuré] |

### 3.3 Ce qui change de nature

(Les sorties actuelles ne sont pas des scores : ce sont des statuts à preuve de règle. Ce qui change, c'est ce que
signifie chaque statut.)

| Aspect | T1/T2 (aujourd'hui) | Noyau |
|---|---|---|
| Fondement d'un `etabli` | une règle fixe sur une assertion admissible (nom connu, ou tête = élément du libellé) | une requête compilée depuis le libellé, **satisfaite** sur le graphe, certifiée par un vérificateur indépendant, dont la famille de constructions doit avoir été **jugée** (borne de Wilson) : la qualité de la compilation entre dans le statut |
| Polysémie | la tête du texte, sans sens (le sens n'est vérifié que si la couche REFONTE est chargée) | tous les sens ; un mot polysémique ne fonde qu'une **hypothèse de sens** : `25F23(LION)` est `conditionnel` pour « lion » dans les cinq textes où le lion est affirmé (« NE PAS EXPLOITER AUTOMATIQUEMENT »), alors que T2 l'établit |
| Hypothèses | aucune ; ambiguïté = candidats | hypothèses de première classe (`conditionnel*`), listées dans la preuve |
| Négation | `contredit` : une entité niée rend ses notations T2 « contredites » | la négation vaut **pour des référents** (D31) : `suffisante_ecartee` ne dit rien de la notation ; `contradictoire` = appuis des deux signes ; **pas de statut « notation contredite »** |
| Incomplétude | sans objet | `Complet = incomplet` : le budget épuisé ne conclut pas |
| Unité | un code par référent (`objet`) | un code par notation, avec ses substitutions et ses preuves |
| Vocabulaire | `etabli`, `candidat`, `contredit` | 12 statuts (§ 3.1) |
| Bruit | quelques candidats | `sans_suffisante` : 100 à 270 notations par texte portées par leur seule condition **nécessaire** [mesuré] |

### 3.4 Observations de comportement sur 10 textes [mesuré, `comparer.pl`, `deux.pl`]

Textes inventés ; lecture identique pour les deux chemins (même graphe). « T1T2 » = `etablis` de la commande ;
« noyau » = statut du même code dans `codage:coder` (mode indexé).

| Texte | T1T2 établit | Statut noyau du même code | Écart notable |
|---|---|---|---|
| « Saint Jérôme dans son étude, avec un lion et un crâne. » (fr) | `11H(JEROME)`, `25F23(LION)` | `etablissable`, `conditionnel` | + `11H`, `47H6` établissables seulement chez le noyau |
| « Saint Jerome in his study with a lion and a skull. » (en) | `11H(JEROME)`, `25F23(LION)`, `31A211`, `41A251` | `etablissable`, `conditionnel`, `candidat`, **absent** | `41A251` n'a pas de code côté noyau |
| « Un paysage avec une rivière, un pont et des montagnes. » | `25H`, `25H213`, `46C112` | **absent**, `etablissable`, `etablissable` | `25H` absent |
| « A still life with a skull, a candle and a book. There is no lion. » | `31A211`, `41B31`, `49M32`, `58B2` + `25F23(LION)` **contredit** | `candidat`, `etablissable`, `etablissable`, **absent** ; aucun code `25F23(LION)` | **la négation n'est restituée par aucun statut** : « there is no X » est lu comme un événement `be` avec rôle `agent` ; l'entité niée n'est plus « nue » (NOYAU § 1.1) donc la condition suffisante reste `inconnue`, non `ecartee` |
| « Saint Jerome without his lion. » / « …sans son lion. » | `11H(JEROME)` + `25F23(LION)` contredit | `etablissable` ; **aucun** code `25F23(LION)` | idem |
| « Saint Jean. » (fr) | rien (candidats `11H(JOHN)`, `11H(JOHN & PAUL)`, ambigus) | **les deux** `etablissable` | l'ambiguïté (deux saints) n'est plus signalée |
| « Saint Peter or Saint Paul. » (en) | rien (candidats : PETER, PAUL, JOHN & PAUL) | **aucun code** | la liste des candidats avec `raison: alternative` disparaît |
| « The scene may represent the Annunciation. » | rien (candidats `73A52`, `73A521`, `73A522`, `73A523`, raison `modalite(possible)`) | aucun de ces quatre codes ; seulement 3 `sans_suffisante` (`73A311`, `73A332`, `73A356`) | idem : la cause (modalité) n'est pas restituée |
| « Vue de Paris. » (fr) | rien (la correction J2 écarte la personne `95A(PARIS)`) | `95A(PARIS)` `etablissable` (+ `94C11`) | le noyau n'a pas la correction J2 « Paris est un lieu » ; `test(ville)` de `test_bout_en_bout` en serait le garde-fou |
| « David décapite Goliath. » | rien (candidat `11I62(DAVID)`, `recit_biblique`) | `11I62(DAVID)` `etablissable` | idem pour la correction `recit_biblique` |

Ce tableau décrit des écarts de sens, non des erreurs d'un côté ou de l'autre : le noyau est conçu pour ne tirer
que des conclusions sûres (il s'abstient de ce qu'il ne sait pas prouver) et pour qu'aucun établi ne soit émis sans
famille jugée.

### 3.5 Décisions de sémantique : options pour traduire le noyau en réponse de la commande (sans choisir)

| # | Question | Options |
|---|---|---|
| E1 | Que devient `etablis`, vide tant qu'aucune famille n'est justifiée ? | (a) `etablis` = les seuls `etabli` du noyau (donc vide aujourd'hui) ; les `etablissable`/`candidat`/`conditionnel` vont dans `candidats` avec le statut du noyau comme raison. (b) Remplacer les trois listes par une liste unique `codes[]` dont le champ `statut` reprend le vocabulaire du noyau, avec un bloc `certification` (rupture de schéma : version majeure du protocole). (c) Garder `etablis`/`candidats`/`contredits` et ajouter une liste `etablissables`. (d) Compter `etablissable` comme établi : c'est la seule option qui **contredit I3** (« établi ⇒ famille justifiée ») ; elle changerait le sens de « établi », donc relève de la propriétaire |
| E2 | `contredits` | (a) supprimer le champ ; (b) le remplir avec `contradictoire` (sens différent : désaccord de sources) ; (c) exposer les `refutation(Sigma, substitution, Fondements)` sous un champ à part (`ecartes`) dont la portée est la substitution ; (d) combinaisons. Le noyau n'a aucun statut « notation contredite » (D31) |
| E3 | `conditionnel`, `conditionnel_par_derivation` (« NE PAS EXPLOITER AUTOMATIQUEMENT ») | émis avec un drapeau non exploitable ; omis par défaut ; émis seulement sous une option |
| E4 | `sans_suffisante` (100–270 par texte) | omis ; liste séparée ; réservé à un mode diagnostic |
| E5 | `incomplet`, budget, délai | `complet: false` par document et par code ; document en `erreur` ; choix du budget par défaut (300 000 appuis/requête aujourd'hui) et d'un délai (le cahier demande ≤ 2 s pour une page ; § 6.4) ; un document interrompu ne doit jamais être présenté comme complet (PLAN C10) |
| E6 | Unité et réduction | un code par notation avec liste de preuves ; ou un code par (notation, référent) ; réduire ou non aux plus précises (I11 : « la réduction est une présentation, à part ») |
| E7 | Ce que devient la raison d'un non-établissement (`modalite`, `alternative`, `portee`, `ambigu`) | non restituée ; recalculée par la commande à partir du graphe (logique métier à placer côté Prolog, pas côté client) ; ou noyau étendu (hors périmètre) |
| E8 | Corrections J2 propres à T1/T2 (lieu, `recit_biblique`, titre de saint, ordres) | non reprises (relèvent de la compilation) ; ou conservées comme filtres hors noyau ; ou traitées par K/requêtes |
| E9 | Affichage de la qualification | champ explicite `qualification` dans `versions` (« noyau 0.3, non qualifié pour la production ; aucune famille justifiée ») ; absent |
| E10 | Réglages du lecteur | `OEDIPAMAAS_REFONTE`, `genre` par défaut `inconnu` (la mesure du noyau fixe `description`) : les mettre dans `versions` ou les rendre options explicites |

---

## 4. Formats existants et leur versionnage

| Format | Où | Version / schéma ? | Remarque pour un protocole versionné |
|---|---|---|---|
| Entrée JSONL de la commande | `oedipamaas.pl` en-tête, `lire_jsonl/2` | **aucun champ de version** ; champs facultatifs ignorés sans avertissement | base directe du protocole d'entrée ; à figer : `id` obligatoire (aujourd'hui son absence arrête le lot), `langue`, `genre`, `titre`, `description`/`texte`, UTF-8 |
| Sortie JSONL de la commande | § 1.3 | `versions.moteur = "1.0.0-j1"` (constante), `regles` (hachage) ; **pas de `schema`/`protocole`** | CAHIER § 9 est l'esquisse du contrat ; ajouter une version de protocole distincte de la version du moteur |
| Manifeste de lot | `S.manifeste.json` | `versions` imbriquées | `duree_s` mêle chargement et traitement |
| Erreurs | `{"erreur": chaîne}` | aucune typologie | PLAN C10 demande « erreurs structurées (code, message, document) » |
| Preuve du noyau | termes Prolog `preuve/6` (`NOYAU.md` § 5) | `Versions = [noyau(V), connaissances(V), graphe(Empreinte)]` | **pas de JSON** ; empreinte `variant_sha1` du graphe |
| Assertions | liste de termes Prolog (`ASSERTIONS.md`, « version 1 (provisoire) ») ; JSON de transport `["entite","e1","lion","p1"]` dans `outils/graphes/` (`coder_graphes.pl:fait/2`, `vers_faits.py`) | « version 1 provisoire » dans le titre du doc, aucun champ | utile si le protocole accepte des **graphes** en entrée (contourner la lecture) |
| CoNLL-U | `conllu.pl` (lecture), `udpipe.pl` (UDPipe `--tokenizer=ranges`), `stanza_textes.py` (écriture) | aucun ; dépend du modèle (UD 2.5, empreintes dans `versions`) | frontière unique et déjà indépendante du langage : 10 colonnes, `TokenRange=début:fin` en MISC (caractères), lignes `1-2` et `1.1` ignorées |
| Cas des bancs | `outils/bancs/migrer_v3.py` | `"schema": 3` sur les cas de bancs | seul schéma versionné du dépôt ; ne concerne pas la commande |
| Manifestes de base | `manifeste-iconclass.json`, `-wordnet.json`, `-ressources.json` | commit / empreintes | **aucun** pour `requetes_index.pl`, `definitions_index.pl`, `libelles_lus.pl` |

---

## 5. Les dépendances par catégorie

`pyproject.toml` [lu] : `version = "0.2.0"`, `dependencies = []`, extras `prolog = ["janus-swi>=1.5"]`,
`semantique = ["numpy>=1.26", "sentence-transformers>=3"]`, `test = ["pytest>=8"]`, script `oedipamaas =
oedipamaas.cli:main` (v0.2), `requires-python >= 3.12`, `package-data` : `regles/*.pl`, `socle/*.pl`.

| Catégorie | Ce dont elle a réellement besoin [lu, mesuré] | Ce que déclare `pyproject.toml` | Manque | En trop |
|---|---|---|---|---|
| **Exécution du noyau** (commande V1) | SWI-Prolog (README ≥ 9.1, INSTALLATION ≥ 9.2, réel 11.0.0 ; bibliothèques `json`, `optparse`, `crypto` (paquet ssl), `process`, `readutil`, `yall`, `solution_sequences`, `time`, `assoc`, `dicts`) ; binaire UDPipe et ses modèles (CC BY-NC-SA) ; base compilée : `wordnet.qlf`, `ressources.qlf`, `requetes_index.pl`, et `iconclass.qlf` seulement pour `libelle`/`uri` ; **ni Python ni Janus** (CAHIER § 11) | `dependencies = []` ; extra `prolog` (Janus) dont le commentaire (« le moteur complet demande SWI-Prolog et son pont Janus ») décrit la v0.2 | aucune métadonnée sur SWI-Prolog, UDPipe, la base ; version minimale de SWI-Prolog non vérifiée (README/INSTALLATION divergent) ; `requetes_index.pl` n'est pas dans la procédure d'installation | l'extra `prolog` et le script `oedipamaas` ne sont pas ceux de la commande V1 |
| **Lecture linguistique** | UDPipe 1.4.0 (compilé depuis les sources ; commit `a0e72fc`) + modèles UD 2.5 par défaut ; Stanza 1.10.1 (+ torch, modèles ≈ 648 Mo) en option, appelé comme **processus `python3`** par `stanza_textes.py` | rien | extra pour Stanza (et sa version : l'arbitrage du 28/11 demande de l'épingler) ; chemin par défaut des modèles codé en dur (`/home/user/donnees/stanza`) | — |
| **Compilation des connaissances** | compilateurs Python en bibliothèque standard + `xlrd` (liens morphosémantiques `.xls`) ; `git` ; SWI-Prolog avec `library(pcre)` (`definitions`, `libelles_iconclass`, `sujets`) et `concurrent_maplist` ; UDPipe (`sujets`) et **Stanza** (`lire_libelles.pl` via `stanza_conllu.py`, D18 bis) ; sources Iconclass (commit épinglé), WNprolog, WOLF | rien | `xlrd` (INSTALLATION le mentionne, pas pyproject) ; Stanza ; procédure de génération de `libelles_lus.pl`, `definitions_index.pl`, `requetes_index.pl` (`outils/definitions/`, `outils/requetes/compiler_tout.pl`) absente d'INSTALLATION | `janus-swi` : `construire_base.py` et `coder.py` sont de la chaîne 1.0, pas de la compilation de la V1 |
| **Expérimentation et mesure** | bibliothèque standard ; `stanza` (`outils/ressources/corpus.py`, `outils/definitions/stanza_conllu.py` ; `tests/test_mesure_bancs.py` le sonde) ; `xlrd` (`outils/inference/morphosemantique.py`) ; réseau (`urllib` : moisson Wikidata, RKD) ; `swipl` en sous-processus ; `semantique_reference` (interne) | rien | extras `mesure` : stanza, xlrd | — |
| **Tests** | `pytest` ; `swipl` (plunit lancé par `tests/test_plunit.py`, oracle) ; `janus-swi` (9 fichiers `test_socle_*`, `importorskip`) ; `numpy` (`test_moteur.py`) | `test = ["pytest>=8"]` | `janus-swi` et `numpy` (la CI les installe à la main : `pip install janus-swi pytest numpy -e .`) ; si `swipl` ou `janus` manque, les tests sont **sautés sans échec** | — |
| **Historique** | `numpy`, `sentence-transformers` (v0.2 : `semantique.py`, `recherche.py`, `moteur.py`) ; `janus-swi` (v0.2 et chaîne 1.0) | extras `semantique`, `prolog` ; script et version 0.2.0 | — | tout cela est historique (`HISTORIQUE.md`) ; la version du paquet (0.2.0) n'est pas celle du moteur (`1.0.0-j1`) ; le `README` décrit les commandes de la 0.2 |

Distinction demandée entre les quatre dépendances de la consigne : l'exécution du noyau ne demande ni compilateur, ni
Stanza, ni `xlrd`, ni `pcre`, ni mesure ; la lecture linguistique ne demande que UDPipe (Stanza en option) ; la
compilation demande Stanza + UDPipe + `pcre` + `xlrd` ; le moteur ne dépend d'aucun paquet Python.
Pour un client Python facultatif : transports possibles, sans choix ici — un processus `swipl` parlant JSONL (il
faudrait ajouter l'entrée et la sortie standard : le mode actuel ne lit que des fichiers), ou Janus (couple Python et
SWI-Prolog par version, et fait entrer Python dans le chemin d'exécution). Chaque appel de la commande actuelle
coûte 7 à 12 s de démarrage (§ 6.4), ce qui plaide pour un mode « processus qui reste » si un client l'appelle
souvent [inféré].

---

## 6. Risques de l'intégration

### 6.1 Tests qui supposent l'ancien raisonneur

| Test | Suppose | Si la commande passe au noyau |
|---|---|---|
| `tests/plunit/test_bout_en_bout.pl` (24 tests, passent) | sortie `etablis/candidats/contredits`, `raison`, `statut == etabli`, règles T1/T2 et corrections J2 (`ville`, `lieu`, `mot_cle_thematique`, `pas_un_ordre`, `album`, `sainte`, `sienne`, `recit`), `titre_fr_negation`/`negation_en` (`contredits` contient `25F23(LION)`), `modalite` (raison `modalite…`), `ambigu`, `determinisme` (mêmes octets), `preuve_falsifiee` (**appelle `raisonnement:coder` et `raisonnement:verifier`**) | devient le test de la commande **historique** ; le test du noyau est à écrire (aucun n'existe sur la vraie base) |
| `test_noyau.pl:56` (indépendance) | K de test, pas le vrai K | à compléter par un test sur `connaissances_en/fr` (§ 2.3) |
| `test_codage.pl`, `test_noyau*.pl`, `test_inclusion*.pl`, `test_normalisation.pl`, `test_ressources.pl`, `test_sens_occurrence.pl` | rien d'ancien (K et index synthétiques) | inchangés |
| `tests/test_*.py` | aucun n'appelle `raisonnement` ni `commande.pl` ; `test_socle_*` testent `arbre`, `notation`, `morphologie` encore partagés | inchangés |
| CI (`.github/workflows/tests.yml`) | pas de base, pas d'UDPipe : **ni la commande ni le noyau sur la vraie base ne sont testés en CI** | à décider avant d'annoncer quoi que ce soit |

### 6.2 Les sorties dont le sens changerait

Voir § 3.3, § 3.4 et § 3.5. Les cinq plus lourdes : (1) `etablis` devient vide tant qu'aucune famille n'est
justifiée ; (2) `25F23(LION)` et les autres mots polysémiques passent de « établi » à « conditionnel » ; (3) `contredits`
n'a plus de sens ni d'équivalent (la négation d'une entité n'est pas restituée, y compris « there is no lion » et
« sans son lion ») ; (4) les candidats avec cause (`modalite`, `alternative`, `ambigu`) disparaissent ou changent de
nature ; (5) la sortie passe de quelques codes par référent à 19–381 notations par texte, dont 100–270 par la seule
nécessaire.

### 6.3 Les mesures qui dépendent de l'un ou de l'autre

| Mesure | Dépend de | Fichiers |
|---|---|---|
| J1 (`docs/mesures/J1.md`, 1 000 titres en + 500 fr) | T1/T2 par la commande (avant D11 : T6 encore actif, donc non reproductible telle quelle) | `outils/mesure/etablis.py`, `banc.py` |
| J2 (`docs/mesures/J2.md`, 200 codes jugés) | T1/T2 par la commande (T6 désactivé) | `outils/mesure/echantillon_j2.py` (lit `etablis[*].type_preuve` T1/T2) |
| Banc d'essai de la refonte (`banc-refonte.md`, 30 textes) | T1/T2 par la commande, **réglage `OEDIPAMAAS_REFONTE`** | `outils/mesure/banc.py` |
| `V2.md`, C3/C6, bancs (`mesurer_moteur`), croisé, graphes, vertical | le noyau (`codage.pl`) ; par K, **indirectement** de `raisonnement:normaliser_nom` | `outils/vertical/`, `outils/bancs/`, `outils/croise/`, `outils/graphes/` |
| Tout outil qui appelle `oedipamaas:charger_base` (15) | `raisonnement:preparer` (≈ 4 s de chargement inutile pour le noyau) et la commande comme bibliothèque | voir § 2.3 |
| Méthode des profils (F3, abandonnée) | `raisonnement:sens_de_lieu`, `normaliser_nom` | `sujets.pl`, `outils/sujets/` |
| `outils/mesure/etablis.py`, `banc.py`, `echantillon_j2.py` | le **format** `etablis[*].code`, `type_preuve` ; cassés ou muets si la sortie change de schéma | idem |

### 6.4 Le coût [mesuré ; machine : 4 cœurs, SWI-Prolog 11.0.0, textes de 1 à 2 phrases]

Par document, mur en secondes (premier passage `comparer.pl` ; « noyau » = `codage:coder` mode indexé,
lecture et UDPipe exclus ; la colonne de droite est une seconde exécution séparée, `cand.pl`) :

| Texte | Assertions | UDPipe (1 texte) | T1/T2 | Noyau (run 1) | Noyau (run 2) | Requêtes essayées | Codes rendus |
|---|---|---|---|---|---|---|---|
| a1 fr | 50 | 1,53 | 0,38 | 2,88 | 2,10 | 822 | 278 |
| a2 fr | 33 | 1,44 | < 0,01 | 2,70 | 2,23 | 709 | 173 |
| a3 fr | 29 | 1,62 | < 0,01 | 5,26 | 4,67 | 866 | 381 |
| a4 fr | 32 | 1,76 | 0,21 | 0,37 | 0,33 | 278 | 19 |
| a5 fr | 32 | 1,61 | < 0,01 | 3,43 | 2,80 | 749 | 260 |
| b1 en | 44 | 1,21 | 0,20 | 2,55 | 2,33 | 561 | 184 |
| b2 en | 42 | 1,19 | < 0,01 | 3,53 | 3,32 | 640 | 241 |
| b3 en | 43 | 1,15 | 0,13 | 1,11 | 1,12 | 392 | 160 |
| b4 en | 45 | 1,06 | < 0,01 | 3,08 | 2,98 | 593 | 167 |
| b5 en | 34 | 1,18 | < 0,01 | 3,42 | 3,19 | 656 | 181 |

- T1/T2 : moyenne ≈ 0,09 s, médiane ≈ 0 ; noyau : moyenne ≈ 2,8 s, médiane ≈ 3,0 s (run 1), soit **> 30 fois**.
  L'inférence du noyau va de 4 à 30 millions par texte ; la sélection par l'index (≈ 0,03 à 1,8 s) en fait une part.
  Le mode exhaustif (toutes les requêtes) a pris ≈ 130 s sur le premier texte [inféré par différence sur un premier
  essai interrompu] : c'est un contrôle, jamais un mode de commande.
- Chargement, par processus : `charger_base` ≈ 7 s (iconclass+wordnet 1,0 ; `morphologie:indexer` 1,6 ; `preparer`
  ≈ 4,3 [mesuré sous charge]). Le noyau ajoute `ressources.qlf` 0,07 s, **`requetes_index.pl` 4,0 s** (texte de 33 Mo,
  non compilé en qlf), `codage` + `indexer` 0,4 s. Avec un `qlf` de `requetes_index`, le chargement tombe à 0,3 s
  (essai sur une copie, [mesuré]) ; un chargeur sans `preparer`, sans `morphologie` et avec ce `qlf` coûterait
  environ 1 s [inféré : somme des composants]. L'ensemble de la commande actuelle sur 10 textes : 11,8 s dans le
  processus, 13,8 s de mur.
- Les documents du dépôt donnent un ordre de grandeur **bien plus défavorable** sur de vrais textes (74 à 246
  assertions) [lu, `docs/mesures/V2.md`, § performances ; non rejoué ici] : codage médian 11,6 s cpu (5,5 sans
  normalisation) et 95ᵉ centile ≈ 142 s sur le développement, médiane ≈ 91 s sur la validation, avec des textes
  interrompus au budget de 1 000 millions d'inférences. Le CAHIER § 11 vise ≤ 100 ms pour un titre, ≤ 2 s pour une
  page (95ᵉ centile, hors chargement) : **le noyau actuel ne les atteint pas** ; T1/T2 les atteint.
- Mémoire : non mesurée.

### 6.5 Autres risques repérés

| Risque | Détail |
|---|---|
| Couplage commande/outils | quinze outils (compilation, mesure) importent le module **de la commande** pour `charger_base` ; modifier la commande modifie tous leurs chargements |
| Configuration cachée | `OEDIPAMAAS_REFONTE`, `SURETE`, `SENS_EN`… changent les sorties sans apparaître dans `versions` |
| Hachage `regles` | à redéfinir ; aujourd'hui il ne couvre pas le noyau |
| Garde-fous de la commande | `id` manquant arrête le lot ; option inconnue : exception brute ; code de sortie 0 malgré des documents en erreur ; `LANG` ; chemin Stanza codé en dur |
| `HISTORIQUE.md` | classe `raisonnement.pl` « remplacé » alors que la commande l'appelle ; classer le module comme baseline évite la contradiction |
| Honnêteté de l'intégration | la sortie du noyau doit dire qu'aucune famille n'est justifiée et que le noyau n'est pas qualifié pour la production (E9) |
| Fichier non suivi | `docs/SPECIFICATION_K.md` est apparu dans l'arbre de travail pendant l'analyse ; il n'est pas de moi et je ne l'ai pas lu |

---

## 7. Ce que je ne couvre pas

- Aucune mesure sur de vraies données de banc (interdit) ; les chiffres de § 6.4 viennent de dix phrases inventées et
  de `V2.md` cité.
- Le mode exhaustif n'a pas été chronométré proprement ; l'équivalence indexé/exhaustif n'a pas été rejouée (elle est
  testée par `test_codage` sur des données synthétiques et citée par `V2.md` sur 9 textes).
- Les options Stanza et `OEDIPAMAAS_REFONTE=1` n'ont pas été exécutées.
- Le choix des statuts (§ 3.5), du nom des commandes, du nom des modules neutres, du transport du client Python et du
  versionnage du protocole n'est pas fait : ce sont des décisions pour l'orchestrateur ou la propriétaire.
