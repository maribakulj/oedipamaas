# Archive du chantier R (mesures du 20/12/2026)

Date d'archivage : 2026-12-20. Branche : `donnees/banc-graphes`. Destination : `etudes_2012/chantier_r/`.
Modèle : `etudes_1912/chantier_r/`. Sources : `/home/user/donnees/etudes/chantier_r_2012/` et `/home/user/donnees/ressources/wikidata_iconclass_2012/` (copies, aucun fichier source modifié).

Ce dossier ne contient ni références scellées, ni références de banc, ni textes de notices (hors mots-clés isolés, § 3), ni sorties brutes du moteur.

## 1. Fichiers copiés

Origine : chemin relatif à la source (`notices/` et `mesure_notices/` relatifs à `chantier_r_2012/` ; `wikidata_iconclass_2012/` relatif à `ressources/`). Les sha256 ci-dessous sont ceux de la source, vérifiés égaux à ceux de la copie.

| Fichier archivé | Origine | Contenu | Licence |
|---|---|---|---|
| `notices/EMPREINTES.tsv` | `chantier_r_2012/notices/` | empreintes sha256 des 240 textes de notices (aucun texte) | Joconde : Licence Ouverte 2.0 (empreintes seulement) |
| `notices/PROTOCOLE.md` | idem | protocole de constitution du corpus de notices | texte de projet |
| `notices/recuperer.py` | idem | script de récupération (Cleveland, Joconde) | texte de projet |
| `notices/comptes.json` | idem | comptes par strate et type | agrégat |
| `mesure_notices/PLAN_TIRAGE.md` | `chantier_r_2012/mesure_notices/` | plan du tirage pour le jugement | texte de projet |
| `mesure_notices/motifs_reserves.txt` | idem | motifs de détection des réserves (expressions régulières) | texte de projet |
| `mesure_notices/JUGEMENT_RESULTATS.txt` | idem | résultats agrégés du jugement (comptes, IC) ; contient quelques mots-clés isolés issus des sujets (voir § 3) | texte de projet |
| `mesure_notices/analyse/analyse.json` | `chantier_r_2012/mesure_notices/analyse/` | agrégats par cellule (comptes de codes, documents, marqueurs) | agrégat |
| `mesure_notices/analyse/tables.md` | idem | tables d'agrégats | agrégat |
| `xnorm/cle_SCELLEE_xnorm.jsonl` | `chantier_r_2012/xnorm/` | clé scellée, copie binaire uniquement, non ouverte | Wikidata CC0 ; référence de mesure de développement, pas une référence de qualification |
| `xnorm/entree_sujets.jsonl` | idem | entrées du canal sur titres | Wikidata CC0 |
| `xnorm/corpus.jsonl` | idem | titres Wikidata | Wikidata CC0 |
| `xnorm/comptes.json`, `xnorm/PROTOCOLE.md`, `xnorm/EMPREINTES.tsv` | idem | comptes, protocole, empreintes | Wikidata CC0 |
| `xnorm_v2/cle_SCELLEE_xnorm.jsonl` | `chantier_r_2012/xnorm_v2/` | clé scellée, copie binaire uniquement, non ouverte | Wikidata CC0 ; référence de mesure de développement, pas une référence de qualification |
| `xnorm_v2/entree_sujets.jsonl`, `xnorm_v2/corpus.jsonl` | idem | entrées et titres Wikidata | Wikidata CC0 |
| `xnorm_v2/comptes.json`, `xnorm_v2/PROTOCOLE.md`, `xnorm_v2/EMPREINTES.tsv` | idem | comptes, protocole, empreintes | Wikidata CC0 |
| `mesure_xnorm/` (tout le dossier, y compris `brut/`) | `chantier_r_2012/mesure_xnorm/` | protocole, script de mesure, résultats, sorties brutes du canal sur titres Wikidata (`brut/`, 0,5 Mo) | Wikidata CC0 |
| `wikidata_iconclass_2012/MANIFESTE.json` | `ressources/wikidata_iconclass_2012/` | manifeste v1 | Wikidata CC0 |
| `wikidata_iconclass_2012/MANIFESTE_v2_2026-12-20.json` | idem | manifeste v2 | Wikidata CC0 |
| `wikidata_iconclass_2012/extrait.jsonl` | idem | extrait L2 v1 (5,7 Mo, sous le seuil de 20 Mo) | Wikidata CC0 |
| `wikidata_iconclass_2012/extrait_v2_2026-12-20.jsonl` | idem | extrait L2 v2 (6,9 Mo, sous le seuil de 20 Mo) | Wikidata CC0 |

Le fichier `mesure_xnorm/EMPREINTES.tsv` et `mesure_xnorm/EMPREINTES_RESULTATS.tsv` contiennent des chemins absolus de la machine de travail ; aucun contenu personnel n'y figure.

## 2. Exclusions

| Élément | Raison |
|---|---|
| `notices/corpus.jsonl`, `notices/entree_moteur_*.jsonl` (4 fichiers) | corpus de textes de notices ; attribution Joconde incomplète, le corpus reste privé |
| `notices/cache/` (6 fichiers, Cleveland et Joconde) | textes de notices bruts |
| `notices/__pycache__/` | fichier binaire généré, sans intérêt d'archive |
| `mesure_notices/RESULTATS.md` | cite des textes de notices ; exclu malgré sa présence dans la liste du contrat, la règle « si un fichier cite des textes » primant. Une version expurgée pourra être produite par l'orchestrateur |
| `mesure_notices/a_juger.jsonl` | matière de jugement contenant des textes |
| `mesure_notices/cle_SCELLEE_jugement.json` | clé scellée de jugement ; non ouverte, non copiée |
| `mesure_notices/entrees/` (`R.jsonl`, `D.jsonl`, `corpus_empreintes.sha256`) | entrées du moteur contenant des textes ; non demandé |
| `mesure_notices/sorties/` (`R.jsonl` 32 Mo, `D.jsonl` 216 Mo, manifestes, journaux, bases de lecture) | sorties brutes du moteur, exclues par le contrat |
| `mesure_notices/scripts/` | non demandé par le contrat (code de mesure, hors périmètre) |
| `xnorm/cache/`, `xnorm_v2/cache/` | exclus par le contrat (cache Wikidata) |
| `wikidata_iconclass_2012/cache/` | non demandé par le contrat (cache Wikidata) |

## 3. Points d'attention

- `mesure_notices/JUGEMENT_RESULTATS.txt` : copié comme demandé. Il contient, pour une dizaine de lignes, des mots-clés isolés issus de sujets de notices (par exemple une entrée de sujet et un identifiant de document). Ce ne sont pas des notices entières. Le propriétaire doit confirmer que ces mots peuvent être publiés ; à défaut, retirer le fichier.
- `mesure_notices/RESULTATS.md` a été exclu, contrairement à la liste du contrat, parce qu'il cite des textes de notices. Décision à confirmer par l'orchestrateur.
- Licence Joconde : seuls les fichiers `notices/EMPREINTES.tsv` (empreintes sha256 de textes, pas de texte) relèvent de la Licence Ouverte 2.0 de POP. Les autres fichiers de `notices/` (protocole, script, comptes) sont censés ne pas reproduire de notice ; ce point n'a pas été audité ligne à ligne. Réserve : la licence Joconde a été vérifiée sur des pages de POP et non sur la fiche du jeu de données (voir `notices/PROTOCOLE.md`, § 1).
- Cleveland Museum of Art : CC0 1.0 (données de l'API Open Access, seules les œuvres CC0 ; aucun texte Cleveland n'est archivé).
- Wikidata : CC0 1.0 pour tous les fichiers Wikidata archivés.
- Fichiers `cle_SCELLEE_xnorm.jsonl` : copies binaires. Ils restent des références de mesure de développement et ne sont pas des références de qualification. Leur contenu n'a pas été ouvert.

## 4. Sommes de contrôle (sha256)

Les sommes de contrôle ont été calculées sur la source puis sur la copie ; toutes sont identiques (38 fichiers).

| sha256 | fichier archivé |
|---|---|
| `5605fb6371bcb2a551f29d63c13a49ce92d52cd4f39ba4b8f23ffa749b3ac2e1` | `mesure_notices/JUGEMENT_RESULTATS.txt` |
| `005b42073a1db4ba2e812d50511ff1e86397bae10874b43b3529f9133026499c` | `mesure_notices/PLAN_TIRAGE.md` |
| `7e80d94c021fe7eda1b4a79bde902a7abfe9297a7058b8e291b397b3d472e7bc` | `mesure_notices/analyse/analyse.json` |
| `906cdf62beac99454d610316d08d8cd2e58e5d2feac3fe8f694b466f361d13ea` | `mesure_notices/analyse/tables.md` |
| `e69f248d536d16c31f7bda69be3a5af690f68a41f7fd72292bc02b19ffc1c6bd` | `mesure_notices/motifs_reserves.txt` |
| `2b3c0d724e48d05343b49974847063df0c0e747b2862033f8da5673c6e16463d` | `mesure_xnorm/EMPREINTES.tsv` |
| `1e0370f1819bdcabf0b3c31488342f96a47b5a0155848efca9f383da2d1d5f1f` | `mesure_xnorm/EMPREINTES_RESULTATS.tsv` |
| `97734cacd0055d7adfbc0df7c48bbbdc57d9a5fde2ef6f73601a0db714e9d671` | `mesure_xnorm/PROTOCOLE_MESURE.md` |
| `3eccc75578d1945148e43145cc9dfcd163df0df871248aff47d0d47dd122bf8f` | `mesure_xnorm/RESULTATS.md` |
| `d56ae1a5225ddcb00fece44a0af00e7c43749c39b49a03671a6ed8e21c08dd07` | `mesure_xnorm/brut/lot_entree.jsonl` |
| `4afba6f1176238103592ddf4bb3c92e855a069e25188ebe9f17263c41e69baf0` | `mesure_xnorm/brut/sortie_v1.jsonl` |
| `6350c1b2ff4a48025fc0142e9ee85b8cd46358958ae69c15610b267e3e5fc749` | `mesure_xnorm/brut/sortie_v1.jsonl.manifeste.json` |
| `77061b2647eb0f53158ac373e513cee40c5ac8488e8911f4e11e00a63d04af3c` | `mesure_xnorm/brut/sortie_v2.jsonl` |
| `6fbd3fccd9ce225d338b50906c59c0d3daf922295a5f4f2c0403d467b1e69156` | `mesure_xnorm/brut/sortie_v2.jsonl.manifeste.json` |
| `d2b9986290766968766f277a641774caf588c5aaa0fe677dd148a73076e727bf` | `mesure_xnorm/brut/stderr_v1.txt` |
| `d2b9986290766968766f277a641774caf588c5aaa0fe677dd148a73076e727bf` | `mesure_xnorm/brut/stderr_v2.txt` |
| `293928ac74476dfe414d5fc8754483bddc1ad2c40d6442444c1404b9eedfc055` | `mesure_xnorm/mesurer.py` |
| `ae43be135d1e1e871613a433380a25125c1e9a5989a9d8cdf28492c580b0471d` | `mesure_xnorm/resultats.json` |
| `6c19351b4c317e75776e0cd97ff123f15d4cbddf0221205319568203c9983386` | `notices/EMPREINTES.tsv` |
| `fc9d3229cdeef52b7a85ea94c6a7ea3e5294e007aa041e18049779bb042c7aea` | `notices/PROTOCOLE.md` |
| `fb0d90e1af5a614236ebb6323fa73892af39d615845e7775698791f26a8d479b` | `notices/comptes.json` |
| `4fe4157b91f60505734ecf58553c57a10d03db3956fd1f1c0abc609238e5ae92` | `notices/recuperer.py` |
| `93df2151129f9515197c11211f3b2ef1b5c97a44a0f2a39190708c4f70aabe84` | `wikidata_iconclass_2012/MANIFESTE.json` |
| `e0cf50b24b622aa352ed94268db19c4049007c4a05473e4553038b61540e6611` | `wikidata_iconclass_2012/MANIFESTE_v2_2026-12-20.json` |
| `8abdd92c67da0f21f5964d1f0387a5d4bc4e44e99a69360f3b8c5f6dcbb21fa4` | `wikidata_iconclass_2012/extrait.jsonl` |
| `0223632a11677f89aa7ce90909b615ed61acf63012886a7e91db6d4aa9ee9e67` | `wikidata_iconclass_2012/extrait_v2_2026-12-20.jsonl` |
| `d76bbdb5f9f6992b8209d3c4a303cfbc30bf32b47cf269d24217b57ce224578b` | `xnorm/EMPREINTES.tsv` |
| `0ce171e1d95500d23e8e5fc0d5410091bfa2b4bf39c346433b111293a02db939` | `xnorm/PROTOCOLE.md` |
| `4a453f62354500652b8ab16d5e78b1cb49130352e995cff1519f879807bd051a` | `xnorm/cle_SCELLEE_xnorm.jsonl` |
| `7bbbb5f3726eaa1ab3e7315c30aafcc9ad41b942f55cb713041ab26714723328` | `xnorm/comptes.json` |
| `1cd107b00bfac5173fc4ca8dfe34e02e0142077ddcaf271daf91e14f37bff731` | `xnorm/corpus.jsonl` |
| `b8731a1215b9fe5c6573a5f1b92cbeb197983fb911dcba29c3df0b844f34e5ed` | `xnorm/entree_sujets.jsonl` |
| `b24b3cb1fe39609de60651c0052146dd55d1adeee1d2adaef435cbfbd7f8abb6` | `xnorm_v2/EMPREINTES.tsv` |
| `ea1575a2fa44e513c1c4676c7c27a75de83b2deccf5b7632e85c6c7ceac1a1d3` | `xnorm_v2/PROTOCOLE.md` |
| `2cf39ad3f9b0004174e537da78c2e32f745dca2b0c157c9537bbbed63e213ad9` | `xnorm_v2/cle_SCELLEE_xnorm.jsonl` |
| `f35e1476231aa9a8ae97fd7e4768632be84b3a16d87fb2d454355f01afb41603` | `xnorm_v2/comptes.json` |
| `a3e41d10633a7000380108ab91806727f7824dc2ab16d4cbd6a52b3d1672691f` | `xnorm_v2/corpus.jsonl` |
| `9f0f045a04749b7080313fcceda4e039bcc4729f68d07db2a12c0b7e6fede4bc` | `xnorm_v2/entree_sujets.jsonl` |

Taille totale des fichiers archivés : 13927018 octets.
