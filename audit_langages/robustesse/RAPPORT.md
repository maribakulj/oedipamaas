# Robustesse du pilote de construction de K (Python et Prolog)

Rôle : test-engineer (robustesse K). Date : 2026-11-28. Rien n'a été corrigé ; le pilote original n'a pas été modifié
(vérifié : aucun fichier de `experience/` plus récent que le début des essais). Travail sur une copie dans le brouillon ;
les scripts ci-dessous visent par défaut l'original en lecture seule (`PILOTE=` pour viser une copie).

- Spécification de référence : `experience/spec/SPEC.md` (v2), citée « spec ». Le pilote : `py/construire_k.py`, `pl/construire_k.pl`.
- Reproductions : `p1_inv7_versions.sh` … `p9_m01.sh`, bibliothèque `lib.sh`, outil `modif.py` (fabrique une variante de `k.tsv`),
  rejeu complet `rejouer_robustesse.sh SORTIE_DIR`. Sorties archivées : `sorties/pN_*.txt` (une section par cas, avec code de sortie,
  stdout et dernières lignes de stderr de chaque langage).
- Entrées : un mini-échantillon synthétique (3 lignes WOLF, 1 SYNSET WoNeF, pivot de 4 identifiants) construit par `lib.sh`, et l'échantillon s400
  du pilote (points 3, 5, 9). Aucune ressource n'a été relue au-delà du pilote ; les décomptes de séparateurs réels (virgule : 0 ; `|` : 67 ;
  `:` : 51 ; `;` : 33 ; U+009C : 16) viennent de `echantillon_complet/` du pilote.
- Codes de sortie observés (à garder en tête) : Python 0 = ok, **1 = violations OU exception** (indistinguables) ; Prolog 0 = ok, 1 = violations OU
  « main: false » (échec silencieux de la commande, message `construire_k:main: false` sans cause), 2 = exception.
- Classement : `défaut d'implémentation` (D), `lacune de la spécification` (L), `conforme` (C), `à décider` (A). Les règles proposées sont des
  propositions, pas des décisions.

## Synthèse

| Point | Classement | Gravité |
|---|---|---|
| 1 INV7 versions | L (+ D si la version fait partie de « sa source ») | forte : la version ne sert à rien dans INV7 ; une entrée d'une version sans alignement passe |
| 2 INV8 exhaustivité | L | forte : un vote supprimé, ou amputé d'une entrée/d'une famille, passe INV8 et se compile |
| 3 Empreintes | L (contradiction interne) + D | forte : l'empreinte est recopiée du manifeste, jamais calculée |
| 4 Séparateurs | D (virgule, tab/retour ligne côté WoNeF, U+0085/U+2028/CR, lemme vide) ; L ; A (identité) | moyenne à forte |
| 5 Provenance | L | moyenne : ligne/nœud, identifiant d'origine, version et entrées du vote absents des faits |
| 6 Arité | D (Prolog) ; C côté Python (mais code 1 ambigu) | forte : lignes ignorées en silence, rc 0 |
| 7 Données mal formées | D (Prolog : XML tronqué, UTF-8 invalide, locale) ; L (ensembles vides) | forte |
| 8 Déduplication | D (divergence Python/Prolog) ; L | forte : Python fusionne sans trace, Prolog garde deux faits |
| 9 M01 | L | attendu à clarifier, pas à modifier |

## 1. INV7 : la correspondance des versions

Code : Python `aln = {(a.de_ressource, a.vers_id)}` puis `(s.ressource, e.synset) in aln` ; Prolog `source(S,R,...), alignement(_,R,_,_,_,_,Sid,...)`.
Les deux comparent le **nom de ressource** (égalité exacte, la casse compte : cas 1d) et le synset ; la **version** de la source et `de_version` de
l'alignement ne sont **jamais comparées**. INV3 compare la version du pivot à la chaîne littérale `"3.0"` (égalité exacte, pas de préfixe).

| Cas (script `p1_inv7_versions.sh`) | Entrée | Attendu d'après la spec | Python | Prolog |
|---|---|---|---|---|
| 1a | A(WOLF).de_version « OMW 1.5 (fra) » ; S.version « OMW 1.4 (fra) » (1 caractère) | spec muette sur « de sa source » ; INV2 + M12 supposent des alignements propres à chaque version | rc 0, aucune violation | idem |
| 1b | A(WOLF).de_version « OMW 2.4 (fra) » (majeure seule) | idem | rc 0, aucune violation | idem |
| 1c | S(WOLF).version « OMW 2.4 (fra) », alignements inchangés | idem | rc 0, aucune violation | idem |
| 1d | A(WOLF).de_ressource « wolf » (casse) | INV7 | 3 × INV7 (égalité exacte) | idem |
| 1e | A.vers_version : « 3.01 », « 3.1 », « 4.0 », « 3.0 » + U+00A0, « 3.0 » + espace, « 3 », « 3.00 » | INV3 (« vise `WordNet` `3.0` ») | INV3 à chaque fois (égalité exacte) | idem |
| 1f | S(src:wn30).version « 3.1 », alignements « 3.0 » | spec muette (aucun lien S(pivot) / A) | rc 0 | idem |
| 1g | entrée de `src:wonef-p` (autre version de WoNeF) **sans** alignement de cette version ; seul l'alignement de `src:wonef-f` existe pour le synset | INV7 attendu si l'alignement est propre à la source | rc 0, aucune violation | idem |

Classement : **L** (la formule « de sa source » n'est pas formalisée : source = (ressource) ? (ressource, version) ? identifiant S ?). Les deux
implémentations choisissent la lecture la plus faible (nom seul) ; si l'on retient la lecture par version, c'est un **D** commun aux deux. INV3 : **C**.
Règle proposée (à décider) : « l'alignement A d'une entrée E de source S existe si `A.de_ressource = S.ressource` et `A.de_version = S.version`
(égalité de chaînes, sans normalisation) et `A.vers_id = E.synset` » ; ajouter une règle sur `S(pivot).version = A.vers_version` (cas 1f) ou dire qu'elle n'existe pas.

## 2. INV8 : l'exhaustivité d'un vote

Code : INV8 vérifie, pour chaque vote **existant**, que les entrées citées existent, portent le couple (clé de vote, synset) et que `rang`/`familles`
sont ceux calculés sur ces seules entrées. Rien n'impose (a) qu'un vote existe pour chaque couple proposé, (b) qu'il cite toutes les entrées du couple.
La construction est exhaustive par construction ; c'est le **contrôle** qui ne l'est pas.

| Cas (`p2_inv8_exhaustivite.sh`) | Entrée | Attendu (spec, définition de V : « pour chaque couple proposé par au moins une famille : les familles qui le proposent… ») | Python | Prolog |
|---|---|---|---|---|
| 2a | vote « chose » (WOLF+WoNeF) amputé de l'entrée WoNeF, déclaré rang 1, famille WOLF ; l'entrée WoNeF existe toujours | violation | rc 0, aucune violation ; la compilation réussit et publie `k_vote("chose",…,1,["WOLF"])` | idem |
| 2b | le vote du couple (être, 00001740-n) supprimé, son entrée WoNeF conservée | violation | rc 0 ; compilation réussie, vote absent des faits | idem |
| 2c | aucun vote du tout, 5 entrées | violation | rc 0 | idem |
| 2d | S(WOLF).famille changée, votes inchangés | INV8 | 3 × INV8 | idem |
| 2e | entrée citée deux fois dans un vote | non spécifié | rc 0 | idem |
| 2f | id du vote ne correspondant plus à son couple | non spécifié | rc 0 | idem |
| 2g | vote sans entrée, rang 0, familles vides | non spécifié (M17 ne couvre que rang 1) | INV8 | idem |

Une **famille entière manquante** n'est pas détectée non plus (cas 7a/7h : `wolf.tab` vide, la source WOLF est déclarée, aucune entrée WOLF, rc 0).
Classement : **L** (INV8 tel qu'écrit ne dit pas l'exhaustivité ; les deux implémentations suivent le texte). Les deux langages **concordent**.
Règle proposée : INV8 bis « pour tout couple (clé, synset) porté par au moins une entrée, il existe **exactement un** vote ; ce vote cite **toutes** ces
entrées (sans doublon) » ; INV10 « toute source déclarée a au moins une entrée, ou est marquée explicitement vide » (à décider, voir point 7).
L'identifiant du vote devrait être dérivé du couple (cas 2f).

## 3. Les empreintes

Constat : `construire` recopie `man["wolf_sha256"]`, `man["wonef_sha256"]`, `man["wordnet_sha256_…"]` du `MANIFESTE.json` dans les lignes S. **Aucun sha256 n'est
calculé** par `construire`, `controler` ni `compiler` (le manifeste contient aussi `sorties_sha256` des fichiers lus ; il n'est pas lu).
`extraire_echantillon.py` calcule bien l'empreinte des fichiers d'**origine** (au moment de l'extraction), mais ce ne sont pas les fichiers que `construire` lit.

| Cas (`p3_empreintes.sh`, échantillon s400) | Entrée | Attendu | Python | Prolog |
|---|---|---|---|---|
| 3.0 | s400 intact | `sorties_sha256` = sha256 réel (vérifié : identiques) | — | — |
| 3a | un octet de `wolf.tab` modifié (« tempérant » → « tempéranw ») après le manifeste | refus ou alerte d'empreinte | rc 0 ; K produit avec la même empreinte S ; entrée altérée dans E et V | identique à l'octet (K identiques) |
| 3b | un octet de `wonef.xml` modifié | idem | rc 0, empreinte S inchangée | idem |
| 3c | `S.sha256 = "x"` dans un K | INV1 exige « non vide » seulement | rc 0 | idem |
| 3d | `S.sha256 = ""` | INV1 | INV1 sur les 524 entrées WOLF | idem |
| 3e | pivot `wn30_ids.txt` vidé ou réduit à 1 ligne | alerte d'intégrité du pivot | seulement des INV3 (le pivot n'a aucune empreinte dans K) | idem |
| 3f | nature de l'empreinte | spec S : « l'empreinte du fichier lu » ; spec Entrées : « empreintes des fichiers d'**origine** » | S(WOLF) = `0e6a47…` (OMW d'origine) ; `wolf.tab` lu = `cfd2b4…`, absent de K | idem |

Classement : **L** (la spec se contredit : « fichier lu » ou « fichier d'origine » ?) et **D** (aucune vérification, quelle que soit la lecture).
Règle proposée : (i) S porte **deux** empreintes : celle de l'origine et celle du fichier lu ; (ii) `construire` recalcule le sha256 de chaque fichier lu
(wolf.tab, wonef.xml, wn30_ids.txt) et le compare à `sorties_sha256` avant toute lecture, échec explicite sinon ; (iii) INV1 impose une forme (64 hexadécimaux) ;
(iv) `controler`/`compiler` recalculent l'empreinte du pivot lu et la comparent à celle de K.

## 4. Identifiants et séparateurs textuels

Format : champs séparés par TAB ; lignes par `\n` ; listes `familles` et `entrees` par `,` ; identifiants construits `lex:<source>:<synset>:<lemme>` avec le
lemme brut. La spec ne prévoit **aucun échappement** et ne dit ni quels terminateurs de ligne ni quels caractères sont admis dans un lemme.

| Cas (`p4_separateurs.sh`) | Entrée | Attendu | Python | Prolog | Classement |
|---|---|---|---|---|---|
| 4a | TAB dans un lemme WOLF | échec explicite | `ValueError` (rc 1), aucun K | `main: false` (rc 1), aucun K | C (échec) ; message pauvre |
| 4b | `\|` et `;` (cas réels) | accepté | K identiques, contrôle et faits identiques | idem | C |
| 4c | `:` (cas réel) ; « pomme␣de terre » avec et sans U+00A0 | accepté ; deux lemmes distincts (la spec ne normalise que NFC et casefold) | K identiques, 0 violation ; 2 entrées, 2 votes | idem | C ; A si NFKC voulu |
| 4d | virgule dans un lemme (« Dupont, Jean ») ; 0 cas dans WOLF/WoNeF complets | accepté et compilable | construire rc 0 ; **contrôle : INV8 faux positif** (l'id d'entrée est coupé à la virgule dans `entrees`) ; compilation refusée | idem (rc 2) | **D + L** |
| 4e | « Chose » / « chose », même synset | deux entrées (ids distincts), un vote (clé pliée), rang 1 | K identiques, 0 violation | idem | C ; voir A ci-dessous |
| 4f | « été » NFC / « e+U+0301 te+U+0301 » NFD | idem | idem (2 entrées, 1 vote) | idem | C ; voir A |
| 4g | U+0085 dans un lemme WOLF | accepté (ou rejeté explicitement) | **construire plante** (`splitlines()` coupe la ligne : `ValueError`) | construire rc 0 ; K contenant le caractère ; **le contrôle Python de ce K plante** (`TypeError`) | **D** (divergence) |
| 4h | U+2028 dans un lemme | idem | construire plante | construire rc 0 | **D** |
| 4i | `wolf.tab` en CRLF | accepté, ou rejeté | rc 0, `\r` retiré | rc 0, le lemme garde `\r` : **K différent** (13 lignes contre 12), et le contrôle Python de ce K plante | **D** |
| 4j | `"` et `\` | accepté | faits identiques | idem | C |
| 4k | ordre de tri (casse, accents, plan astral, pleine chasse) | K identique | K identiques | idem | C |
| 4l | WoNeF : TAB dans un LITERAL | échec explicite à la construction | construire **rc 0** et écrit un K à 14 champs ; le contrôle/compilation plante (`TypeError`) | construire rc 0 ; le contrôle Prolog **rc 0 sans violation** (ligne ignorée, point 6) | **D** |
| 4l2 | WoNeF : retour ligne dans un LITERAL | idem | construire rc 0 ; K à ligne cassée ; contrôle plante | construire rc 0 ; contrôle `main: false` | **D** |
| 4m | WoNeF : virgule | comme 4d | INV8 faux positif | idem | D + L |
| 4n | WoNeF : `<LITERAL lnote="x"></LITERAL>` (vide) | non spécifié (seul `_EMPTY_` ne crée pas d'entrée) | **plante** (`TypeError`, texte `None`) | **rc 0** ; entrée au lemme vide `lex:src:wonef-f:00001740-n:` et vote de lemme vide | **D** (divergence) + L |
| 4n2 | lemme d'espaces seuls | non spécifié | rc 0, entrée créée | idem | L |

**Identité de deux entrées (à décider, escalade)** : aujourd'hui l'identité est la chaîne exacte `lex:<source>:<synset>:<lemme brut>` ; « Chose »/« chose »,
NFC/NFD, NBSP/espace donnent des entrées distinctes que le vote fusionne (clé = NFC + pliage de casse + NFC). La spec ne dit pas si c'est voulu.
Options à trancher par la propriétaire/l'orchestrateur : (a) identité brute (état actuel, INV6 n'attrape que le doublon exact) ; (b) identité sur la clé pliée
(les variantes de casse/normalisation d'une même source sont un doublon à signaler) ; (c) identité sur la clé pliée **plus** NFKC (NBSP, pleine chasse).
Règles proposées indépendamment du choix : le format canonique interdit TAB, `\n`, `\r` et U+0085/U+2028/U+2029/U+000B/U+000C/U+001C-1E dans tout champ, et
**refuse** à la construction (échec explicite) un lemme qui en contient ; la liste `entrees`/`familles` utilise un séparateur interdit dans les champs (ou un
échappement) ; `controler` lit les lignes par le seul `\n` (`split("\n")`, pas `splitlines()`) ; un lemme vide ou d'espaces seuls est refusé ; la
construction vérifie que son K se relit à l'identique (aller-retour) avant de l'écrire.

## 5. La provenance

`p5_provenance.sh`, sur s400. Dans `k.tsv`, E porte source, `localisateur` (« ligne N » ou `eng-30-…`), `detail` (méthode/sélecteur) et licence ; A porte
l'identifiant d'origine (`de_id`) et les versions des deux bouts. Dans les **faits compilés** :

| Information | k.tsv | Faits (`k_source/6`, `k_sens/5`, `k_vote/4`) Python = Prolog |
|---|---|---|
| ressource, version, empreinte, famille | S | `k_source` (3 faits) |
| lien entrée → source | E.source | **seulement par la chaîne** EntreeId (`lex:src:wolf:…`) à ré-analyser (cas 5c) ; pas d'argument source |
| identifiant d'origine (`eng-30-…`) | A.de_id, E.localisateur | **absent** (0 occurrence d'`eng-30`) |
| ligne ou nœud lu (« ligne 1 ») | E.localisateur | **absent** (0 occurrence de `"ligne N"`) |
| sélecteur WoNeF / méthode | E.detail | **absent** |
| entrées qui soutiennent un vote | V.entrees | **absent** de `k_vote/4` (seulement les familles) |
| alignements | A | **non compilés** |

Limite supplémentaire (5d) : « ligne N » est le numéro de ligne du `wolf.tab` **extrait** (regroupé par synset par `extraire_echantillon.py`), pas celui du fichier
d'origine dont l'empreinte est dans S ; l'empreinte du fichier extrait n'est pas dans K. La chaîne de provenance est donc interrompue entre la ligne citée et l'empreinte.
Classement : **C** par rapport à la lettre de la spec (`k_sens/5` = « `K:sens/3` avec la provenance (entrée) et le statut en plus »), **L** par rapport au besoin :
« provenance » est réduite à un identifiant d'entrée. Règle proposée : définir la provenance minimale d'un fait compilé (ressource, version, identifiant d'origine,
localisateur dans le fichier **d'origine**, empreinte du fichier lu) ; soit l'ajouter aux faits, soit compiler `k_entree/…` (EntreeId → source, localisateur, détail) et
`k_vote_entrees/…`, et ne plus faire dépendre la jointure de l'analyse d'une chaîne.

## 6. L'arité des lignes lues par `lire_k`

Le commentaire de `lire_k` (Prolog) affirme « un nombre de champs faux : erreur (aucun repli silencieux) ». C'est faux : `Fait =.. [Nom|Champs], assertz(Fait)` crée un
prédicat d'une autre arité (`vote/6`, `entree/10`, …) que personne n'interroge. Python : `TYPES[t](*champs)` lève `TypeError`.

| Cas (`p6_arite.sh`) | Entrée | Attendu | Python | Prolog |
|---|---|---|---|---|
| 6a | ligne V à 6 champs | rejet explicite | `TypeError`, rc 1 (même code que « violations ») | **rc 0, aucune sortie** ; compilation rc 0 : le vote disparaît |
| 6b | ligne V à 8 champs | rejet explicite | `TypeError`, rc 1 | **rc 0, aucune sortie** |
| 6c | ligne E à 10 champs, vote conservé | rejet de la ligne E | `TypeError` | INV8 « entrée inexistante » (cause réelle masquée) |
| 6d | idem et le vote retiré aussi | rejet | `TypeError` | **rc 0, aucune sortie, compilation rc 0** : l'entrée et son vote disparaissent sans trace |
| 6e | ligne S à 5 champs | rejet | `TypeError` | 9 violations (INV1, INV7, INV8) : la cause réelle (ligne mal formée) n'est pas dite |
| 6f | code de type « X » | rejet explicite | `KeyError`, rc 1 | `main: false`, rc 1, aucun message de cause |
| 6g | ligne réduite à « E » | rejet | `TypeError` | **rc 0** |
| 6h | ligne A à 9 champs | rejet | `TypeError` | INV7 sur les entrées du synset |

Classement : Prolog **D** (ignorance silencieuse, contredisant son propre commentaire) ; Python **C** pour l'arité, mais **D** léger : l'exception et « violations »
partagent le code 1, et le message ne cite ni la ligne ni le fichier. Règle proposée : `lire_k` valide, pour chaque ligne, un code de type connu et exactement
N champs ; échec avec le numéro de ligne ; codes de sortie distincts pour « violations » (1), « entrée illisible » (2) et « erreur interne » (3), dans les deux langages.

## 7. Données mal formées et ensembles vides

`p7_mal_formees.sh`. Règle du projet : échec explicite, jamais rc 0 avec sortie vide ou partielle.

| Cas | Entrée | Attendu | Python | Prolog | Classement |
|---|---|---|---|---|---|
| 7a | `wolf.tab` vide (0 octet) | échec explicite (source déclarée sans entrée) | **rc 0** ; K sans aucune entrée WOLF, source WOLF déclarée | idem (K identique) | **L** |
| 7b | `wonef.xml` vide | échec | `ParseError`, rc 1 | `sgml_parse: Cannot represent…`, rc 2 | C |
| 7c | `wonef.xml` tronqué après le 1er `<LITERAL>` (1 entrée sur 2 perdue) | échec | `ParseError`, rc 1, aucun K | **rc 0**, K partiel (1 entrée WoNeF sur 2) ; seulement 2 avertissements sur stderr (« Inserted omitted end-tag ») | **D** (Prolog) |
| 7d | `wonef.xml` sans `</WN>` final | échec | `ParseError` | rc 0, K produit, avertissement | **D** (Prolog) |
| 7e | ligne `wolf.tab` à 2 colonnes | échec | `ValueError` | `main: false`, rc 1, sans cause | C ; message pauvre |
| 7f | relation autre que `fra:lemma` | échec | `AssertionError` (un `assert` : disparaîtrait avec `-O`) | `main: false` | C ; D léger (assert) |
| 7g | `wolf.tab` en UTF-8 invalide | échec | `UnicodeDecodeError`, rc 1 | **rc 0**, avertissement « Illegal UTF-8 », K produit | **D** (Prolog) |
| 7h | `wonef.xml` = `<WN></WN>`, `wolf.tab` vide : aucune entrée du tout | échec | **rc 0** : K de 3 lignes S ; contrôle rc 0 ; compilation rc 0 (faits : en-tête seul) | idem | **L** |
| 7i | `SYNSET` sans `<ID>` | échec | `AttributeError` | `main: false` | C ; messages pauvres |
| 7j | `<ID>eng-30-xx</ID>` | échec | `ValueError` | `main: false` | C |
| 7k | balise `<LITERAL>` non fermée, fichier terminé par `</WN>` | échec | `ParseError: mismatched tag` | **rc 0**, K partiel (1 entrée) | **D** (Prolog) |
| 7l, 7m, 7o | `MANIFESTE.json` absent / sans clé / `wolf.tab` absent | échec | exception, rc 1 | exception, rc 2 | C |
| 7n | `wolf_sha256 = ""` | échec ou INV1 | rc 0 à la construction, INV1 au contrôle | idem | C (rattrapé par INV1) |
| 7p | `k.tsv` vide (0 octet) | échec | **rc 0** ; compilation rc 0, fichier de faits d'en-tête seul | idem | **L** |
| 7q, 7s | `k.tsv` ou pivot inexistant | échec | exception, rc 1 | exception, rc 2 | C |
| 7r | pivot vide | explicite | INV3 sur chaque alignement | idem | C |
| 7t | Prolog sous `LANG=C` | même K | (Python : K identique) | **rc 0**, avertissements stderr, **K différent** (« entité » devient mojibake) : les lectures (`read_file_to_string`, `load_xml`) n'ont pas d'option `encoding` | **D** (Prolog) |

Le cas relevé par l'audit (§ 6.5, obs. 2) se généralise : en Prolog, plusieurs échecs de forme restent des avertissements ou des échecs muets. Règle proposée : chaque fichier de ressource est lu avec un encodage explicite et une erreur sur séquence invalide ; les avertissements de l'analyseur SGML sont traités comme des erreurs (par exemple en interceptant `message_hook`) ; un contrôle post-lecture « nombre
d'éléments attendus > 0 » par source ; un `K` sans aucune entrée, ou une source sans entrée, est refusé (règle L à écrire : « toute source déclarée dans S a au moins une
entrée, ou K déclare explicitement `vide(source)` »).

## 8. La déduplication silencieuse

Code : Python range les entrées et alignements dans des `dict` indexés par id (`entrees[e.id] = e` : **la dernière écrase** sans trace) ; Prolog `assertz` les
entrées (les deux faits subsistent) et garde le **premier** alignement (`aligner` : `-> true`). Le contrôle INV6 ne peut donc voir le doublon que côté Prolog.

| Cas (`p8_dedoublonnage.sh`) | Entrée | Attendu | Python | Prolog | Classement |
|---|---|---|---|---|---|
| 8a | deux lignes WOLF identiques | doublon signalé ou refusé (INV6 : « les identifiants sont uniques ») | **1 entrée** (localisateur « ligne 2 »), rc 0, aucune trace | **2 entrées** ; K ≠ ; INV6 au contrôle | **D** (divergence) + L |
| 8b | même (synset, lemme) en lignes 1 et 3 | idem | 1 entrée, la ligne 3 ; la ligne 1 est perdue | 2 entrées, INV6 | **D** + L |
| 8c | même lemme deux fois dans un SYNSET, sélecteurs `uniq(1)` et `simsyn(2)` | idem | 1 entrée, sélecteur `simsyn` ; `uniq` perdu | 2 entrées, INV6 | **D** + L |
| 8d | même `<ID>` dans deux SYNSET, littéraux différents | fusion ou refus | entrées des deux SYNSET fusionnées, sans trace | idem (K identiques) | L |
| 8e | `eng-30-X-b` et `eng-30-X-r` → même synset `X-r` | un alignement par (ressource, synset) | `de_id` = celui du **dernier** | `de_id` = celui du **premier** : K différents | **D** + L |
| 8f | « Chose » et « chose » | témoin | 2 entrées, 1 vote | idem | C (voir point 4) |

Classement : **D** (les deux implémentations divergent : l'accord à l'octet de l'audit tient parce que les données réelles ne contiennent pas ces doublons ; la fusion
silencieuse de Python n'est pas détectable par INV6) et **L** (la spec exige l'unicité des identifiants, mais pas le sort d'une entrée source répétée).
Règle proposée (à décider : fusion, refus ou conservation) : par défaut **refus** à la construction avec liste des doublons ; si la fusion est voulue, la sortie garde
une trace (compteur d'occurrences, tous les localisateurs) ; dans tous les cas Python et Prolog appliquent la même règle (un jeu de cas 8a-8e à rejouer en test de non-régression).

## 9. Le mutant M01 (« source inexistante »)

`p9_m01.sh`. M01 = M00 avec, pour l'entrée `lex:src:wolf:00009046-a:tempérant`, `source = src:fantome`. Attendu écrit à la main : INV1 et INV7 sur cette entrée.
Sortie obtenue, identique en Python et en Prolog : INV1 et INV7 (conformes) **plus** `INV8_VOTE vote:00009046-a:tempérant`. L'attendu n'est pas modifié.

Ce qui se passe exactement : le vote `vote:00009046-a:tempérant` cite une seule entrée (la mutée) et déclare `rang=1`, `familles=WOLF`. INV8 recalcule les familles à
partir de **la source des entrées citées** : Python `{src[ent[i].source].famille for i in ids if ent[i].source in src}` (le filtre écarte l'entrée), Prolog
`findall(F, (member(I,Ids), entree(I,…,S,…), source(S,…,F)), Fs)` (le sous-but `source/6` échoue). Résultat : ensemble de familles vide, `rang` calculé 0 ≠ 1
déclaré, et `familles` « » ≠ « WOLF » : violation. Les deux implémentations suivent donc la lettre de INV8 (« rang = nombre de familles distinctes des sources des
entrées ; familles = familles de ces entrées ») : une entrée sans source n'a pas de famille.

Ce que montre la variante (cas 9b, 9c) : la cascade dépend **des données**, pas d'une règle. Si l'entrée orpheline est l'une de plusieurs entrées d'une même famille dans un vote (9b : « Chose »
orpheline, « chose » WOLF dans le même vote), INV8 ne se déclenche pas ; si elle est la seule représentante de sa famille (9a, 9c) il se déclenche. L'attendu de M01
est donc cohérent avec « défaut unique » uniquement dans une lecture où INV8 ne voit pas les entrées orphelines. L'auteur accepte déjà une cascade INV1 → INV7 (M01 et
la cascade INV3 → INV7 de M05) mais pas INV1 → INV8 : l'attendu applique deux principes différents.

Classement : **L**. Clarification qui fixerait l'attendu (à choisir, je ne tranche pas) :
- **Option A (cascade déclarée, déterministe)** : « Toute entrée dont la source n'existe pas a une famille indéterminée ; tout vote qui la cite viole INV8, quelles que soient
  les autres entrées. » Attendu M01 : INV1, INV7, INV8 ; les implémentations devraient alors aussi signaler 9b (aujourd'hui non).
- **Option B (violations dérivées supprimées)** : « Un invariant n'est évalué sur un objet que si les objets dont il dépend satisfont leurs propres invariants » (INV7 et INV8 ne
  sont évalués que sur les entrées dont INV1 tient). Attendu M01 : INV1 seul ; il faudrait aussi réviser M05 (INV3 seul) ; les implémentations changent.
- **Option C (INV8 porte sur les entrées résolubles)** : « Les entrées dont la source n'existe pas sont ignorées par INV8 ; elles sont signalées par INV1 seulement » : attendu M01 =
  INV1 + INV7 (inchangé), mais il faut dire quoi comparer à `rang` quand aucune entrée citée n'est résoluble (9a : `rang` 1 contre 0 entrées résolubles).
La spec devrait en outre fixer, pour toute la liste des attendus, laquelle de A, B, C est la règle (M02, M05, M10 sont concernés).

Autres constats du cas 9d : `S.famille` vide n'est pas rattrapé par INV1 (qui ne contrôle que ressource, version, empreinte) ; seul INV8 le voit, sur les votes.

## Résumé exécutable

`./rejouer_robustesse.sh /chemin/vers/dossier_neuf` rejoue les 9 scripts (environ 20 s). Aucune dépendance ajoutée ; Python avec `-I`, SWI-Prolog 11.0.0.
Les tests de non-régression à écrire une fois les règles décidées : les cas 1a/1g, 2a/2b, 3a, 4d/4g/4i/4l/4n, 6a/6d, 7a/7c/7g/7h/7t, 8a/8e (ils échouent aujourd'hui contre l'attendu « échec explicite »).
