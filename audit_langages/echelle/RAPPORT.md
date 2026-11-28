# Mesure d'échelle : SWI-Prolog 11 sur DBnary et l'AAT complets (chargement intégral et flux)

Rôle : `prolog-engineer` (mesure ; aucun composant du dépôt n'est modifié). Date : 28/11/2026.
Machine : 4 cœurs, 15 Go de RAM, sans swap. `swipl --version` : **SWI-Prolog version 11.0.0 for x86_64-linux**.
Garde-fous de toutes les mesures : `ulimit -v 12000000` et un délai (`mesure.sh`).
Chaque mesure est **un seul passage** (pas de répétition : la dispersion n'est pas connue ; le chargement fr de DBnary a
été fait deux fois, dans `dbnary_charge_fr` et dans les 4 premiers fichiers de `dbnary_charge_6fichiers` :
322 s et ≈ 313 s de chargement).

## Synthèse (10 lignes)

1. **DBnary fr complet** (4 fichiers, 1,30 Go de Turtle décompressé pour l'ontolex, 21 782 722 triplets) : chargement
   dans `rdf_db` en **322 s réel / 318 s CPU, pic 5,17 Go** (5,66 Go après l'extraction). L'extrapolation de l'audit
   (≈ 230 s, ≈ 5 Go) est juste pour la mémoire, **sous-estimée de 38 % pour le CPU**.
2. **Flux DBnary fr** : 21 782 722 triplets lus ; analyse seule 49,6 s / 226 Mo ; avec extraction ciblée **150 s / 315 Mo**,
   7 061 252 enregistrements retenus. Le flux est 2,1 fois plus rapide que le seul chargement (2,9 fois en comptant l'extraction par requêtes, 112 s) et 16 fois plus sobre en mémoire.
3. **AAT complet** (19 fichiers, 2,8 Go, 20 428 008 triplets lus, 19 823 751 stockés) : chargement **281 s / pic 4,06 Go**,
   il tient. Les 3 fichiers utiles (5,3 M triplets) se chargent en 61 s / 1,08 Go ; le flux d'extraction les lit en 31 s / 530 Mo.
4. **Exactitude** : flux, requêtes sur le magasin chargé et script Python indépendant donnent des enregistrements
   **identiques à l'octet** (DBnary : 7 061 252 ; AAT : 525 901), et le même nombre de triplets lus (Python : 21 782 722 et 20 428 008).
5. **Limite atteinte** : charger les 6 fichiers DBnary (avec l'anglais, 54,4 M triplets au total) **plante** SWI
   (« fatal signal 11 », assertion `Sunlock`) vers 11 Go en chargeant `en_dbnary_ontolex` ; ce n'est pas une erreur Prolog rattrapable.
6. **Erreurs** : 0 erreur de syntaxe et 0 octet UTF-8 invalide dans les données réelles (SWI et Python concordent).
   Les lecteurs SWI signalent bien les fautes fabriquées, mais l'octet invalide n'est qu'un avertissement et le triplet est quand même livré (§ 5).
7. **Données** : aucun lien vers un synset dans les dumps DBnary ; la « version » n'est dans aucun triplet de l'AAT (§ 4).
8. Le coût du flux est dominé par la production des enregistrements (+100 s sur 50 s d'analyse), pas par l'analyse ; non optimisé.

## 1. Fichiers lus et empreintes

Empreintes complètes : `resultats/empreintes_bz2_zip.txt` (identiques à celles des `MANIFESTE.json`, vérifié),
`resultats/empreintes_decompresse_dbnary.txt` (sha256 du flux décompressé que le lecteur consomme),
`resultats/empreintes_membres_aat_cibles.txt`, `resultats/aat_membres_zip.txt` (les 19 membres, dates internes 17/10/2026,
sauf `AATOut_WikidataAlignment.nt` : 14/11/2024).

| Fichier lu | octets | sha256 |
|---|---|---|
| `dbnary/fr_dbnary_ontolex.ttl.bz2` (1 304 299 502 o décompressé) | 117 521 463 | `405ede1470335cc53c623604e98a015c80b6e06b6a5fb5c7429d1368cbe31278` |
| `dbnary/fr_dbnary_lime.ttl.bz2` | 2 738 645 | `d8a7a058ca65c42f9d864e3274243f64a3e5ed5259c7a7163558993b0bb9af8b` |
| `dbnary/fr_dbnary_enhancement.ttl.bz2` | 1 803 393 | `d0918cfb7e55e44e57cdf292708dad74a5c65c98011cbe1e603bd86b91892df2` |
| `dbnary/fr_dbnary_statistics.ttl.bz2` | 1 435 | `8e0c79ac1477513905ef7b64daef09529a50dec18705a3e4f51e42e6cdf4ce55` |
| `dbnary/en_dbnary_enhancement.ttl.bz2` | 11 795 192 | `aeeb66f4b0cf1d188b3b0935d9edbfd49f3017aa5678ad020b2446be6df40c0a` |
| `dbnary/en_dbnary_ontolex.ttl.bz2` | 220 978 609 | `33aec6c4d133f9a57ad2de4d8c21c9139bfa9df744d67bb4687a0323b53f4244` |
| `aat/explicit.zip` (2 795 643 120 o décompressé) | 139 113 763 | `8330c9f3015d068a9d3fafc504d3711e76b952824dbedbeb8119955f46a764e5` |

Les `.bz2` et le `.zip` sont lus **en flux**
(`bzcat`, `unzip -p` en sous-processus ; rien n'est décompressé sur disque pour les mesures). Le sha256 est calculé avant la lecture, sur
l'archive (identique au manifeste) et sur le flux décompressé.

## 2. DBnary (fr : ontolex + lime + enhancement + statistics)

Version de l'export : `dbnary:wiktionaryDumpVersion "20261101"` (dump Wiktionnaire fr), `dcterms:created "2026-11-11T05:58:54.348Z"`,
`dcterms:modified "2026-11-30Z"` (**postérieure** à la création, au téléchargement du 28/11 et aux fichiers du 11/11 : anomalie de la donnée, non corrigée).

| | Chargement intégral (`rdf_load`) | Flux, analyse seule | Flux + extraction ciblée |
|---|---|---|---|
| Commande | `dbnary_charge.pl -- --sortie=…` | `dbnary_flux.pl -- --mode=parse` | `dbnary_flux.pl -- --mode=extraire` |
| Temps réel | 322,1 s (chargement) ; 458,9 s processus entier (+ requêtes + extraction) | 49,6 s | **150,3 s** |
| CPU de swipl (`statistics`) | 318,4 s (chargement) | 39,0 s | 144,2 s |
| CPU total, bzcat inclus (`rusage`) | 634,9 s (processus entier) | 77,8 s | 203,5 s |
| Mémoire max (RSS) | **5,17 Go** après chargement ; 5,66 Go final | 226 Mo (14 Mo hors fichier lime) | **315 Mo** |
| Triplets | 21 782 722 stockés = lus (0 doublon) | 21 782 722 lus | 21 782 722 lus ; **7 061 252 enregistrements retenus** |
| Exactitude | extraction par requêtes : identique au flux | — | identique au magasin et à Python |
| Erreurs de syntaxe / d'encodage | 0 / 0 | 0 / 0 | 0 / 0 |

Détail par fichier (chargement, réel) : ontolex 294,7 à 302,9 s pour 20 607 802 triplets ; lime 9,6 s (627 657) ; enhancement 9,5 s (547 105) ; statistics 0,14 s (158).
Détail du flux (réel, extraction) : ontolex 144,2 s, lime 1,4 s, enhancement 4,6 s.
La mémoire du flux est un pic dû à **un seul énoncé** : `lime:entry` du lexique, 627 657 triplets en un énoncé (152 Mo à lui seul) ; sur l'ontolex seul le RSS est de 14 Mo (`dbnary_flux_parse_ontolex_seul`).
L'état conservé par l'extraction est l'ensemble des 195 676 traductions anglaises (pour joindre `enhancement`).

**Requêtes ciblées après chargement** (`requete_lemme(L)` : entrées d'étiquette `"L"@fr`, leurs sens, traductions anglaises ; 5 essais) :

| lemme | entrées / sens / traductions en | 1re exécution | essais suivants (min) |
|---|---|---|---|
| chat | 3 / 17 / 3 | **24,6 s** (construction de l'index sur l'étiquette) | 1,7 ms |
| accueil | 1 / 5 / 5 | 1,1 ms | 0,12 ms |
| livre | 2 / 20 / 4 | 2,1 ms | 0,7 ms |
| manger | 2 / 13 / 3 | 2,4 ms | 0,6 ms |
| grand | 3 / 15 / 11 | 2,3 ms | 0,7 ms |

Comptage global des traductions `lexvo:eng` : 195 676 en 0,17 s. Extraction complète par requêtes sur le magasin : 111,7 s.

**Chargement des 6 fichiers (fr + en)** (`dbnary_charge_6fichiers`) : fr (21 782 722 triplets, 313 s) et `en_dbnary_enhancement` (3 772 553 triplets, 61 s,
pic 6,4 Go) chargés ; puis `en_dbnary_ontolex` (50 650 039 triplets, analyse seule 121 s) **provoque un arrêt brutal de SWI à ≈ 11 Go de RSS**
(`ERROR: Received fatal signal 11 (segv)`, puis 270 assertions `pl-stream.c:379: Sunlock`), après 825 s. Le code de sortie vu par le chronomètre est −14.
Total des 6 fichiers : 54 422 592 triplets (flux, analyse seule : 136 s, 14,6 Mo, `dbnary_flux_parse_en`). L'arrêt n'est pas une exception
Prolog attrapable : la limite `ulimit -v` fait échouer une allocation C, et le processus est perdu avec le magasin.

### Sémantique de l'extraction DBnary (choix, § « Escalade » du contrat)

Le contrat demande les entrées françaises, leurs sens, leurs liens vers des synsets ou des traductions anglaises, la version.
Options et choix (le plus large dans ce périmètre ; décrit dans `dbnary_def.pl`) :

| Élément | Retenu | Écarté (option plus large possible) |
|---|---|---|
| Entrées | tous les sujets nommés `ontolex:LexicalEntry` : type, `rdfs:label`, `lexinfo:partOfSpeech`, `dbnary:partOfSpeech`, `lime:language`, `dcterms:language`, `ontolex:sense` (4 041 829 enr.) | formes (`canonicalForm`, `writtenRep`, `phoneticRep`) ; relations lexicales (`synonym` 62 051, `hypernym` 17 909…) ; **66 534 entrées anonymes** (variantes sous `vartrans:lexicalRel`, sans identifiant) : comptées, non retenues |
| Sens | tous les `ontolex:LexicalSense` : type, `senseNumber`, **définitions aplaties** (nœud anonyme `skos:definition` → `rdf:value`) (2 132 916) | exemples |
| Liens vers l'anglais | traductions `dbnary:Translation` avec `targetLanguage = lexvo:eng` : type, `writtenForm`, `isTranslationOf` (→ entrée), `gloss` (lien), `usage` (834 842) ; dans `enhancement`, le lien `isTranslationOf` → **sens** des mêmes traductions (51 659) | traductions vers les autres langues (≈ 1,46 M au total), nœuds de glose |
| Liens vers des synsets | **aucun n'existe** dans les dumps : `grep -ci "synset\|wordnet"` ne trouve qu'une ligne, un texte de définition | — |
| Version | `lime:Lexicon` : version du dump, `created`, `modified`, `title`, `language` (6) | statistiques |

Décision pour K : l'alignement vers WordNet ne peut s'appuyer que sur les formes anglaises des traductions (`writtenForm`), pas sur un lien de synset.
Les 11 enregistrements en double (7 061 241 distincts) viennent de sens ayant deux définitions de texte identique, aplaties en la même ligne.

## 3. AAT (explicit.zip, N-Triples)

Contenu de l'archive : 19 fichiers ; les 3 utiles à K sont `AATOut_1Subjects.nt` (534 670 triplets), `AATOut_2Terms.nt` (4 617 065), `AATOut_HierarchicalRels.nt` (166 799).
Les autres (historique de révision 9,2 M, sources, notes de portée, contributeurs…) n'apportent rien à l'extraction mais comptent pour le chargement intégral.

| | Charg. 3 fichiers utiles | **Charg. intégral (19 fichiers)** | Flux 3 fichiers, analyse seule | Flux 3 fichiers + extraction | Flux 19 fichiers, analyse seule |
|---|---|---|---|---|---|
| Commande | `aat_charge.pl -- --sortie=…` | `aat_charge.pl -- --membres=tous` | `aat_flux.pl -- --mode=parse` | `aat_flux.pl -- --mode=extraire` | `aat_flux.pl -- --mode=parse --membres=<19>` |
| Temps réel | 60,9 s (chargement) ; 83,9 s processus | **280,7 s** (chargement) ; 303,0 s processus | 18,2 s | **30,8 s** | 61,7 s |
| CPU swipl | 60,3 s | 277,5 s | 18,0 s | 30,3 s | 60,8 s |
| Mémoire max (RSS) | 1,08 Go (après charg.) ; 1,21 Go final | **3,75 Go** après charg. ; **4,06 Go** final | 13,5 Mo | **530 Mo** | 13,6 Mo |
| Triplets lus | 5 318 534 | 20 428 008 | 5 318 534 | 5 318 534 | 20 428 008 |
| Triplets stockés | 5 318 335 | 19 823 751 | — | — | — |
| Retenus | 525 901 (par requêtes) | — | — | **525 901** | — |
| Erreurs syntaxe / encodage | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |

**Doublons.** Le magasin a une sémantique d'ensemble : il a écarté 199 lignes en double dans `Terms` (5 318 534 → 5 318 335) et 604 257 sur les 19 fichiers (20 428 008 → 19 823 751).
Le flux lit les doublons (et en retient 4 enregistrements identiques, deux termes distincts de même libellé).

**Requêtes ciblées après chargement intégral** (concept par identifiant : libellés fr/en, parents `broader*`, ancêtres par `broaderPreferred` ; 5 essais) :
première requête **15,2 s** (index construit à la demande), puis 0,02 à 0,04 ms ; recherche d'un terme par libellé français (`"chatterton"@fr`) : 6,7 s la première fois.
Sur le chargement à 3 fichiers : 2,8 s et 1,6 s. Extraction complète par requêtes (3 fichiers) : 18,4 s.

Résultat de l'extraction (flux = magasin = Python, identiques) : 59 413 nœuds (57 581 `Concept`, 1 785 `GuideTerm`, 39 `Hierarchy`, 8 `Facet`), 59 413 identifiants,
278 571 libellés fr/en, 128 504 liens `broader*`. Non retenus : 310 756 `literalForm` d'autres langues, 329 sans étiquette de langue.

### Sémantique de l'extraction AAT (choix)

| Élément | Retenu (le plus large) | Écarté |
|---|---|---|
| Concepts | les 4 classes de sujets (`Concept`, `Facet`, `GuideTerm`, `Hierarchy`) : un premier essai limité à `Concept` laissait 10 218 liens de libellé et 3 812 liens hiérarchiques hors nœud (parents de la hiérarchie) | `AATOut_ObsoleteSubjects` |
| Identifiant | `dc:identifier` des nœuds | — |
| Libellés | `skosxl:prefLabel`, `skosxl:altLabel`, `gvp:prefLabelGVP`, `gvp:prefLabelLoC` joints au `skosxl:literalForm` du terme ; langue `fr`, `en`, `fr-*`, `en-*` (étiquette du littéral, non le suffixe de l'IRI) | autres langues ; littéraux sans langue |
| Hiérarchie | tout `gvp:broader*` (Generic, Preferred, NonPreferred, Partitive, Instantial) | les noeuds `rdf:Statement` réifiés (9 557) et leurs dates |
| Version | **aucune dans les triplets** ; seules sources : `Last-Modified: 17/10/2026` de l'archive (`hdr-explicit.txt`) et les dates des membres | — |

Le flux garde en mémoire les liens libellé→terme (590 k) et les libellés fr/en (≈ 212 k) pour la jointure en fin de lecture, car l'ordre des triplets n'est pas garanti : c'est ce qui porte le pic à 530 Mo au lieu de 14 Mo.

## 4. Exactitude

| Comparaison | Résultat |
|---|---|
| DBnary : flux ↔ requêtes sur le magasin chargé | 7 061 252 enregistrements, identiques (`cmp` des fichiers triés) |
| DBnary : flux ↔ Python indépendant (`verif_dbnary.py`, analyseur Turtle réécrit, sans SWI) | identiques ; triplets lus 21 782 722 des deux côtés ; sha256 des enregistrements triés `e628b33e…886323c0` |
| AAT : flux ↔ magasin (3 fichiers) | 525 901 enregistrements, identiques |
| AAT : flux ↔ Python indépendant (`verif_aat.py`, sans bibliothèque RDF) | identiques ; sha256 `6322060d…c697ad` ; triplets lus 5 318 534 (3 fichiers) et 20 428 008 (19 fichiers), égaux à ceux de SWI |

Aucun écart. Deux écarts de **comptage** (pas d'extraction) à connaître : le magasin stocke 199 / 604 257 triplets de moins que le flux n'en lit (§ 3, doublons).
Une première version de la comparaison DBnary avait montré un vrai écart : 15 entrées « anonymes » (`[] a ontolex:LexicalEntry` imbriqués dans `vartrans:lexicalRel`) vues
par le magasin mais pas par le flux ; la règle a été précisée (entrées nommées uniquement, anonymes comptées : 66 534) dans les deux modes, avant les mesures complètes.
Le vérificateur Python a été écrit après les modes Prolog mais d'après la spécification (`dbnary_def.pl`, `aat_flux.pl`) ; les deux modes Prolog partagent les listes de prédicats (`dbnary_def.pl`, `aat_def.pl`),
donc une erreur dans ces listes serait commune aux trois implémentations. Ce que la comparaison vérifie : l'analyse (Turtle, N-Triples), la jointure et le comptage, pas la pertinence du choix des prédicats.

## 5. Erreurs de syntaxe et d'encodage

Données réelles : **0 erreur de syntaxe, 0 avertissement, 0 octet non UTF-8** en flux comme en chargement (`messages_total 0` dans tous les `.out` des exécutions terminées normalement) ; Python indépendant : 0 ligne non conforme, 0 ligne UTF-8 invalide (AAT, 19 membres).
Mécanisme : un `user:message_hook/3` (`commun.pl`) compte tout message `error`/`warning` par type, garde les 8 premiers exemples par type et laisse le message s'imprimer sur stderr (il n'avale rien) ;
l'option `error_count/1` des lecteurs est aussi relevée. Cas fabriqués (`test_erreurs.sh`, sortie `resultats/test_erreurs.out`) :

| Faute | Turtle (`rdf_process_turtle`) | N-Triples (`rdf_process_ntriples`) |
|---|---|---|
| Énoncé sans point final | `ERROR … Syntax error: End of statement expected` ; **le triplet incomplet est quand même livré** au rappel, l'énoncé suivant est lu | — |
| Ligne invalide | — | `Warning … Syntax error: subject expected` ; ligne sautée, lecture reprise ; `error_count` = 1 |
| Octet UTF-8 invalide (`\xE9`) | `Warning … Illegal UTF-8 continuation` ; littéral livré avec U+FFFD ; message émis **une ligne plus tard** que la faute ; `error_count` le compte (2 au total ici) | idem ; `error_count` ne le compte pas (1 au total) |

Constats : (a) le message ne contient pas le nom du fichier (`Stream <stream>(0x…)`, seulement ligne:colonne), le contexte est donc à ajouter par l'appelant (nom du fichier lu) ;
(b) l'octet invalide n'est qu'un avertissement et le triplet corrompu est livré : un lecteur de production doit traiter tout `io_warning` comme une erreur ;
(c) `error_count` n'est pas homogène entre les deux lecteurs : il ne suffit pas, il faut le hook.

## 6. Cas non couverts et limites

- Un seul passage par mesure ; pas de mesure du cache disque froid (les `.bz2` et le `.zip` étaient probablement en cache).
- Les temps du flux incluent la décompression (`bzcat`, `unzip`) dans un sous-processus sur un autre cœur ; le CPU « total » du `.time` l'inclut, le CPU « swipl » non.
- L'extraction en flux n'est pas optimisée : la production de 7 M d'enregistrements (formatage et échappement) coûte ≈ 100 s de plus que l'analyse seule ; un lecteur de K qui n'écrirait pas de fichier ou qui n'extrairait que les entrées serait plus rapide (non mesuré).
- Pas de traitement parallèle essayé (4 cœurs disponibles ; le chargement et l'analyse SWI ont tourné sur un seul).
- `en_dbnary_ontolex` jamais chargé entier (arrêt brutal à ≈ 11 Go) : sa taille en magasin n'est pas connue ; seule l'analyse seule (50,65 M triplets, 121 s) est mesurée.
- Le flux DBnary dépend d'un énoncé géant (`lime:entry`, 152 Mo) : sa mémoire n'est pas bornée par construction ; tout autre dump avec un lexique plus grand augmente ce pic.
- Le sous-ensemble anglais et le lien vers WordNet (synsets) ne sont pas dans ces dumps : à chercher dans une autre ressource (hors périmètre).
- `rejouer.sh` n'a pas été exécuté d'un seul tenant : ses commandes sont celles des mesures lancées une à une (même code, mêmes arguments), seul `bash -n` a été fait sur le script.

## 7. Rejouer

```
/home/user/donnees/audit_langages/echelle/rejouer.sh /chemin/vers/dossier_neuf     # environ 2 h, séquentiel
```
Commandes individuelles (depuis n'importe quel dossier ; `LC_ALL=C.UTF-8` est exporté par `mesure.sh`) :
```
E=/home/user/donnees/audit_langages/echelle
$E/mesure.sh NOM DELAI_S swipl -q $E/dbnary_flux.pl -- --mode=extraire --sortie=/chemin/enr.tsv   # flux DBnary (parse : --mode=parse)
$E/mesure.sh NOM DELAI_S swipl -q $E/dbnary_charge.pl -- --sortie=/chemin/enr.tsv                  # chargement DBnary fr (+ requêtes)
$E/mesure.sh NOM DELAI_S swipl -q $E/aat_flux.pl -- --mode=extraire --sortie=/chemin/enr.tsv       # flux AAT (3 fichiers)
$E/mesure.sh NOM DELAI_S swipl -q $E/aat_charge.pl -- --membres=tous                               # chargement AAT, 19 fichiers
python3 -I $E/verif_dbnary.py /home/user/donnees/ressources/dbnary SORTIE.tsv RESUME.txt
python3 -I $E/verif_aat.py /home/user/donnees/ressources/aat/explicit.zip SORTIE.tsv RESUME.txt
LC_ALL=C sort A.tsv > A.sorted ; cmp A.sorted B.sorted                                            # comparaison
$E/test_erreurs.sh
```

Fichiers (tous dans `/home/user/donnees/audit_langages/echelle/`) : `commun.pl` (hook de messages, mémoire, sources, format canonique), `dbnary_def.pl`, `aat_def.pl` (vocabulaire partagé),
`dbnary_flux.pl`, `dbnary_charge.pl`, `aat_flux.pl`, `aat_charge.pl`, `verif_dbnary.py`, `verif_aat.py`, `chrono_proc.py` (chronomètre : temps réel, CPU, RSS max, via `getrusage`),
`mesure.sh`, `rejouer.sh`, `test_erreurs.sh`, `resultats/` (sorties brutes `.out`, `.err`, `.time` de chaque mesure). Les enregistrements retenus (≈ 1 Go) ne sont pas copiés : ils sont dans le brouillon, régénérables.
